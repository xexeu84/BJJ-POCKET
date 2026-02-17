# RPC Reference - Supabase

## 1. upsert_my_profile
Purpose:
Crear o actualizar el perfil del usuario autenticado.

SQL call:
```sql
select upsert_my_profile(
  p_display_name := 'Alex',
  p_belt := 'white',
  p_weight_kg := 76,
  p_city := 'San Diego',
  p_country := 'US',
  p_home_academy_id := null
);
```

## 2. create_checkin
Purpose:
Registrar check-in con coordenadas. Valida anti-cheat y da puntos automaticamente.

SQL call:
```sql
select create_checkin(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_user_lat := 32.7157,
  p_user_lng := -117.1611,
  p_checkin_time := now()
);
```

## 3. join_open_mat_session
Purpose:
Unirse a sesion Open Mat con control de cupo y estado.

SQL call:
```sql
select join_open_mat_session(
  p_session_id := '00000000-0000-0000-0000-000000000000'
);
```

## 4. leave_open_mat_session
Purpose:
Salir de una sesion Open Mat como atleta.

SQL call:
```sql
select leave_open_mat_session(
  p_session_id := '00000000-0000-0000-0000-000000000000'
);
```

## 5. host_mark_open_mat_attendance
Purpose:
Host marca asistencia real de un atleta para activar recompensa de Open Mat.

SQL call:
```sql
select host_mark_open_mat_attendance(
  p_session_id := '00000000-0000-0000-0000-000000000000',
  p_attendee_user_id := '00000000-0000-0000-0000-000000000000',
  p_attended := true
);
```

## 6. list_academies
Purpose:
Listar academias activas con coordenadas lat/lng y sello de calidad para renderizar mapa con pines.

SQL call:
```sql
select * from list_academies(
  p_city := 'San Diego'
);
```

## 7. list_academies_nearby
Purpose:
Listar academias por radio en metros desde una coordenada, incluyendo sello de calidad.

SQL call:
```sql
select * from list_academies_nearby(
  p_lat := 32.7157,
  p_lng := -117.1611,
  p_radius_m := 10000,
  p_limit := 100
);
```

## 8. submit_kids_class_log
Purpose:
Registrar o actualizar progreso kids del dia para el usuario autenticado.

SQL call:
```sql
select submit_kids_class_log(
  p_focus_minutes := 8,
  p_warmup_completed := true,
  p_teamwork_completed := true,
  p_respect_completed := true,
  p_note := 'Buena concentracion'
);
```

## 9. coach_validate_kids_class_log
Purpose:
Validar o revertir validacion de un kids log desde una cuenta profesor (`teacher`).

SQL call:
```sql
select coach_validate_kids_class_log(
  p_log_id := '00000000-0000-0000-0000-000000000000',
  p_validate := true,
  p_note := 'Validado por coach'
);
```

## 10. create_open_mat_session (via table insert)
Purpose:
Crear sesion Open Mat desde cliente autenticado.

SQL call:
```sql
insert into open_mat_sessions (
  host_user_id,
  academy_id,
  title,
  gi_mode,
  start_at,
  end_at,
  capacity
)
values (
  auth.uid(),
  '00000000-0000-0000-0000-000000000000',
  'Open Mat Comunitario',
  'both',
  now() + interval '1 hour',
  now() + interval '3 hour',
  20
);
```

## 11. submit_open_mat_match_result
Purpose:
Ganador reporta resultado de combate Open Mat con tokens NFC de ambos atletas.
Opcionalmente adjunta carta coleccionable para reforzar confirmacion.

SQL call:
```sql
select submit_open_mat_match_result(
  p_session_id := '00000000-0000-0000-0000-000000000000',
  p_loser_user_id := '00000000-0000-0000-0000-000000000000',
  p_winner_nfc_token := 'winner-token',
  p_loser_nfc_token := 'loser-token',
  p_winner_card_id := null,
  p_note := 'Combate de sparring'
);
```

