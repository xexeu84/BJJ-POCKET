param(
  [switch]$SkipInstall,
  [switch]$SkipBuild,
  [switch]$NoStart,
  [switch]$NoSql
)

$ErrorActionPreference = "Stop"

function Log-Step([string]$Text) {
  Write-Host "[BJJ] $Text" -ForegroundColor Cyan
}

function Log-Warn([string]$Text) {
  Write-Host "[BJJ][WARN] $Text" -ForegroundColor Yellow
}

function Run-Cmd([string]$Command, [string]$Workdir) {
  Push-Location $Workdir
  try {
    cmd /c $Command
    if ($LASTEXITCODE -ne 0) {
      throw "Command failed: $Command"
    }
  } finally {
    Pop-Location
  }
}

function Ensure-FileFromExample([string]$Target, [string]$Example) {
  if (-not (Test-Path $Target) -and (Test-Path $Example)) {
    Copy-Item $Example $Target
    Log-Step "Created $Target from example."
  }
}

function Read-EnvValue([string]$FilePath, [string]$Key) {
  if (-not (Test-Path $FilePath)) {
    return $null
  }
  $line = Get-Content $FilePath | Where-Object { $_ -match "^$Key=" } | Select-Object -First 1
  if (-not $line) {
    return $null
  }
  return ($line -replace "^$Key=", "").Trim()
}

function Stop-Port([int]$Port) {
  $pids = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty OwningProcess -Unique
  if ($pids) {
    $pids | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }
    Log-Step "Stopped process on port ${Port}: $($pids -join ',')."
  }
}

$root = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$webDir = Join-Path $root "web"
$mobileDir = Join-Path $root "mobile"
$schemaPath = Join-Path $root "supabase\schema.sql"
$seedPath = Join-Path $root "supabase\seed_local.sql"
$webEnv = Join-Path $webDir ".env"
$mobileEnv = Join-Path $mobileDir ".env"

Log-Step "Workspace: $root"

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  throw "Node.js is required but not found in PATH."
}

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
  throw "npm is required but not found in PATH."
}

Ensure-FileFromExample $webEnv (Join-Path $webDir ".env.example")
Ensure-FileFromExample $mobileEnv (Join-Path $mobileDir ".env.example")

$webUrl = Read-EnvValue $webEnv "VITE_SUPABASE_URL"
$webAnon = Read-EnvValue $webEnv "VITE_SUPABASE_ANON_KEY"
$mobileUrl = Read-EnvValue $mobileEnv "EXPO_PUBLIC_SUPABASE_URL"
$mobileAnon = Read-EnvValue $mobileEnv "EXPO_PUBLIC_SUPABASE_ANON_KEY"

if (-not $mobileUrl -and $webUrl -and $webAnon) {
  @(
    "EXPO_PUBLIC_SUPABASE_URL=$webUrl"
    "EXPO_PUBLIC_SUPABASE_ANON_KEY=$webAnon"
  ) | Set-Content $mobileEnv
  Log-Step "Generated mobile/.env from web/.env."
}

if (-not $SkipInstall) {
  Log-Step "Installing web dependencies..."
  Run-Cmd "npm install" $webDir
  Log-Step "Installing mobile dependencies..."
  Run-Cmd "npm install" $mobileDir
}

if (-not $NoSql) {
  $dbUrl = $env:BJJ_SUPABASE_DB_URL
  $hasPsql = [bool](Get-Command psql -ErrorAction SilentlyContinue)
  if ($dbUrl -and $hasPsql -and (Test-Path $schemaPath)) {
    Log-Step "Applying schema.sql to database..."
    & psql $dbUrl -v ON_ERROR_STOP=1 -f $schemaPath
    if ($LASTEXITCODE -ne 0) {
      throw "Failed applying schema.sql"
    }
    if (Test-Path $seedPath) {
      Log-Step "Applying seed_local.sql to database..."
      & psql $dbUrl -v ON_ERROR_STOP=1 -f $seedPath
      if ($LASTEXITCODE -ne 0) {
        throw "Failed applying seed_local.sql"
      }
    }
  } else {
    Log-Warn "SQL apply skipped. Set BJJ_SUPABASE_DB_URL and install psql to enable auto DB provisioning."
  }
}

if (-not $SkipBuild) {
  Log-Step "Building web portal..."
  Run-Cmd "npm run build" $webDir
}

if (-not $NoStart) {
  Stop-Port 5174
  Stop-Port 19006

  Log-Step "Starting web portal on http://localhost:5174 ..."
  Start-Process -FilePath cmd.exe -ArgumentList "/c", "cd /d `"$webDir`" && npm run dev -- --host 0.0.0.0 --port 5174 > web-dev-live.log 2>&1" | Out-Null

  Log-Step "Starting mobile web on http://localhost:19006 ..."
  Start-Process -FilePath cmd.exe -ArgumentList "/c", "cd /d `"$mobileDir`" && npx expo start --web --port 19006 > expo-web.log 2>&1" | Out-Null
}

Log-Step "Done."
Write-Host ""
Write-Host "Web portal:  http://localhost:5174" -ForegroundColor Green
Write-Host "Mobile web:  http://localhost:19006" -ForegroundColor Green
Write-Host ""
Write-Host "Optional for DB auto-apply:" -ForegroundColor DarkCyan
Write-Host '$env:BJJ_SUPABASE_DB_URL="postgresql://postgres:<password>@db.<project-ref>.supabase.co:5432/postgres?sslmode=require"'
