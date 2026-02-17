# PRD v1 - BJJ Pocket

## 1. Vision del producto
Construir una plataforma `app movil + portal web` de RPG deportivo geolocalizado para jiujitsu brasileno donde el usuario mejora en el mundo real asistiendo a academias, registrando y validando sus clases, participando en Open Mat y completando misiones, con conocimiento base totalmente gratuito.

## 2. Objetivo de negocio (90 dias)
1. Lanzar beta publica en 1 ciudad.
2. Activar 5 academias.
3. Llegar a 300 usuarios registrados.
4. Alcanzar retencion D30 >= 20%.
5. Mantener costo de infraestructura <= 150 USD/mes.
6. Alcanzar al menos 80 usuarios kids activos en la beta local.
7. Validar comisiones por ventas en app con al menos 50 transacciones trazables.
8. Cerrar 3 academias piloto en plan `School OS`.

## 3. Usuario objetivo
1. Alumno BJJ principiante-intermedio (16-40 anos).
2. Profesor/coach de academia que quiere visibilidad, comunidad y herramientas de ensenanza.
3. Competidor amateur que busca progreso medible.
4. Usuarios kids (6-14 anos) que necesitan foco y motivacion en clase.
5. Padres o tutores que buscan una herramienta educativa deportiva.
6. Colaboradores de salud deportiva (osteopatas y fisioterapeutas) vinculados al ecosistema BJJ.
7. Tiendas y academias que venden productos/servicios dentro del app.
8. Duenos/administradores de academias que necesitan sistema de gestion empresarial.
9. Mujeres atletas que requieren entorno seguro, soporte y red femenina activa.

## 4. Propuesta de valor
1. Entrenas en academias reales y ganas progreso digital.
2. Ranking local/global basado en constancia y actividad.
3. Open Mat social para descubrir sesiones y sparrings.
4. Misiones y recompensas para gamificar habitos saludables.
5. Ruta kids con dinamicas educativas para mejorar atencion, disciplina y participacion.
6. Seguimiento estructurado de clases con feedback del coach para acelerar desarrollo.
7. Suscripciones para alumnos/profesores son gratuitas para maximizar adopcion.
8. Vinculacion con federaciones y asociaciones para traer historial competitivo y afiliacion.
9. Auto-sync de ranking federativo por `federation_code + external_member_id`.
10. Titulos de formacion y ranking federativo convertidos en logros y cartas coleccionables.
11. Escuelas verificadas con sello de calidad visible.
12. Asistencia a clase valida solo con confirmacion explicita del profesor.
13. Graduacion guiada por asistencias confirmadas y habilidades verificadas.
14. Plan `School OS` para academias con gestion operativa y financiera integrada.
15. Modulo de seguridad femenina: antiacoso, antiagresiones sexuales y grupos de soporte.

## 5. Alcance MVP (P0)
1. Registro e inicio de sesion.
2. Perfil atleta: nombre, cinturon, peso, academia principal.
3. Mapa de academias con busqueda.
4. Check-in con GPS en academia.
5. Misiones diarias y semanales.
6. XP, nivel y monedas internas.
7. Ranking por ciudad y global.
8. Open Mat: crear, unirse, cancelar asistencia.
9. Notificaciones push basicas.
10. Panel admin basico para validar academias y moderar reportes.
11. Modo kids con misiones de clase enfocadas en habitos (foco, respeto, disciplina).
12. Validacion de progreso kids por coach.
13. Sistema de cartas coleccionables por logros grandes.
14. Validacion de resultados Open Mat por NFC con confirmacion del perdedor.
15. Registro de clases (tipo, foco, esfuerzo, aprendizaje) y resumen de desarrollo.
16. Validacion de clase por coach con feedback educativo.
17. Dos tipos de usuario con rol explicito: `student` (alumno) y `teacher` (profesor).
18. Base de datos de ensenanza para profesores (planes, tecnicas, drills y secuencias).
19. Marketplace de bajo costo con modelo de comision por venta.
20. Seccion de colaboradores: osteopatas y fisioterapeutas.
21. Conexion de perfil con federaciones/asociaciones y snapshots de ranking.
22. Registro y validacion de titulos de formacion con recompensas.
23. Sello de calidad para academias verificadas.
24. Sesiones de clase con solicitud de asistencia de alumno y confirmacion obligatoria del profesor.
25. Catalogo de habilidades y validacion docente de logros tecnicos.
26. Modulo de graduacion por cinta con requisitos configurables.
27. Plan B2B `School OS` para academias (alumnos, cuotas, finanzas, nomina, documentos e inventario).
28. Registro de combate de campeonato con transferencia automatica de carta rara al perder.
29. Seguimiento de campeonatos y eventos celebrados y por celebrar.
30. Crowdfunding para atletas competidores activos (patrocinio de campeonato, alojamiento y viaje).
31. Crowdfunding mixto: donacion altruista o compra de carta coleccionable como recompensa.
32. Mercado de cartas en crowdfunding con transferencia automatica al comprador.
33. Canal de reportes de seguridad con gestion de casos y estado.
34. Grupos femeninos de soporte por ciudad/academia.
35. Portal web operativo para academias/profesores/admin con acceso a School OS y moderacion.