## 12. confirm_open_mat_match_result
Purpose:
Perdedor confirma o rechaza resultado usando su token NFC.
Opcionalmente adjunta su carta como confirmacion adicional.

SQL call:
```sql
select confirm_open_mat_match_result(
  p_match_id := '00000000-0000-0000-0000-000000000000',
  p_loser_nfc_token := 'loser-token',
  p_accept := true,
  p_loser_card_id := null
);
```

## 13. submit_championship_result
Purpose:
Atleta reporta resultado en campeonato para revision/validacion.

SQL call:
```sql
select submit_championship_result(
  p_championship_id := '00000000-0000-0000-0000-000000000000',
  p_position := 1,
  p_division := 'Adulto -76kg',
  p_note := 'Final por puntos'
);
```

## 14. verify_championship_result
Purpose:
Profesor valida resultado; si es campeon (posicion 1) se mintea carta automaticamente.

SQL call:
```sql
select verify_championship_result(
  p_result_id := '00000000-0000-0000-0000-000000000000',
  p_validate := true,
  p_note := 'Validado por coach'
);
```

## 15. collectible_cards (table query)
Purpose:
Consultar cartas coleccionables del usuario autenticado.

SQL call:
```sql
select id, title, rarity, source_type, created_at
from collectible_cards
where user_id = auth.uid()
order by created_at desc;
```

## 16. submit_training_class_log
Purpose:
Registrar clase del usuario con datos de foco, esfuerzo, duracion y aprendizaje.

SQL call:
```sql
select submit_training_class_log(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_class_type := 'gi',
  p_duration_minutes := 75,
  p_focus_score := 8,
  p_effort_score := 9,
  p_learning_note := 'Mejor control de guardia cerrada',
  p_class_day := current_date
);
```

## 17. coach_validate_training_class_log
Purpose:
Profesor valida log de clase y deja score/feedback educativo.

SQL call:
```sql
select coach_validate_training_class_log(
  p_log_id := '00000000-0000-0000-0000-000000000000',
  p_coach_score := 8,
  p_coach_feedback := 'Buen foco en transiciones y base estable.',
  p_validate := true
);
```

## 18. my_development_summary
Purpose:
Resumen de desarrollo personal para seguimiento de progreso (clases, minutos, foco, esfuerzo, constancia).

SQL call:
```sql
select * from my_development_summary();
```

## 19. set_my_profile_role
Purpose:
Definir tipo de usuario autenticado (`student` o `teacher`).

SQL call:
```sql
select set_my_profile_role(
  p_role := 'teacher'
);
```

## 20. upsert_teaching_resource
Purpose:
Profesor crea o actualiza un recurso de ensenanza (plan, tecnica, drill, secuencia, etc).

SQL call:
```sql
select upsert_teaching_resource(
  p_resource_id := null,
  p_title := 'Clase kids - control de distancia',
  p_resource_type := 'lesson_plan',
  p_target_group := 'kids',
  p_belt_focus := 'white',
  p_duration_minutes := 60,
  p_objective := 'Mejorar base y desplazamiento',
  p_content := 'Bloque 1: movilidad, Bloque 2: drill tecnico, Bloque 3: sparring guiado',
  p_tags := array['kids', 'fundamentos', 'distancia'],
  p_academy_id := null,
  p_is_archived := false
);
```

## 21. list_my_teaching_resources
Purpose:
Profesor consulta su base de datos de ensenanza.

SQL call:
```sql
select *
from list_my_teaching_resources(
  p_include_archived := false,
  p_target_group := null
);
```

## 22. upsert_collaborator_profile
Purpose:
Profesor crea o actualiza perfil de colaborador (osteopata/fisioterapeuta, etc).

SQL call:
```sql
select upsert_collaborator_profile(
  p_collaborator_id := null,
  p_display_name := 'Clinica Recovery BJJ',
  p_specialty := 'physiotherapist',
  p_academy_id := null,
  p_city := 'San Diego',
  p_country := 'US',
  p_bio := 'Especialistas en recuperacion deportiva para grapplers',
  p_contact_url := 'https://recovery.example',
  p_verified := true,
  p_is_active := true
);
```

