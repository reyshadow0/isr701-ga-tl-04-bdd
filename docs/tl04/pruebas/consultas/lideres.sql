-- Quién lidera cada parte de solicitudes. Los periodos cerrados quedan en dos rangos: antes y después del vigente.
SELECT start_key AS desde, end_key AS hasta, lease_holder_locality AS lider, replica_localities AS replicas
FROM [SHOW RANGES FROM INDEX solicitudes@solicitudes_pkey WITH DETAILS];
