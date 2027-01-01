-- Las tres reglas sobre solicitudes. p: periodo = 'SPA-2026-2027'
\echo === Completitud: filas que no caen en ningún fragmento (debe dar 0)
SELECT count(*) AS sin_fragmento FROM solicitudes
WHERE (periodo = 'SPA-2026-2027' OR periodo <> 'SPA-2026-2027') IS NOT TRUE;
\echo === Reconstrucción: la unión de los fragmentos contra la tabla (diferencia debe dar 0)
WITH u AS (SELECT * FROM solicitudes WHERE periodo = 'SPA-2026-2027'
           UNION ALL SELECT * FROM solicitudes WHERE periodo <> 'SPA-2026-2027')
SELECT (SELECT count(*) FROM u) AS filas_union, (SELECT count(*) FROM solicitudes) AS filas_tabla,
       (SELECT count(*) FROM (SELECT * FROM solicitudes EXCEPT SELECT * FROM u)) AS diferencia;
\echo === Disyunción: filas que están en los dos fragmentos (debe dar 0)
SELECT count(*) AS en_los_dos FROM
  (SELECT id FROM solicitudes WHERE periodo = 'SPA-2026-2027'
   INTERSECT SELECT id FROM solicitudes WHERE periodo <> 'SPA-2026-2027');
\echo === Un periodo nulo no cumple ningún predicado (los dos salen NULL)
SELECT NULL::STRING = 'SPA-2026-2027' AS p, NULL::STRING <> 'SPA-2026-2027' AS no_p;
\echo === Por eso la tabla no lo acepta (debe dar error)
\set errexit=false
INSERT INTO solicitudes (periodo, titulo_trabajo, estudiante_id, estado)
VALUES (NULL, 'Sin periodo', gen_random_uuid(), 'REGISTRADA');
