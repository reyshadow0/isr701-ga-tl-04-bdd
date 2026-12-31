-- Fragmentos de solicitudes en CockroachDB. La columna del reparto (periodo) va primero en la clave primaria.
CREATE DATABASE IF NOT EXISTS presus;
USE presus;
DROP TABLE IF EXISTS solicitudes;

CREATE TABLE solicitudes (
  periodo        VARCHAR(13)  NOT NULL,
  id             UUID         NOT NULL DEFAULT gen_random_uuid(),
  titulo_trabajo VARCHAR(300) NOT NULL,
  estudiante_id  UUID         NOT NULL,
  estado         VARCHAR(25)  NOT NULL,
  creada_en      TIMESTAMPTZ  NOT NULL DEFAULT now(),
  PRIMARY KEY (periodo, id),
  UNIQUE INDEX solicitudes_id (id)
) PARTITION BY LIST (periodo) (
  PARTITION vigente  VALUES IN ('SPA-2026-2027'),
  PARTITION cerrados VALUES IN (DEFAULT)
);

-- Tres réplicas, una por nodo. El líder del vigente se prefiere en N1 y el de los cerrados en N2.
ALTER PARTITION vigente OF TABLE solicitudes CONFIGURE ZONE USING
  num_replicas = 3,
  constraints = '{"+sitio=central": 1, "+sitio=lamaria": 1, "+sitio=nube": 1}',
  lease_preferences = '[[+sitio=central]]';
ALTER PARTITION cerrados OF TABLE solicitudes CONFIGURE ZONE USING
  num_replicas = 3,
  constraints = '{"+sitio=central": 1, "+sitio=lamaria": 1, "+sitio=nube": 1}',
  lease_preferences = '[[+sitio=lamaria]]';
ALTER INDEX solicitudes@solicitudes_id CONFIGURE ZONE USING
  num_replicas = 3,
  constraints = '{"+sitio=central": 1, "+sitio=lamaria": 1, "+sitio=nube": 1}',
  lease_preferences = '[[+sitio=central]]';

-- 12 solicitudes por periodo, con id fijo para poder buscarlas
INSERT INTO solicitudes (periodo, id, titulo_trabajo, estudiante_id, estado)
SELECT p.periodo,
       ('00000000-0000-0000-000' || p.n::STRING || '-' || lpad(g::STRING, 12, '0'))::UUID,
       'Trabajo de prueba ' || g::STRING,
       ('00000000-0000-0000-0009-' || lpad((p.n * 100 + g)::STRING, 12, '0'))::UUID,
       CASE WHEN p.n > 1 THEN 'EVALUADA' WHEN g <= 8 THEN 'INFORME_ENTREGADO' ELSE 'REGISTRADA' END
FROM (VALUES (1, 'SPA-2026-2027'), (2, 'SPA-2025-2026'), (3, 'SPA-2024-2025')) AS p (n, periodo),
     generate_series(1, 12) AS g;
