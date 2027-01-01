-- Las tres reglas sobre notificaciones. Aquí los fragmentos son tablas de verdad: recientes en N1, anteriores en N2.
\echo === Completitud y disyunción: cada fila sale una sola vez, en el fragmento de su fecha
SELECT tableoid::regclass AS fragmento, count(*) AS filas, min(fecha)::date AS desde, max(fecha)::date AS hasta
FROM notificaciones GROUP BY 1 ORDER BY 1;
SELECT count(*) AS en_los_dos FROM
  (SELECT * FROM notificaciones_recientes INTERSECT SELECT * FROM notificaciones_anteriores) AS x;
\echo === Reconstrucción: la unión de los fragmentos contra la tabla (diferencia debe dar 0)
WITH u AS (SELECT * FROM notificaciones_recientes UNION ALL SELECT * FROM notificaciones_anteriores)
SELECT (SELECT count(*) FROM u) AS filas_union, (SELECT count(*) FROM notificaciones) AS filas_tabla,
       (SELECT count(*) FROM (SELECT * FROM notificaciones EXCEPT SELECT * FROM u) AS d) AS diferencia;
\echo === Dos avisos justo en el corte: el primero va a anteriores y el segundo a recientes
BEGIN;
INSERT INTO notificaciones (tipo, recurso_id, destinatario, fecha) VALUES
  ('PRUEBA', 'corte', gen_random_uuid(), '2026-10-25 23:59:59-05'),
  ('PRUEBA', 'corte', gen_random_uuid(), '2026-10-26 00:00:00-05')
RETURNING tableoid::regclass AS fragmento, fecha AT TIME ZONE 'America/Guayaquil' AS fecha;
ROLLBACK;
\echo === Un aviso sin fecha (debe dar error)
INSERT INTO notificaciones (tipo, recurso_id, destinatario, fecha) VALUES ('PRUEBA', 'nulo', gen_random_uuid(), NULL);
