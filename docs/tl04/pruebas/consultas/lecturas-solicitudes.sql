-- Qué fragmentos lee cada consulta de solicitudes. Mirar la línea "spans":
--   /'SPA-2026-2027'  lee solo el fragmento vigente
--   FULL SCAN         lee los dos fragmentos
SET index_recommendations_enabled = false;
\echo === C1: por id
EXPLAIN SELECT * FROM solicitudes WHERE id = '00000000-0000-0000-0001-000000000005';
\echo === C2: por estudiante, como está hoy en el código
EXPLAIN SELECT * FROM solicitudes WHERE estudiante_id = '00000000-0000-0000-0009-000000000105';
\echo === C2 con el periodo agregado
EXPLAIN SELECT * FROM solicitudes WHERE periodo = 'SPA-2026-2027' AND estudiante_id = '00000000-0000-0000-0009-000000000105';
\echo === C3: por periodo y estado
EXPLAIN SELECT * FROM solicitudes WHERE periodo = 'SPA-2026-2027' AND estado = 'REGISTRADA';
