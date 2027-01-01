-- Qué nodo lidera ahora el fragmento vigente. Sirve también con un nodo caído.
SELECT lease_holder_locality AS lider_del_vigente
FROM [SHOW RANGE FROM TABLE solicitudes FOR ROW ('SPA-2026-2027', '00000000-0000-0000-0001-000000000001')];