## 23. list_collaborators
Purpose:
Listar colaboradores activos por ciudad/especialidad.

SQL call:
```sql
select *
from list_collaborators(
  p_city := 'San Diego',
  p_specialty := 'osteopath',
  p_limit := 50
);
```

## 24. upsert_marketplace_listing
Purpose:
Crear o actualizar listing de venta para academias, tiendas o colaboradores.

SQL call:
```sql
select upsert_marketplace_listing(
  p_listing_id := null,
  p_seller_type := 'academy',
  p_seller_profile_id := null,
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_collaborator_id := null,
  p_listing_type := 'kimono',
  p_title := 'Kimono Competicion Azul',
  p_description := 'Modelo ligero para torneo',
  p_price_cents := 12900,
  p_currency := 'USD',
  p_commission_bps := 900,
  p_is_active := true
);
```

## 25. record_marketplace_sale
Purpose:
Registrar venta cerrada y calcular comision de plataforma.

SQL call:
```sql
select record_marketplace_sale(
  p_listing_id := '00000000-0000-0000-0000-000000000000',
  p_quantity := 1,
  p_buyer_user_id := null,
  p_gross_amount_cents := 12900,
  p_external_reference := 'pos-2026-001',
  p_note := 'Venta en academia'
);
```

## 26. my_marketplace_sales_summary
Purpose:
Resumen de ventas/comision para owner de listings.

SQL call:
```sql
select *
from my_marketplace_sales_summary(
  p_days := 30
);
```

## 27. link_federation_profile
Purpose:
Vincular perfil del atleta con federacion/asociacion.

SQL call:
```sql
select link_federation_profile(
  p_federation_code := 'IBJJF',
  p_external_member_id := 'ATH-123456',
  p_athlete_name := 'Alex Fighter',
  p_membership_status := 'active',
  p_meta := '{"country":"US"}'::jsonb
);
```

## 28. submit_federation_rank_snapshot
Purpose:
Guardar snapshot de ranking/afiliacion federativa para historial y recompensas.

SQL call:
```sql
select submit_federation_rank_snapshot(
  p_link_id := '00000000-0000-0000-0000-000000000000',
  p_snapshot_day := current_date - 30,
  p_belt := 'blue',
  p_division := 'Adulto -76kg',
  p_rank_position := 3,
  p_ranking_points := 1120,
  p_source_url := 'https://federation.example/rank/athlete',
  p_membership_status := 'active'
);
```

## 28.1 sync_my_federation_rank_by_member
Purpose:
Sincronizar automaticamente ranking del usuario por `federation_code + external_member_id` usando feed federativo cargado.

SQL call:
```sql
select sync_my_federation_rank_by_member(
  p_federation_code := 'IBJJF',
  p_external_member_id := 'ATH-123456',
  p_snapshot_day := current_date
);
```

## 28.2 ingest_federation_rank_feed (service role)
Purpose:
Ingerir lote diario de rankings oficiales para una federacion.

SQL call:
```sql
select *
from ingest_federation_rank_feed(
  p_federation_code := 'IBJJF',
  p_snapshot_day := current_date,
  p_rows := '[
    {
      "external_member_id":"ATH-123456",
      "athlete_name":"Alex Fighter",
      "belt":"blue",
      "division":"Adulto -76kg",
      "rank_position":3,
      "ranking_points":1120,
      "membership_status":"active",
      "source_url":"https://ibjjf.com"
    }
  ]'::jsonb
);
```

## 28.3 sync_federation_rankings_from_feed (service role)
Purpose:
Aplicar feed diario a todos los perfiles vinculados de esa federacion.

SQL call:
```sql
select sync_federation_rankings_from_feed(
  p_federation_code := 'IBJJF',
  p_snapshot_day := current_date
);
```