## 6. Fuera de alcance v1 (P1/P2)
1. Integraciones automaticas en tiempo real con todas las federaciones mundiales.
2. AR avanzado.
3. Matching inteligente con IA.
4. Video analitica tecnica avanzada.
5. Procesamiento de pagos nativo dentro de app (v1 usa registro de venta/comision).

## 7. Mecanica ludica inicial
1. Cada check-in valido otorga XP y monedas.
2. Misiones diarias otorgan bonus por racha.
3. Open Mat completo otorga XP extra.
4. Ranking semanal se reinicia para incentivar competencia continua.
5. Insignias por hitos de asistencia, constancia y comunidad.
6. Misiones kids cortas por clase para reforzar atencion y conducta positiva.
7. Cartas unicas personalizadas para campeonatos ganados y rachas invictas (hito base: 100 victorias).
8. Sincronizar ranking federativo y titulos de formacion desbloquea recompensas verificables.
9. Logros grandes entregan un pack limitado de cartas comunes unicas por unidades.
10. Cartas comunes/raras pueden usarse como confirmacion de ganador en combates validados.
11. Si un atleta pierde combate de campeonato verificado, una carta rara transferible pasa al ganador.

## 8. Sistema de puntos (v1)
1. Check-in valido: +20 XP.
2. Mision diaria completada: +40 XP.
3. Mision semanal completada: +120 XP.
4. Participar Open Mat: +35 XP.
5. Organizar Open Mat con >= 3 asistentes: +60 XP.
6. Bonus de racha diaria (max 7 dias): +5 XP por dia de racha.
7. Vincular perfil federativo activo: +35 XP.
8. Snapshot federativo sincronizado: +25 XP (+bonus top 10).
9. Titulo de formacion verificado: +90 XP.
10. Asistencia de clase confirmada por profesor: +30 XP.
11. Habilidad verificada por profesor: +45 XP.
12. Recompensa de graduacion reclamada: +180 XP.

## 9. Reglas anti-cheat (v1)
1. Distancia maxima al gimnasio para check-in: 120 m.
2. Maximo 1 check-in por usuario por academia por dia.
3. Cooldown entre check-ins en academias distintas: 60 min.
4. Flags para revision manual si hay patrones sospechosos.

## 10. KPIs de producto
1. Activacion: porcentaje de usuarios que hacen primer check-in en 24h.
2. Engagement: DAU/WAU.
3. Engagement: misiones completadas por usuario por semana.
4. Retencion: D1.
5. Retencion: D7.
6. Retencion: D30.
7. Marketplace: academias activas por semana.
8. Marketplace: Open Mats creados por semana.
9. Calidad: porcentaje de check-ins invalidados por sospecha.
10. Kids: asistencia semanal promedio del segmento kids.
11. Kids: misiones kids completadas por usuario por semana.
12. Kids: retencion D30 de usuarios kids.
13. Cartas: cartas minteadas por semana.
14. Integridad: porcentaje de resultados Open Mat confirmados por NFC.
15. Clases: clases registradas por usuario por semana.
16. Clases: minutos de entrenamiento por usuario por semana.
17. Educacion: porcentaje de clases con validacion/feedback de coach.
18. Profesores: recursos de ensenanza creados por semana.
19. Profesores: porcentaje de profesores activos semanalmente.
20. Monetizacion: GMV mensual registrado en marketplace.
21. Monetizacion: comision neta mensual de plataforma.
22. Federaciones: perfiles vinculados por semana.
23. Federaciones: snapshots de ranking sincronizados por semana.
24. Formacion: titulos verificados por semana.
25. Calidad: academias con sello de calidad activo.
26. Asistencia: porcentaje de asistencias confirmadas por profesor.
27. Formacion: habilidades verificadas por semana.
28. Graduacion: usuarios listos para graduacion por cinta.
29. Graduacion: recompensas de graduacion reclamadas por semana.
30. School OS: academias con plan activo.
31. School OS: MRR mensual del plan academias.
32. School OS: churn mensual de academias.
33. Cartas: transferencias raras por derrota de campeonato.
34. Calendario: campeonatos futuros activos por semana.
35. Calendario: eventos celebrados registrados por semana.
36. Crowdfunding: campañas activas por semana.
37. Crowdfunding: monto total recaudado por mes.
38. Crowdfunding: porcentaje de aportes por compra de carta vs donacion altruista.
39. Seguridad: reportes de acoso/agresion sexual abiertos vs resueltos.
40. Comunidad: grupos femeninos activos por semana.

