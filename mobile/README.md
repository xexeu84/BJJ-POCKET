# Mobile App (Expo)

## Setup
1. Copy `.env.example` to `.env`.
2. Fill:
   1. `EXPO_PUBLIC_SUPABASE_URL`
   2. `EXPO_PUBLIC_SUPABASE_ANON_KEY`
3. Run:
   1. `npm install`
   2. `npm run start`

## Current scope
1. Bottom tab navigation for MVP:
   1. Cartas
   2. Clase
   3. Mapa
   4. Kids
   5. Misiones
   6. Ranking
   7. Open Mat
   8. Perfil
2. Supabase client initialized in `src/lib/supabase.ts`.
3. Backend connectivity check in `src/services/healthcheck.ts`.
4. Supabase auth base por email OTP en `src/auth/AuthProvider.tsx` y `src/screens/AuthScreen.tsx`.
5. Capa API para tablas/RPC en `src/services/api.ts`.
6. Pantallas `Mapa`, `Misiones`, `Ranking` y `Open Mat` conectadas a datos reales de Supabase.
7. Check-in con GPS real usando `expo-location`.
8. Auto-creacion de perfil base tras login para habilitar check-in inmediato.
9. Mapa visual con pines via `react-native-maps`.
10. Misiones muestran progreso real desde `user_missions`.
11. Hosts pueden crear sesiones Open Mat desde la app.
12. Perfil editable con persistencia real en `profiles` via `upsert_my_profile`.
13. Hosts pueden marcar asistencia en Open Mat desde la app.
14. Mapa ordena academias por proximidad y permite filtro `<= 10 km`.
15. Kids mode dedicado con registro de clase y validacion coach por log id.
16. Cartas coleccionables por logros grandes con rareza por importancia.
17. Open Mat NFC flow: ganador reporta y perdedor confirma.
18. Tab `Clase` con registro de sesiones por tipo, minutos, foco, esfuerzo y aprendizaje.
19. Resumen de desarrollo personal con score, constancia y minutos de entrenamiento.
20. Validacion educativa de clase por coach (score + feedback).
21. Perfil con rol de usuario (`Alumno` o `Profesor`).
22. Rol `Profesor` con contador de recursos de base de ensenanza.
23. Modelo de negocio definido en producto: suscripcion gratuita + comision por venta.
24. API lista para sesiones de clase con asistencia validada por profesor.
25. API lista para modulo de habilidades y graduacion por cinta.

## Next coding targets
1. Modo profesor con selector de atleta para validar logs de clase y logs kids sin copiar IDs.
2. Plan educativo semanal en `Clase` (objetivo tecnico + objetivo de conducta).
3. CRUD UI de base de ensenanza para profesores (`teaching_resources`).
4. UI de captura NFC real (SDK), reemplazando tokens manuales.
5. Galeria de cartas con arte generado por seed + detalle expandido.
6. Marketplace UI (listings, cierre de venta y resumen de comisiones).
7. Modulo federaciones/titulos (link, snapshots, verificacion y recompensas).
8. Directorio de colaboradores (osteopatas/fisioterapeutas).
9. UI de asistencia a clase: alumno solicita, profesor confirma presencia.
10. UI de graduacion: catalogo de habilidades, progreso y claim de recompensa.