## 29. submit_training_title
Purpose:
Reportar titulo de formacion para validacion docente.

SQL call:
```sql
select submit_training_title(
  p_title_name := 'Instructor Fundamentals',
  p_issuing_org := 'BJJ Association',
  p_level := 'advanced',
  p_issued_at := date '2025-09-10',
  p_proof_url := 'https://proof.example/cert/123',
  p_note := 'Curso oficial completado'
);
```

## 30. verify_training_title
Purpose:
Profesor valida titulo y dispara puntos/cartas al atleta.

SQL call:
```sql
select verify_training_title(
  p_title_id := '00000000-0000-0000-0000-000000000000',
  p_validate := true,
  p_note := 'Certificacion confirmada'
);
```

## 31. set_academy_quality_seal (service role)
Purpose:
Aplicar/revocar sello de calidad para academias verificadas.

SQL call:
```sql
select set_academy_quality_seal(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_quality_seal := 'verified',
  p_note := 'Cumple estandares de formacion y seguridad'
);
```

## 32. platform_commission_summary (service role)
Purpose:
Resumen global de comisiones de plataforma para control financiero.

SQL call:
```sql
select *
from platform_commission_summary(
  p_days := 30
);
```

## 33. create_class_session
Purpose:
Profesor crea sesion de clase para registrar asistencias validables.

SQL call:
```sql
select create_class_session(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_title := 'Clase Tecnica - Guard Passing',
  p_class_type := 'gi',
  p_starts_at := now() + interval '2 hour',
  p_ends_at := now() + interval '3 hour',
  p_capacity := 40,
  p_notes := 'Enfoque en knee slice y control lateral'
);
```

## 34. request_class_attendance
Purpose:
Alumno solicita asistencia a sesion de clase (pendiente de confirmacion de profesor).

SQL call:
```sql
select request_class_attendance(
  p_session_id := '00000000-0000-0000-0000-000000000000',
  p_student_note := 'Presente desde el inicio'
);
```

## 35. teacher_confirm_class_attendance
Purpose:
Profesor confirma o rechaza presencia; solo `confirmed` valida asistencia.

SQL call:
```sql
select teacher_confirm_class_attendance(
  p_attendance_id := '00000000-0000-0000-0000-000000000000',
  p_confirm := true,
  p_teacher_note := 'Asistencia completa y participacion activa'
);
```

## 36. my_class_attendance_summary
Purpose:
Resumen de asistencia del alumno (confirmadas/rechazadas/pendientes).

SQL call:
```sql
select *
from my_class_attendance_summary(
  p_days := 30
);
```

## 37. submit_skill_achievement
Purpose:
Alumno reporta habilidad del catalogo para revision docente.

SQL call:
```sql
select submit_skill_achievement(
  p_skill_id := '00000000-0000-0000-0000-000000000000',
  p_note := 'Ejecutada en sparring con control'
);
```

## 38. teacher_verify_skill_achievement
Purpose:
Profesor verifica/rechaza habilidad reportada por alumno.

SQL call:
```sql
select teacher_verify_skill_achievement(
  p_achievement_id := '00000000-0000-0000-0000-000000000000',
  p_validate := true,
  p_note := 'Tecnica consistente en clase'
);
```

## 39. my_graduation_progress
Purpose:
Progreso de graduacion por cinta basado en asistencias confirmadas + habilidades verificadas.

SQL call:
```sql
select *
from my_graduation_progress();
```

## 40. claim_graduation_reward
Purpose:
Alumno reclama recompensa de graduacion cuando cumple requisitos.

SQL call:
```sql
select claim_graduation_reward();
```

## 41. submit_championship_match
Purpose:
Ganador reporta duelo directo de campeonato para validacion docente y transferencia de carta al perder.

SQL call:
```sql
select submit_championship_match(
  p_championship_id := '00000000-0000-0000-0000-000000000000',
  p_loser_user_id := '00000000-0000-0000-0000-000000000000',
  p_note := 'Final de llave adulto -76kg'
);
```

