# BJJ Pocket Portal Web

Portal operativo para academias, profesores y administracion sobre la misma capa Supabase del proyecto.

## Setup local
1. Copiar `.env.example` a `.env`.
2. Completar:
   1. `VITE_SUPABASE_URL`
   2. `VITE_SUPABASE_ANON_KEY`
3. Instalar dependencias:
   1. `npm install`
4. Ejecutar:
   1. `npm run dev`
5. Alternativa sin `.env`:
   1. Abre el portal.
   2. Usa el formulario `Configurar Supabase (runtime)` y guarda URL + anon key.

## Base de datos para botones funcionales
1. Ejecuta `supabase/schema.sql` completo en tu proyecto Supabase (SQL Editor).
2. Inicia sesion en el portal.
3. Pulsa `Bootstrap base` en la barra superior.
4. El bootstrap crea perfil, rol teacher, academia propia, sesion de clase, campana crowdfunding y grupo women support para tu usuario.

## Modulos incluidos
1. Overview de operacion.
2. Clases y sesiones.
3. Eventos y campeonatos.
4. Crowdfunding.
5. Safety y grupos femeninos.
6. School OS (gestion academias).
7. Federaciones + cartas.
