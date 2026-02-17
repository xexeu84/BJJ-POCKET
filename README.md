# BJJ Pocket

Plataforma de salud, deporte y entretenimiento estilo RPG geolocalizado para jiujitsu brasileno (`App movil + Portal Web`).
El eje de producto es seguimiento de clases y educacion deportiva para acelerar el desarrollo real del usuario.
Incluye enfoque kids como herramienta de educacion infantil para mejorar atencion y participacion en clase.
Toda suscripcion es gratuita; el ingreso de plataforma viene por comisiones de ventas cerradas en app.

## Estado actual
1. PRD v1 definido en `docs/PRD_v1.md`.
2. Reglas ejecutivas en `docs/CEO_OPERATING_SYSTEM.md`.
3. Decisiones cerradas en `docs/DECISION_LOG.md`.
4. Plan de ejecucion en `docs/EXECUTION_90_DAYS.md`.
5. Arquitectura en `docs/ARCHITECTURE_V1.md`.
6. RPCs en `docs/RPC_REFERENCE.md`.
7. Sistema de cartas en `docs/CARD_SYSTEM.md`.
8. Esquema DB listo en `supabase/schema.sql`.

## Orden de trabajo obligatorio
1. Desplegar DB en Supabase con `supabase/schema.sql`.
2. Cargar datos base de prueba con `supabase/seed_local.sql`.
3. Implementar clientes:
   1. App movil (Expo React Native).
   2. Portal web (operacion, academias, profesores y administracion).
4. Ambos clientes consumen la misma capa Supabase (Auth + RPC + RLS).
5. Implementar flujos en este orden:
   1. Auth y perfil.
   2. Mapa y academias.
   3. Check-in.
   4. Seguimiento de clases y feedback coach.
   5. Misiones.
   6. Ranking.
   7. Open Mat.
   8. Kids.
   9. Cartas.
   10. Marketplace por comision.
   11. Federaciones y titulos.
   12. Colaboradores de salud.
   13. School OS (gestion de academias).
6. Activar medicion de KPIs desde el primer build utilizable.

## Regla de producto
Cada funcionalidad nueva debe mejorar una metrica concreta:
1. Activacion.
2. Retencion.
3. Sesiones por semana.

Si no mejora una de estas, no entra al sprint.

## App movil actual
1. Base app creada en `mobile/`.
2. Navegacion MVP y pantallas base en `mobile/src/`.
3. Cliente Supabase en `mobile/src/lib/supabase.ts`.
4. `Mapa`, `Misiones`, `Ranking` y `Open Mat` ya consumen datos reales de Supabase.
5. Check-in usa GPS real via `expo-location`.
6. Hosts pueden crear sesiones Open Mat desde app.
7. Misiones muestran progreso real desde `user_missions`.
8. Perfil editable conectado a `profiles` via `upsert_my_profile`.
9. Hosts pueden marcar asistencia Open Mat desde app.
10. Mapa ordena por cercania y permite filtro `<= 10 km`.
11. Kids mode dedicado con registro de clase y validacion coach.
12. Modo Cartas coleccionables con reportes de campeonato y progreso de racha.
13. Open Mat soporta validacion NFC con confirmacion obligatoria del perdedor.
14. Tab `Clase` con registro estructurado (tipo, foco, esfuerzo, minutos, aprendizaje).
15. Validacion de clase por coach con score y feedback educativo.
16. Resumen `my_development_summary()` para medir crecimiento y constancia.
17. Dos tipos de usuario: `Alumno` (`student`) y `Profesor` (`teacher`).
18. Profesores tienen base de datos de ensenanza (`teaching_resources`).
19. Modelo comercial definido: cero suscripciones de pago, ingresos por comision.
20. Escuelas verificadas soportan sello de calidad (`quality_seal`).
21. Asistencia a clase requiere confirmacion obligatoria de profesor para validar presencia.
22. Modulo de formacion y graduacion activo por asistencias confirmadas + habilidades verificadas.
23. Capa API mobile preparada para sesiones/asistencia/habilidades/graduacion.
24. Capa API mobile ampliada para eventos (historico/futuro), crowdfunding y modulo women safety/support.
25. `School OS` agregado como linea premium B2B para academias.
26. Economia de cartas ampliada con packs comunes limitados + transferencia rara por derrota de campeonato.

## Portal web (direccion)
1. El portal web es parte oficial del producto.
2. Uso principal: gestion de academias (`School OS`), moderacion, operaciones y vistas avanzadas para profesor.
3. Debe reutilizar Auth/RPC/RLS de Supabase para mantener costo bajo y reglas consistentes con mobile.

