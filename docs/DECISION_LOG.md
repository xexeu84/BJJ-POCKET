# Decision Log - BJJ Pocket

## 2026-02-17

### D-001 Product Scope
Decision:
Se aprueba MVP centrado en mapa de academias, check-in GPS, misiones, ranking y Open Mat.

Reason:
Es el menor alcance que genera loop ludico completo y permite validar retencion.

Impact:
Se posponen integraciones globales de federaciones a fase posterior.

### D-002 Architecture
Decision:
Stack base: Expo React Native + Supabase (Postgres/Auth/Storage) + Mapbox/Google Maps.

Reason:
Minimiza costo de desarrollo y operacion.

Impact:
Rapida salida a beta con una sola base de codigo.

### D-003 Anti-Cheat
Decision:
Check-in valido solo dentro de 120 metros de academia activa, con cooldown de 60 minutos.

Reason:
Reduce fraude en ranking con complejidad baja.

Impact:
Mayor confianza comunitaria y menos manipulacion de puntos.

### D-004 Ranking
Decision:
Ranking semanal global y por ciudad, recalculado automaticamente desde puntos.

Reason:
Competencia frecuente aumenta recurrencia.

Impact:
Usuarios nuevos pueden competir cada semana sin quedar bloqueados por historico.

### D-005 Product Economy
Decision:
Puntos automaticos:
1. Check-in valido: 20 XP, 5 coins.
2. Mision completada: recompensa segun plantilla de mision.
3. Open Mat asistido: 35 XP, 8 coins.
4. Bonus host Open Mat (>= 3 asistentes): 60 XP, 12 coins.

Reason:
Economia simple, clara y motivante.

Impact:
Permite balance rapido por configuracion de misiones.

### D-006 Quality Bar
Decision:
No release si hay regresion en check-in, ranking o Open Mat.

Reason:
Son los pilares del loop de producto.

Impact:
Menos deuda de confianza en beta.

### D-007 Kids Area as Core
Decision:
El area kids se aprueba como eje core del producto y entra en alcance MVP.

Reason:
Incrementa retencion temprana, mejora adherencia a clases y abre un canal educativo con alto valor para academias y familias.

Impact:
Se priorizan misiones kids, validacion por coach y privacidad reforzada para menores.

### D-008 Nearby Query as Default Map Strategy
Decision:
El mapa prioriza busqueda por radio geoespacial y usa ciudad como fallback.

Reason:
Mejora precision de descubrimiento de academias y reduce friccion para check-in.

Impact:
Se agrega funcion `list_academies_nearby(...)` y el cliente movil ordena por cercania real.

### D-009 Collectible Cards and NFC Match Validation
Decision:
Se aprueba modo de cartas coleccionables con mint por logros grandes y validacion NFC del resultado en Open Mat.

Reason:
Aumenta motivacion de largo plazo y agrega una capa fuerte de anti-cheat en rachas invictas.

Impact:
Se agregan `collectible_cards`, `open_mat_matches`, `user_open_mat_streaks`, `championships`, `user_championship_results` y RPCs de reporte/confirmacion.

### D-010 Class Tracking as Core Educational Pillar
Decision:
Se define seguimiento de clases y feedback educativo como capacidad core para todos los usuarios.

Reason:
Mejora desarrollo tecnico y disciplinario con datos de foco, esfuerzo y constancia semanal.

Impact:
Se agrega `training_class_logs`, RPCs de registro/validacion y resumen `my_development_summary()`.

### D-011 Dual User Roles and Teacher Knowledge Base
Decision:
Se formalizan dos tipos de usuario: `student` (alumno) y `teacher` (profesor), y se agrega base de datos de ensenanza para el rol profesor.

Reason:
Mejora control de permisos, evita validaciones falsas de coach y entrega utilidad diaria al profesor dentro del producto.

Impact:
Se agrega `profiles.role`, validaciones de rol en RPCs de coach, y el dominio `teaching_resources` con RPCs para guardar/consultar contenido de ensenanza.

### D-012 Free Access + Commission Marketplace + Federation Sync
Decision:
Toda modalidad de suscripcion se define gratuita; monetizacion pasa a comision por ventas dentro de app (academias, tiendas y colaboradores), con modulo de federaciones/titulos para recompensas verificables.