## 42. verify_championship_match
Purpose:
Profesor valida duelo de campeonato. Si valida, transfiere automaticamente una carta rara del perdedor al ganador.

SQL call:
```sql
select verify_championship_match(
  p_match_id := '00000000-0000-0000-0000-000000000000',
  p_validate := true,
  p_note := 'Resultado confirmado por mesa oficial'
);
```

## 43. upsert_academy_business_plan
Purpose:
Activar/actualizar plan de pago `School OS` para academia (solo owner de academia).

SQL call:
```sql
select upsert_academy_business_plan(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_plan_tier := 'school_os_lite',
  p_status := 'active',
  p_monthly_price_cents := 9900,
  p_max_active_students := 200,
  p_trial_days := 14,
  p_modules := '{"billing":true,"payroll":true,"inventory":true}'::jsonb
);
```

## 44. upsert_academy_student_enrollment
Purpose:
Crear/actualizar alumno de academia para gestion de mensualidades.

SQL call:
```sql
select upsert_academy_student_enrollment(
  p_enrollment_id := null,
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_student_user_id := '00000000-0000-0000-0000-000000000000',
  p_status := 'active',
  p_monthly_fee_cents := 12000,
  p_joined_on := current_date,
  p_left_on := null,
  p_note := 'Plan mensual kids'
);
```

## 45. record_school_finance_entry
Purpose:
Registrar ingreso/gasto contable de la academia.

SQL call:
```sql
select record_school_finance_entry(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_entry_type := 'income',
  p_category := 'membership',
  p_amount_cents := 12000,
  p_occurred_on := current_date,
  p_description := 'Mensualidad febrero',
  p_related_enrollment_id := null,
  p_related_marketplace_order_id := null
);
```

## 46. record_school_payroll_entry
Purpose:
Registrar nomina y crear automaticamente gasto de payroll en finanzas.

SQL call:
```sql
select record_school_payroll_entry(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_staff_name := 'Coach Bruno',
  p_gross_amount_cents := 180000,
  p_tax_withholding_cents := 20000,
  p_pay_date := current_date,
  p_staff_user_id := null,
  p_note := 'Pago mensual coach principal'
);
```

## 47. issue_school_billing_document
Purpose:
Emitir factura/recibo para control documental de academia.

SQL call:
```sql
select issue_school_billing_document(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_document_type := 'invoice',
  p_document_number := 'INV-2026-0001',
  p_amount_cents := 12000,
  p_student_user_id := '00000000-0000-0000-0000-000000000000',
  p_enrollment_id := null,
  p_issue_date := current_date,
  p_due_date := current_date + 7,
  p_currency := 'USD',
  p_status := 'issued',
  p_note := 'Mensualidad marzo'
);
```

## 48. upsert_school_inventory_item
Purpose:
Crear/actualizar item de inventario (kimonos, rashguards, etc).

SQL call:
```sql
select upsert_school_inventory_item(
  p_item_id := null,
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_sku := 'KIM-ULTRA-A2-BLACK',
  p_title := 'Kimono Ultra A2 Black',
  p_stock_qty := 15,
  p_reorder_threshold := 5,
  p_cost_cents := 7000,
  p_price_cents := 12900,
  p_is_active := true
);
```

## 49. record_school_inventory_movement
Purpose:
Registrar entrada/salida de stock con ajuste automatico de inventario.

SQL call:
```sql
select record_school_inventory_movement(
  p_item_id := '00000000-0000-0000-0000-000000000000',
  p_movement_type := 'out',
  p_quantity := 1,
  p_unit_cost_cents := null,
  p_note := 'Venta en tienda de academia'
);
```

## 50. school_business_dashboard_summary
Purpose:
Resumen de negocio de academia (income, expense, cashflow, alumnos activos, docs pendientes, low stock).

SQL call:
```sql
select *
from school_business_dashboard_summary(
  p_academy_id := '00000000-0000-0000-0000-000000000000',
  p_days := 30
);
```