## 11. Eventos de analitica (minimos)
1. `sign_up_completed`
2. `profile_completed`
3. `academy_viewed`
4. `checkin_attempted`
5. `checkin_validated`
6. `mission_completed`
7. `openmat_created`
8. `openmat_joined`
9. `ranking_viewed`
10. `training_class_logged`
11. `training_class_validated`
12. `development_summary_viewed`
13. `role_selected`
14. `teaching_resource_saved`
15. `marketplace_sale_recorded`
16. `federation_profile_linked`
17. `federation_snapshot_submitted`
18. `training_title_submitted`
19. `training_title_verified`
20. `academy_quality_seal_granted`
21. `class_attendance_requested`
22. `class_attendance_confirmed`
23. `skill_achievement_submitted`
24. `skill_achievement_verified`
25. `graduation_reward_claimed`
26. `crowdfunding_campaign_created`
27. `crowdfunding_contribution_confirmed`
28. `crowdfunding_disbursement_requested`
29. `crowdfunding_card_offer_created`
30. `crowdfunding_card_purchase_confirmed`
31. `safety_report_submitted`
32. `safety_report_resolved`
33. `women_support_group_created`
34. `women_support_group_joined`

## 12. Requisitos no funcionales
1. App usable en Android e iOS con una sola base de codigo.
2. Portal web responsive para desktop y mobile web.
3. Respuesta de API <= 500 ms en operaciones comunes.
4. Disponibilidad backend >= 99% en beta.
5. Privacidad: no exponer ubicacion precisa historica a terceros.
6. Privacidad reforzada para menores y perfil publico limitado en cuentas kids.

## 13. Roadmap 90 dias (resumen)
1. Semanas 1-4: auth, perfil, academias y check-in.
2. Semanas 5-8: seguimiento de clases, asistencia validada por profesor, misiones, XP/nivel, ranking, Open Mat y modo kids.
3. Semanas 9-12: portal web (admin/profesor/academia), anti-cheat, graduacion por habilidades/asistencia, beta cerrada y lanzamiento local.

## 14. Criterios de aceptacion de MVP
1. Usuario puede registrarse, completar perfil y ver academias cercanas.
2. Usuario puede hacer check-in valido en academia real.
3. Usuario puede completar al menos 1 mision diaria y 1 semanal.
4. Usuario puede crear y unirse a Open Mat.
5. Ranking semanal muestra posicion por ciudad y global.
6. Equipo admin puede aprobar academias y revisar actividad sospechosa.
7. Cuenta kids puede completar misiones de clase y recibir feedback de progreso.
8. Coach puede validar progreso kids sin exponer informacion sensible del menor.
9. Usuario puede registrar clases y ver su resumen de desarrollo educativo.
10. Coach puede validar clases y dejar feedback formativo.
11. Usuario puede operar con rol alumno o profesor desde perfil.
12. Profesor puede crear y consultar su base de datos de ensenanza.
13. Marketplace permite registrar ventas y calcular comision de plataforma.
14. Usuarios pueden vincular perfil federativo y cargar ranking historico.
15. Titulos de formacion verificados generan puntos y cartas.
16. Academias verificadas muestran sello de calidad en el producto.
17. Ninguna asistencia de clase suma progreso si no fue confirmada por profesor.
18. Usuario puede consultar progreso de graduacion por cinta en tiempo real.
19. Usuario puede reclamar recompensa de graduacion al cumplir requisitos.
20. Academia con plan `School OS` puede operar control de alumnos, finanzas, nomina, documentos e inventario.
21. Derrota de campeonato verificada transfiere automaticamente una carta rara transferible al ganador.
22. Usuario puede crear reporte confidencial de acoso/agresion sexual con seguimiento de estado.
23. Usuario puede crear/unirse a grupos femeninos de soporte.

## 15. Area Kids (educacion infantil)
1. Objetivo:
   1. Mejorar atencion y participacion de ninos durante clases de BJJ.
2. Diseno de experiencia:
   1. Retos cortos por clase (3-8 minutos).
   2. Recompensas visuales inmediatas.
   3. Progreso por constancia, respeto y disciplina.
3. Misiones kids v1:
   1. Completar calentamiento sin pausas largas.
   2. Mantener foco en instrucciones del coach.
   3. Participar en pareja de trabajo con buena actitud.
4. Seguridad kids:
   1. Sin chat abierto no moderado.
   2. Sin geolocalizacion precisa visible para otros usuarios.
   3. Supervisado por adulto responsable en academia.
