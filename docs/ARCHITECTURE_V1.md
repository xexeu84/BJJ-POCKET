# Architecture v1 - BJJ Pocket

## 1. Client
1. App movil Expo React Native (Android + iOS).
2. Portal web (React/Next.js) para backoffice, academias y profesores.
3. Supabase Auth compartido para sesion y usuario.
4. Supabase RPC compartido para operaciones de negocio.
5. Mapa con Mapbox o Google Maps en mobile/web segun caso.

## 2. Backend (Supabase)
1. PostgreSQL + PostGIS.
2. RLS habilitado en tablas de negocio.
3. Triggers para:
   1. Validacion de check-in.
   2. Recompensas automaticas.
   3. Progreso de misiones.
   4. Recalculo de ranking semanal.
4. RPCs para simplificar cliente y evitar logica sensible en app.

## 3. Data domains
1. Identity:
   1. `auth.users`
   2. `profiles`
   3. Roles de perfil: `student`, `teacher`
2. Places:
   1. `academies`
   2. `quality_seal` en academias verificadas
3. Activity:
   1. `checkins`
   2. `open_mat_sessions`
   3. `open_mat_attendees`
   4. `class_sessions`
   5. `class_attendances`
4. Progress:
   1. `missions`
   2. `user_missions`
   3. `points_ledger`
   4. `weekly_rankings`
5. Achievements and Cards:
   1. `championships`
   2. `user_championship_results`
   3. `open_mat_matches`
   4. `user_open_mat_streaks`
   5. `collectible_cards`
   6. `championship_matches`
   7. `card_transfer_events`
6. Events Calendar:
   1. `bjj_events`
7. Teaching:
   1. `teaching_resources`
   2. `skill_catalog`
   3. `user_skill_achievements`
   4. `graduation_requirements`
8. Marketplace:
   1. `marketplace_listings`
   2. `marketplace_orders`
9. Collaborators:
   1. `collaborator_profiles`
10. Federation and Credentials:
   1. `federation_orgs`
   2. `user_federation_links`
   3. `federation_rank_snapshots`
   4. `user_training_titles`
   5. `federation_rank_feed_entries`
11. School OS (Academy Business):
   1. `academy_business_plans`
   2. `academy_student_enrollments`
   3. `school_finance_entries`
   4. `school_payroll_entries`
   5. `school_billing_documents`
   6. `school_inventory_items`
   7. `school_inventory_movements`
12. Crowdfunding:
   1. `athlete_crowdfunding_campaigns`
   2. `athlete_crowdfunding_card_offers`
   3. `athlete_crowdfunding_contributions`
   4. `athlete_crowdfunding_disbursements`
13. Safety and Women Support:
   1. `safety_incident_reports`
   2. `women_support_groups`
   3. `women_support_group_members`

## 4. Event flow
1. Check-in:
   1. App llama `create_checkin`.
   2. Trigger valida distancia y cooldown.
   3. Si es valido, se otorgan puntos.
   4. Se actualizan misiones.
   5. Se recalcula ranking semanal.
2. Open Mat attendance:
   1. Host marca asistencia.
   2. Trigger otorga recompensa.
   3. Se actualizan misiones.
   4. Se recalcula ranking semanal.
3. Open Mat match validation:
   1. Ganador reporta resultado con tokens NFC.
   2. Perdedor confirma con token NFC.
   3. Opcionalmente ambos usan carta coleccionable como medio de confirmacion.
   4. Solo confirmados afectan racha invicta.
   5. Hitos de racha mintean cartas + pack comun limitado.
4. Teaching database:
   1. Profesor crea/actualiza recursos de ensenanza via RPC.
   2. Recursos se almacenan por tipo, grupo objetivo y contenido.
   3. Validaciones de clase/campeonato requieren rol `teacher`.
5. Marketplace commission:
   1. Seller crea listing (academia, tienda o colaborador).
   2. Owner registra venta cerrada.
   3. Sistema calcula comision y margen del seller.
6. Federation sync:
   1. Usuario vincula perfil federativo.
   2. Usuario registra snapshot de ranking/afiliacion.
   3. Sistema otorga puntos y cartas por hitos de ranking.
   4. Si hay downgrade competitivo relevante, puede quemar carta rara de campeonato.
   5. Servicio backend ingiere feeds oficiales por federacion y sincroniza en lote a perfiles vinculados.
   6. Usuario puede lanzar auto-sync por `federation_code + external_member_id`.
7. Championships and events tracking:
   1. Backend ingiere campeonatos oficiales por federacion.
   2. Backend ingiere eventos BJJ (seminarios, camps, workshops, open mats, superfights).
   3. Cliente consume vistas separadas de calendario futuro y eventos celebrados.
7. Training titles:
   1. Usuario reporta titulo de formacion.
   2. Profesor valida titulo.
   3. Sistema otorga puntos + carta de logro.
8. Class attendance validation:
   1. Alumno solicita asistencia a sesion.
   2. Profesor confirma o rechaza presencia.
   3. Solo asistencias confirmadas impactan progresion.
9. Graduation module:
   1. Alumno reporta habilidades desde catalogo.
   2. Profesor valida habilidades.
   3. Progreso de graduacion combina asistencias confirmadas + habilidades verificadas.
   4. Alumno reclama recompensa cuando cumple umbral de cinta objetivo.
10. Championship duel transfer:
   1. Ganador reporta duelo de campeonato.
   2. Profesor valida duelo.
   3. Sistema transfiere automaticamente una carta rara transferible del perdedor al ganador.
11. School OS:
   1. Dueno de academia activa plan empresarial.
   2. Gestiona alumnos, cuotas, ingresos/gastos, nomina, documentos e inventario.
   3. Dashboard financiero se calcula por RPC en SQL.
12. Crowdfunding:
   1. Atleta activo crea campana vinculada a campeonato/evento.
   2. Atleta puede listar cartas coleccionables transferibles como recompensa.
   3. Comunidad aporta por donacion altruista o compra de carta.
   4. Atleta solicita desembolso con categoria de gasto y evidencia.
13. Safety and women support:
   1. Usuario envia reporte confidencial de acoso/agresion.
   2. Backend clasifica prioridad y gestiona estado de caso.
   3. Comunidad femenina opera grupos de soporte privados/publicos con membresia.

## 5. Cost strategy
1. Evitar microservicios en MVP.
2. Evitar workers dedicados en MVP.
3. Usar SQL y triggers para automatizacion basica.
4. Escalar solo cuando DAU y carga lo exijan.
5. Mantener producto sin paywalls y monetizar por comision de transacciones.
6. School OS reutiliza la misma base de datos y capa RPC para mantener costo operativo bajo.
7. Portal web y app movil comparten backend y modelo de datos para evitar duplicacion de costos.