## 51. list_upcoming_championship_events
Purpose:
Listar campeonatos por celebrar (calendario futuro).

SQL call:
```sql
select *
from list_upcoming_championship_events(
  p_from_day := current_date,
  p_days_ahead := 180,
  p_federation_code := null,
  p_city := null,
  p_limit := 100
);
```

## 52. list_past_championship_events
Purpose:
Listar campeonatos celebrados (historico reciente).

SQL call:
```sql
select *
from list_past_championship_events(
  p_to_day := current_date,
  p_days_back := 365,
  p_federation_code := null,
  p_city := null,
  p_limit := 100
);
```

## 53. upsert_bjj_event
Purpose:
Profesor crea/actualiza evento BJJ (seminario, camp, open mat, workshop, etc).

SQL call:
```sql
select upsert_bjj_event(
  p_event_id := null,
  p_federation_code := 'IBJJF',
  p_external_event_id := null,
  p_event_type := 'seminar',
  p_status := 'scheduled',
  p_title := 'Seminario Guard Passing',
  p_organizer := 'Alliance San Diego',
  p_description := 'Clase especial con invitado internacional',
  p_starts_at := now() + interval '10 day',
  p_ends_at := now() + interval '10 day 3 hour',
  p_registration_deadline := now() + interval '8 day',
  p_city := 'San Diego',
  p_country := 'US',
  p_venue_name := 'Alliance HQ',
  p_source_url := 'https://example.com/event',
  p_is_featured := true,
  p_is_active := true,
  p_meta := '{}'::jsonb
);
```

## 54. list_upcoming_bjj_events
Purpose:
Listar eventos BJJ por celebrar (ademas de campeonatos).

SQL call:
```sql
select *
from list_upcoming_bjj_events(
  p_from_at := now(),
  p_days_ahead := 180,
  p_event_type := null,
  p_federation_code := null,
  p_city := null,
  p_limit := 100
);
```

## 55. list_past_bjj_events
Purpose:
Listar eventos BJJ celebrados.

SQL call:
```sql
select *
from list_past_bjj_events(
  p_to_at := now(),
  p_days_back := 365,
  p_event_type := null,
  p_federation_code := null,
  p_city := null,
  p_limit := 100
);
```

## 56. ingest_championship_events_feed (service role)
Purpose:
Ingerir lote de campeonatos oficiales (celebrados y futuros) desde federaciones/plataformas.

SQL call:
```sql
select *
from ingest_championship_events_feed(
  p_federation_code := 'IBJJF',
  p_rows := '[
    {
      "external_event_id":"IBJ-2026-PANS",
      "name":"Pan Championship 2026",
      "organization":"IBJJF",
      "tier":"continental",
      "importance_score":88,
      "event_date":"2026-03-19",
      "event_end_date":"2026-03-24",
      "status":"scheduled",
      "city":"Kissimmee",
      "country":"US",
      "source_url":"https://ibjjf.com"
    }
  ]'::jsonb
);
```

## 57. ingest_bjj_events_feed (service role)
Purpose:
Ingerir lote de eventos BJJ (seminarios, camps, open mats, workshops, superfights).

SQL call:
```sql
select *
from ingest_bjj_events_feed(
  p_federation_code := 'AJP',
  p_rows := '[
    {
      "external_event_id":"AJP-SEM-2026-01",
      "event_type":"seminar",
      "status":"scheduled",
      "title":"AJP Rules Seminar",
      "organizer":"AJP",
      "starts_at":"2026-04-10T10:00:00Z",
      "ends_at":"2026-04-10T13:00:00Z",
      "city":"Abu Dhabi",
      "country":"AE",
      "source_url":"https://ajptour.com/en"
    }
  ]'::jsonb
);
```

## 58. create_crowdfunding_campaign
Purpose:
Crear campana de crowdfunding para atleta competidor activo.

