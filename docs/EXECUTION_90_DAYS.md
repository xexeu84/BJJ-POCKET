# Execution Plan - 90 Days (V2)

## Estado de cierre de pendientes historicos
1. `Core MVP`: cerrado (auth, perfil, mapa, check-in, misiones, ranking, Open Mat).
2. `Educacion`: cerrado (kids logs, clases, validacion docente, habilidades, graduacion).
3. `Economia`: cerrado (marketplace por comision, cartas coleccionables, duelos de campeonato).
4. `Federaciones`: cerrado en base de datos (links, snapshots, feed sync y eventos).
5. `School OS`: cerrado en base de datos (planes, alumnos, finanzas, nomina, facturacion, inventario).
6. `Crowdfunding`: cerrado en base de datos (donacion altruista, reward cards, disbursements).
7. `Women Safety`: cerrado en base de datos (reportes antiacoso y grupos de soporte).
8. `API mobile`: actualizado para cubrir eventos, crowdfunding, safety y women support.

## Sprint 1 (Weeks 1-2)
Goal:
UI de calendario y descubrimiento de eventos.

Deliverables:
1. Pantalla `Eventos` con tabs `Proximos` y `Historico`.
2. Filtros por federacion, ciudad y tipo de evento.
3. CTA directo a `source_url` de registro.
4. Cards destacadas para eventos `is_featured`.

Definition of done:
1. Eventos de `list_upcoming_championship_events` y `list_upcoming_bjj_events` visibles en app.
2. Historico de `list_past_championship_events` y `list_past_bjj_events` operativo.

## Sprint 2 (Weeks 3-4)
Goal:
Crowdfunding productivo para atletas activos.

Deliverables:
1. Flujo crear campana.
2. Flujo contribuir con donacion altruista.
3. Flujo compra de carta recompensa.
4. Pantalla de resumen personal (`my_crowdfunding_summary`).

Definition of done:
1. Usuario puede fondear campanas y comprar cartas sin salir de app.
2. Campanas activas y progreso de financiacion visibles.

## Sprint 3 (Weeks 5-6)
Goal:
Trust and safety para comunidad femenina.

Deliverables:
1. Formulario confidencial de reporte de incidente.
2. Bandeja personal de estado de reportes.
3. Directorio de grupos femeninos visibles por ciudad.
4. Flujo unirse/salir/crear grupo.

Definition of done:
1. Reporte se crea con prioridad y trazabilidad.
2. Usuario puede gestionar membresia en grupos de soporte.

## Sprint 4 (Weeks 7-8)
Goal:
Federacion y campeonato competitivo completo.

Deliverables:
1. Boton de auto-sync por member id (`sync_my_federation_rank_by_member`).
2. Flujo reportar/validar duelo de campeonato (`submit/verify_championship_match`).
3. Vista de historial de matches de campeonato.

Definition of done:
1. Sync federativo actualiza snapshot visible en perfil.
2. Match validado transfiere carta rara automaticamente.

## Sprint 5 (Weeks 9-10)
Goal:
School OS backoffice MVP.

Deliverables:
1. Pantalla owner para dashboard de academia.
2. Registro de ingresos/gastos y nomina.
3. Gestion basica de inventario y movimientos.
4. Emision de facturas/recibos.

Definition of done:
1. Owner ve cashflow, alumnos activos y low stock en tiempo real.
2. Flujo financiero auditable desde app/web interna.

## Sprint 6 (Weeks 11-12)
Goal:
Operacion, calidad y lanzamiento controlado.

Deliverables:
1. QA integral de modulos nuevos.
2. Telemetria de conversion crowdfunding y safety response times.
3. Hardening de permisos y RLS en todos los flujos.
4. Release candidate para beta multi-ciudad.

Definition of done:
1. Crash-free >= 99.5%.
2. Tiempo de carga p95 < 2.5s en pantallas clave.
3. Cero bloqueantes en reporte, aporte y validacion de clases/matches.