## Nota de migracion SQL
1. Fuente de verdad unica: `supabase/schema.sql`.
2. No mantener listas manuales de tablas/RPC en README (evita desalineaciones).
3. Para validar superficie RPC vigente, usar `docs/RPC_REFERENCE.md`.

## Arranque local mobile
1. Copiar `mobile/.env.example` a `mobile/.env`.
2. Completar `EXPO_PUBLIC_SUPABASE_URL` y `EXPO_PUBLIC_SUPABASE_ANON_KEY`.
3. Ejecutar:
   1. `cd mobile`
   2. `npm install`
   3. `npm run start`

## Arranque local portal web
1. Copiar `web/.env.example` a `web/.env`.
2. Completar `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY`.
3. Ejecutar:
   1. `cd web`
   2. `npm install`
   3. `npm run dev`
4. Si no quieres usar `.env`, usa la configuracion runtime dentro del portal.
5. Despues de iniciar sesion, pulsa `Bootstrap base` para crear perfil/rol/academia/datos iniciales y habilitar flujos del portal.

## One Click (Windows)
1. Ejecutar desde la raiz del repo:
   1. `powershell -ExecutionPolicy Bypass -File .\scripts\one_click_bootstrap.ps1`
2. El script:
   1. instala dependencias `web` y `mobile`,
   2. compila `web`,
   3. levanta portal (`5174`) y mobile web (`19006`),
   4. intenta aplicar `schema + seed` si detecta `psql` y `BJJ_SUPABASE_DB_URL`.

## Seed escuela + profesor (remoto)
1. Este script crea/actualiza:
   1. usuario escuela definido por variable de entorno,
   2. usuario profesor definido por variable de entorno,
   3. academia verificada `Escuela de jiujitsu brasileño puerta del angel (frees tyle cd)`,
   4. perfiles `teacher` con `belt = brown` y `home_academy_id` enlazado.
2. Requiere que `supabase/schema.sql` ya este aplicado en el proyecto remoto.
3. Ejecutar:
   1. `cd web`
   2. `$env:SUPABASE_URL="https://<project-ref>.supabase.co"`
   3. `$env:SUPABASE_SERVICE_ROLE_KEY="<service_role_key>"`
   4. `$env:SEED_SCHOOL_EMAIL="<school_email>"`
   5. `$env:SEED_SCHOOL_PASSWORD="<school_password>"`
   6. `$env:SEED_TEACHER_EMAIL="<teacher_email>"`
   7. `$env:SEED_TEACHER_PASSWORD="<teacher_password>"`
   8. `$env:SEED_TEACHER_FULL_NAME="<teacher_full_name>"`
   9. `node scripts/seed_school_and_teacher.mjs`

## Operacion 100% cloud (sin servidor local)
1. El repo ya incluye pipeline en `.github/workflows/cloud-cicd.yml`.
2. Que hace en cada `push` a `main`:
   1. build del portal web,
   2. aplica `supabase/schema.sql` y `supabase/seed_local.sql` en Supabase remoto,
   3. despliega el portal en Vercel.
3. Configura estos `GitHub Secrets`:
   1. `SUPABASE_DB_URL`:
      `postgresql://postgres:<db_password>@db.<project-ref>.supabase.co:5432/postgres?sslmode=require`
   2. `VITE_SUPABASE_URL`: URL del proyecto Supabase.
   3. `VITE_SUPABASE_ANON_KEY`: anon key del proyecto Supabase.
   4. `SUPABASE_URL`: URL del proyecto Supabase (para seed remoto Auth/DB).
   5. `SUPABASE_SERVICE_ROLE_KEY`: service role key (solo en GitHub Secrets).
   6. `VERCEL_TOKEN`: token de Vercel.
   7. `VERCEL_ORG_ID`: id de team/usuario Vercel.
   8. `VERCEL_PROJECT_ID`: id del proyecto Vercel.
   9. `SEED_SCHOOL_EMAIL`: email de cuenta escuela para seed remoto.
   10. `SEED_SCHOOL_PASSWORD`: password de cuenta escuela para seed remoto.
   11. `SEED_TEACHER_EMAIL`: email de cuenta profesor para seed remoto.
   12. `SEED_TEACHER_PASSWORD`: password de cuenta profesor para seed remoto.
   13. `SEED_TEACHER_FULL_NAME`: nombre completo del profesor para seed remoto.
4. Flujo recomendado:
   1. push a rama feature,
   2. pull request a `main`,
   3. merge a `main`,
   4. GitHub Actions actualiza DB remota + despliega web.