SQL call:
```sql
select create_crowdfunding_campaign(
  p_title := 'Road to Pan Championship 2026',
  p_story := 'Necesito apoyo para vuelo, alojamiento e inscripcion.',
  p_goal_amount_cents := 250000,
  p_currency := 'USD',
  p_starts_at := now(),
  p_ends_at := now() + interval '45 day',
  p_championship_id := null,
  p_bjj_event_id := null,
  p_city := 'San Diego',
  p_country := 'US',
  p_expense_breakdown := '{"travel":120000,"lodging":90000,"registration":40000}'::jsonb
);
```

## 59. contribute_to_crowdfunding_campaign
Purpose:
Registrar aporte de un usuario a campana activa.

SQL call:
```sql
select contribute_to_crowdfunding_campaign(
  p_campaign_id := '00000000-0000-0000-0000-000000000000',
  p_amount_cents := 5000,
  p_is_anonymous := false,
  p_note := 'Vamos campeon',
  p_external_reference := null,
  p_contribution_kind := 'altruistic_donation'
);
```

## 59.1 create_crowdfunding_card_offer
Purpose:
Crear oferta de carta coleccionable como recompensa dentro de campana.

SQL call:
```sql
select create_crowdfunding_card_offer(
  p_campaign_id := '00000000-0000-0000-0000-000000000000',
  p_card_id := '00000000-0000-0000-0000-000000000000',
  p_ask_amount_cents := 15000,
  p_note := 'Carta unica del campamento pre-torneo'
);
```

## 59.2 buy_crowdfunding_reward_card
Purpose:
Comprar carta de recompensa en crowdfunding (aporta y transfiere la carta en la misma transaccion).

SQL call:
```sql
select buy_crowdfunding_reward_card(
  p_offer_id := '00000000-0000-0000-0000-000000000000',
  p_is_anonymous := false,
  p_note := 'Apoyo total para tu viaje',
  p_external_reference := null
);
```

## 59.3 list_campaign_card_offers
Purpose:
Listar ofertas de cartas de una campana.

SQL call:
```sql
select *
from list_campaign_card_offers(
  p_campaign_id := '00000000-0000-0000-0000-000000000000',
  p_only_active := true
);
```

## 60. request_crowdfunding_disbursement
Purpose:
Atleta solicita desembolso de fondos recaudados para gasto especifico (viaje/alojamiento/inscripcion/etc).

SQL call:
```sql
select request_crowdfunding_disbursement(
  p_campaign_id := '00000000-0000-0000-0000-000000000000',
  p_amount_cents := 40000,
  p_category := 'registration',
  p_description := 'Inscripcion oficial torneo',
  p_proof_url := 'https://example.com/proof/invoice-123'
);
```

## 61. list_active_crowdfunding_campaigns
Purpose:
Listar campanas de crowdfunding activas y su progreso de financiacion.

SQL call:
```sql
select *
from list_active_crowdfunding_campaigns(
  p_city := null,
  p_country := 'US',
  p_limit := 100
);
```

## 62. my_crowdfunding_summary
Purpose:
Resumen personal de crowdfunding (campanas creadas, recaudado, aportes realizados).

SQL call:
```sql
select *
from my_crowdfunding_summary();
```

## 63. resolve_crowdfunding_disbursement (service role)
Purpose:
Aprobar o rechazar solicitud de desembolso de campana.

SQL call:
```sql
select resolve_crowdfunding_disbursement(
  p_disbursement_id := '00000000-0000-0000-0000-000000000000',
  p_approve := true
);
```

## 64. submit_safety_incident_report
Purpose:
Crear reporte confidencial antiacoso/antiagresion sexual con trazabilidad de estado.

SQL call:
```sql
select submit_safety_incident_report(
  p_incident_type := 'sexual_harassment',
  p_description := 'Comentario y contacto inapropiado durante entrenamiento',
  p_accused_user_id := null,
  p_academy_id := null,
  p_class_session_id := null,
  p_open_mat_session_id := null,
  p_incident_at := now() - interval '1 day',
  p_location_note := 'Area de tatami principal',
  p_evidence_url := null,
  p_confidential := true
);
```

