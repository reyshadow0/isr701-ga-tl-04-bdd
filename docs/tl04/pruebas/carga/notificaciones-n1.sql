-- N1: tabla global y avisos recientes (líder). Los avisos anteriores están en N2.
CREATE EXTENSION postgres_fdw;
CREATE SERVER n2 FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host 'pg2', dbname 'notificaciones');
CREATE USER MAPPING FOR presus SERVER n2 OPTIONS (user 'presus', password_required 'false');

CREATE SEQUENCE notificaciones_id_seq START 1001;
CREATE TABLE notificaciones (
  id           bigint       NOT NULL DEFAULT nextval('notificaciones_id_seq'),
  tipo         varchar(40)  NOT NULL,
  recurso_id   varchar(60)  NOT NULL,
  detalle      varchar(300),
  destinatario uuid         NOT NULL,
  fecha        timestamptz  NOT NULL DEFAULT now()
) PARTITION BY RANGE (fecha);

CREATE TABLE notificaciones_recientes PARTITION OF notificaciones (PRIMARY KEY (id))
  FOR VALUES FROM ('2026-10-26 00:00-05') TO (MAXVALUE);
CREATE FOREIGN TABLE notificaciones_anteriores PARTITION OF notificaciones
  FOR VALUES FROM (MINVALUE) TO ('2026-10-26 00:00-05') SERVER n2;

INSERT INTO notificaciones (tipo, recurso_id, detalle, destinatario, fecha)
SELECT 'SOLICITUD_CREADA', '00000000-0000-0000-0001-' || lpad(g::text, 12, '0'), 'Trabajo de prueba ' || g,
       ('00000000-0000-0000-0009-' || lpad((100 + g)::text, 12, '0'))::uuid,
       timestamptz '2026-11-09 08:00-05' + g * interval '1 day'
FROM generate_series(1, 12) AS g;

CREATE PUBLICATION recientes FOR TABLE notificaciones_recientes;
