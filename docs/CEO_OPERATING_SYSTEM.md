# CEO Operating System - BJJ Pocket

## 1. North Star
Construir la app de BJJ mas adictiva y util del mercado, con progreso real en academias reales y costos operativos extremadamente bajos.

## 2. Reglas no negociables
1. Presupuesto mensual de infraestructura: maximo 150 USD en fase MVP.
2. Toda feature debe mover al menos una metrica: activacion, retencion o sesiones semanales.
3. Nada de integraciones complejas externas en fase 1 sin ROI inmediato.
4. Cero tolerancia a check-ins falsos y abuso comunitario.
5. Tiempo de desarrollo se prioriza sobre perfeccion visual inicial.
6. Una sola base de codigo movil para Android e iOS.
7. El segmento kids es prioridad estrategica y debe tener roadmap propio trimestral.
8. El producto opera con dos roles oficiales: alumno y profesor.
9. El rol profesor debe tener base de datos de ensenanza con utilidad diaria real.
10. Suscripciones de usuario (alumno/profesor) son gratuitas; no hay paywall para conocimiento base.
11. La asistencia a clase solo es valida cuando el profesor confirma presencia.
12. Se habilita plan de pago B2B para academias (`School OS`) como producto separado.
13. Las mujeres son pilar estrategico con politica activa antiacoso y antiagresiones sexuales.
14. El producto se opera en dos superficies oficiales: app movil y portal web.

## 3. Criterio de decision de producto
1. Impacto esperado en D30.
2. Costo de implementacion en horas.
3. Riesgo operativo o legal.
4. Capacidad de medir resultado en menos de 2 semanas.
5. Si no se puede medir, no entra al sprint.

## 4. Jerarquia de prioridades (orden fijo)
1. Check-in real + anti-cheat.
2. Misiones y recompensas.
3. Seguimiento de clases y desarrollo educativo.
4. Base de datos de ensenanza para profesores.
5. Area kids y aprendizaje infantil.
6. Ranking y progresion.
7. Formacion y graduacion por habilidades y asistencia validada.
8. Open Mat y comunidad.
9. Marketplace y monetizacion.
10. School OS para academias.
11. Integraciones globales de federaciones.
12. Seguridad femenina, soporte y grupos de acompanamiento.

## 5. Reglas de gamificacion
1. Progreso por disciplina, no por pay-to-win.
2. Recompensas frecuentes y pequenas a diario.
3. Recompensas grandes por constancia semanal.
4. Competencia con tabla semanal reiniciable.
5. Recompensas cosmeticas primero; ventajas competitivas nunca.
6. Cartas coleccionables solo por logros verificables de alto impacto.
7. Habilidades y graduaciones requieren verificacion docente.
8. Cartas comunes limitadas pueden usarse para confirmacion de victoria.
9. Cartas raras de campeonatos pueden perderse por derrota o degradacion competitiva.

## 6. Regla de calidad de lanzamiento
1. Ninguna release sale si rompe check-in, ranking u Open Mat.
2. Crash-free rate objetivo: 99.5% en beta.
3. Tiempo maximo de carga de pantallas clave: 2 segundos.
4. Cada release debe incluir al menos una mejora visible para usuario.

## 7. Reglas de operaciones
1. Releases semanales.
2. Revision de KPIs todos los lunes.
3. Eliminacion inmediata de features sin uso.
4. Decisiones documentadas en `docs/DECISION_LOG.md`.
5. Deuda tecnica maxima por sprint: 20% de capacidad.

## 8. Seguridad y confianza
1. Ubicacion exacta nunca visible publicamente.
2. Moderacion de reportes en menos de 24 horas.
3. Auditoria de actividades sospechosas semanal.
4. Cuentas reincidentes se suspenden de ranking.
5. Cuentas kids con privacidad reforzada y visibilidad publica limitada por defecto.
6. Resultados Open Mat solo validos para streak si el perdedor confirma por NFC.
7. Reportes de acoso/agresion sexual con prioridad critica y trazabilidad obligatoria.

## 9. Monetizacion temprana
1. Suscripciones y modos premium: 100% gratis para alumnos y profesores.
2. Ingreso principal: comision por venta cerrada en app (academias, tiendas y colaboradores).
3. Comisiones aplicables: kimonos, equipo, clases, paquetes, recuperacion y alta de alumno nuevo.
4. Se prohbe monetizacion que afecte justicia competitiva.
5. Prioridad comercial: volumen transaccional, no bloqueo de funcionalidades.
6. `School OS` es el producto premium B2B para academias.
7. Crowdfunding para atletas activos como patrocinio trazable (campeonatos, viaje y alojamiento).
8. Crowdfunding con dos modalidades: compra de carta (recompensa) y donacion altruista.

## 10. Definicion de exito (12 meses)
1. 10,000 MAU.
2. 500 academias activas.
3. Retencion D30 >= 30%.
4. MRR positivo y crecimiento mensual sostenido.
5. Retencion D30 de usuarios kids >= 35%.

## 11. Kids Area (educacion infantil)
1. Objetivo: mejorar atencion, disciplina y constancia de ninos en clase de BJJ con dinamicas ludicas.
2. Principios:
   1. Misiones cortas de 3-8 minutos para evitar fatiga de atencion.
   2. Recompensas por esfuerzo, conducta y asistencia, no solo por resultados competitivos.
   3. Lenguaje visual simple, feedback inmediato y metas claras por semana.
3. Reglas de producto:
   1. Todo flujo kids debe poder ser supervisado por adulto (coach o tutor).
   2. Sin chat abierto no moderado entre menores.
   3. Sin exposicion de ubicacion historica para cuentas kids.
4. Sistema de progreso:
   1. Ruta White to Yellow.
   2. Medallas de disciplina, respeto, foco y trabajo en equipo.
   3. Misiones cooperativas por academia para pertenencia.
5. Metricas kids:
   1. Asistencia semanal promedio.
   2. Misiones kids completadas por semana.
   3. Retencion D7 y D30.

## 12. Roles de usuario
1. Alumno (`student`): entrena, registra clases, compite y progresa.
2. Profesor (`teacher`): valida clases/resultados, gestiona ensenanza y confirma asistencia real.

## 13. Federaciones y calidad
1. Los usuarios pueden vincular su perfil con federaciones/asociaciones para sincronizar afiliacion y ranking.
2. Rankings historicos y titulos verificados otorgan puntos y premios coleccionables.
3. Escuelas verificadas reciben sello de calidad (`quality_seal`) visible en mapa y perfil.
4. Colaboradores (osteopatas y fisioterapeutas) forman parte del ecosistema oficial.

## 14. School OS (plan de pago para academias)
1. Alcance: gestion de alumnos, cuotas, ingresos/gastos, nomina, facturas/recibos e inventario.
2. Acceso: solo academias propietarias verificadas.
3. Costos: MVP sobre SQL + RPC en la misma infraestructura.
4. Objetivo: generar MRR B2B sin romper la promesa de conocimiento base gratis.

## 15. Women Safety and Support
1. Principio: tolerancia cero a acoso y agresiones sexuales en el ecosistema.
2. Producto:
   1. Canal de reporte confidencial con seguimiento de estado.
   2. Grupos femeninos de soporte por ciudad/academia.
   3. Espacios privados de acompanamiento entre atletas.
3. Operacion:
   1. Casos criticos se elevan a cola prioritaria.
   2. Evidencia y resolucion quedan auditables.
