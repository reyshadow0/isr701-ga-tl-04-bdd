-- Qué fragmentos lee cada consulta de notificaciones:
--   notificaciones_recientes                 está en N1
--   Foreign Scan (notificaciones_anteriores) obliga a preguntar a N2
\echo === C1: avisos de una solicitud, como está hoy en el código
EXPLAIN (COSTS OFF) SELECT * FROM notificaciones WHERE recurso_id = '00000000-0000-0000-0001-000000000005';
\echo === C1 con la fecha agregada
EXPLAIN (COSTS OFF) SELECT * FROM notificaciones
WHERE recurso_id = '00000000-0000-0000-0001-000000000005' AND fecha >= '2026-10-26 00:00-05';
\echo === C2: avisos de un estudiante, con la fecha
EXPLAIN (COSTS OFF) SELECT * FROM notificaciones
WHERE destinatario = '00000000-0000-0000-0009-000000000105' AND fecha >= '2026-10-26 00:00-05';
\echo === C3: los últimos 50, como está hoy en el código
EXPLAIN (COSTS OFF) SELECT * FROM notificaciones ORDER BY id DESC LIMIT 50;
\echo === C3 con la fecha agregada
EXPLAIN (COSTS OFF) SELECT * FROM notificaciones WHERE fecha >= '2026-10-26 00:00-05' ORDER BY id DESC LIMIT 50;