## 65. my_safety_incident_reports
Purpose:
Consultar reportes de seguridad creados por el usuario autenticado.

SQL call:
```sql
select *
from my_safety_incident_reports(
  p_limit := 100
);
```

## 66. resolve_safety_incident_report (service role)
Purpose:
Actualizar estado/prioridad/resolucion de un caso de seguridad.

SQL call:
```sql
select resolve_safety_incident_report(
  p_report_id := '00000000-0000-0000-0000-000000000000',
  p_status := 'resolved',
  p_priority := 5,
  p_resolution_note := 'Caso escalado y medidas aplicadas',
  p_assigned_to := null
);
```

## 67. create_women_support_group
Purpose:
Crear grupo femenino de soporte (publico o privado).

SQL call:
```sql
select create_women_support_group(
  p_name := 'Women BJJ Support - San Diego',
  p_description := 'Grupo de acompanamiento y seguridad para atletas',
  p_academy_id := null,
  p_city := 'San Diego',
  p_country := 'US',
  p_visibility := 'private'
);
```

## 68. join_women_support_group
Purpose:
Unirse a un grupo femenino de soporte.

SQL call:
```sql
select join_women_support_group(
  p_group_id := '00000000-0000-0000-0000-000000000000'
);
```

## 69. leave_women_support_group
Purpose:
Salir de un grupo femenino de soporte.

SQL call:
```sql
select leave_women_support_group(
  p_group_id := '00000000-0000-0000-0000-000000000000'
);
```

## 70. list_women_support_groups
Purpose:
Listar grupos femeninos visibles para el usuario (publicos + miembros).

SQL call:
```sql
select *
from list_women_support_groups(
  p_city := null,
  p_country := 'US',
  p_limit := 100
);
```

## 71. bootstrap_my_portal_workspace
Purpose:
Provisionar workspace base del usuario autenticado para que el portal funcione end-to-end sin configuracion manual de IDs.

SQL call:
```sql
select *
from bootstrap_my_portal_workspace(
  p_make_teacher := true,
  p_city := 'San Diego',
  p_country := 'US'
);
```

## Notas de seguridad
1. `grant_points`, `progress_missions_for_event` y `refresh_weekly_rankings` no estan expuestas a usuarios autenticados.
2. El usuario final usa solo RPCs de producto.
3. Reglas de RLS siguen activas para consultas directas desde cliente.
4. Validaciones de coach (`kids`, `clases`, `campeonatos`) exigen rol `teacher`.
5. `set_academy_quality_seal(...)` y `platform_commission_summary(...)` son solo `service_role`.
6. `marketplace_orders` se registra via `record_marketplace_sale(...)` para mantener calculo consistente de comision.
7. Asistencia de clase solo cuenta para progreso cuando `teacher_confirm_class_attendance(...)` marca `confirmed`.
8. RPCs de `School OS` requieren ser owner de academia (`academies.created_by`).
9. Transferencia de carta rara por campeonato solo ocurre tras `verify_championship_match(...)`.
10. `ingest_federation_rank_feed(...)` y `sync_federation_rankings_from_feed(...)` son solo `service_role`.
11. `sync_my_federation_rank_by_member(...)` permite auto-sync individual sin exponer feed bruto al cliente.
12. `ingest_championship_events_feed(...)` y `ingest_bjj_events_feed(...)` son solo `service_role`.
13. `resolve_crowdfunding_disbursement(...)` se ejecuta solo con `service_role`.
14. `contribute_to_crowdfunding_campaign(...)` usa `p_contribution_kind='altruistic_donation'`; para recompensa con carta usar `buy_crowdfunding_reward_card(...)`.
15. `resolve_safety_incident_report(...)` se ejecuta solo con `service_role`.
16. Reportes de seguridad se crean por `submit_safety_incident_report(...)` y mantienen confidencialidad por defecto.