Reason:
Maximiza adopcion temprana, elimina friccion de pago y alinea ingresos al valor economico generado para academias/tiendas/colaboradores.

Impact:
Se agregan dominios `marketplace_*`, `collaborator_profiles`, `federation_*`, `user_training_titles`, y `quality_seal` en academias verificadas.

### D-013 Teacher-Confirmed Class Attendance + Graduation Module
Decision:
Se define que la asistencia de clase solo es valida con confirmacion de profesor, y se aprueba modulo de graduacion por asistencias confirmadas y habilidades verificadas.

Reason:
Evita fraude de presencia y convierte el progreso tecnico en un sistema medible y verificable.

Impact:
Se agregan `class_sessions`, `class_attendances`, `skill_catalog`, `user_skill_achievements`, `graduation_requirements` y RPCs de solicitud/confirmacion/progreso/recompensa.

### D-014 School OS Paid Plan + Competitive Card Economy
Decision:
Se aprueba `School OS` como plan de pago para academias (gestion empresarial completa) y se actualiza economia de cartas con packs comunes limitados, confirmacion por carta y transferencia automatica de carta rara en derrotas de campeonato.

Reason:
Permite monetizacion B2B sostenible sin romper el modelo gratuito para alumnos/profesores y refuerza el loop ludico competitivo con consecuencias reales verificables.

Impact:
Se agregan dominios `academy_business_plans`, `academy_student_enrollments`, `school_finance_entries`, `school_payroll_entries`, `school_billing_documents`, `school_inventory_*`, `championship_matches` y `card_transfer_events`, junto con RPCs de gestion y transferencia/quema automatica de cartas.

### D-015 Federation Ranking Feed + Auto Sync
Decision:
Se aprueba pipeline de feed federativo con ingestion masiva y sincronizacion automatica de rankings por `federation_code + external_member_id`.

Reason:
Reduce carga manual de atletas, mejora frescura del ranking y permite actualizar base de datos global de federaciones de forma trazable.

Impact:
Se agregan `federation_rank_feed_entries`, `ingest_federation_rank_feed(...)`, `sync_federation_rankings_from_feed(...)`, `sync_my_federation_rank_by_member(...)` y snapshot diario idempotente por division.

### D-016 Championships and Events Timeline
Decision:
Se aprueba calendario oficial para seguimiento de campeonatos y eventos BJJ, con vistas separadas de eventos celebrados y por celebrar.

Reason:
Mejora preparacion competitiva, descubrimiento de eventos y retencion al conectar entrenamiento con agenda real del ecosistema.

Impact:
Se agregan `bjj_events`, ingestion de feeds de campeonatos/eventos y RPCs de consulta de historico y calendario futuro.

### D-017 Crowdfunding for Active Competitors
Decision:
Se aprueba modulo de crowdfunding para atletas competidores activos, enfocado en patrocinio de campeonatos, gastos de viaje y alojamiento.

Reason:
Reduce barreras economicas para competir, mejora retencion del segmento competidor y agrega una capa social de apoyo comunitario.

Impact:
Se agregan `athlete_crowdfunding_campaigns`, `athlete_crowdfunding_contributions`, `athlete_crowdfunding_disbursements` y RPCs de creacion, aporte, desembolso y consulta.

### D-018 Crowdfunding Rewards via Collectible Cards
Decision:
Se aprueba sistema de canjeo en crowdfunding donde una modalidad de aporte es compra de carta coleccionable transferible; se mantiene donacion altruista sin recompensa.

Reason:
Aumenta conversion de apoyo al atleta con una recompensa digital verificable y preserva el canal social de apoyo sin intereses.

Impact:
Se agregan `athlete_crowdfunding_card_offers`, tipo de aporte (`altruistic_donation` / `card_purchase`) y RPCs para listar/ofertar/comprar cartas dentro de campanas.

### D-019 Women Safety Core: Anti-Harassment and Anti-Sexual Violence
Decision:
Se aprueba a mujeres como pilar del producto con modulo de seguridad (antiacoso, antiagresiones sexuales), soporte y grupos femeninos.

Reason:
Eleva confianza y permanencia del segmento femenino, reduce riesgo comunitario y convierte seguridad en capacidad core de producto.

Impact:
Se agregan `safety_incident_reports`, `women_support_groups`, `women_support_group_members` y RPCs de reporte, resolucion de casos y gestion de grupos de soporte.
