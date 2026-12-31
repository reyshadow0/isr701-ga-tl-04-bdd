-- N2: avisos anteriores (líder) y copia asíncrona de los recientes.
CREATE TABLE notificaciones_anteriores (
  id           bigint       PRIMARY KEY,
  tipo         varchar(40)  NOT NULL,
  recurso_id   varchar(60)  NOT NULL,
  detalle      varchar(300),
  destinatario uuid         NOT NULL,
  fecha        timestamptz  NOT NULL CHECK (fecha < '2026-10-26 00:00-05')
);
INSERT INTO notificaciones_anteriores
SELECT g, 'SOLICITUD_CREADA', '00000000-0000-0000-0002-' || lpad(g::text, 12, '0'), 'Trabajo de prueba ' || g,
       ('00000000-0000-0000-0009-' || lpad((200 + g)::text, 12, '0'))::uuid,
       timestamptz '2025-11-10 08:00-05' + g * interval '1 day'
FROM generate_series(1, 12) AS g;
CREATE PUBLICATION anteriores FOR TABLE notificaciones_anteriores;

-- La copia tiene su propia secuencia. La replicación lógica no la actualiza.
CREATE SEQUENCE notificaciones_id_seq START 1001;
CREATE TABLE notificaciones_recientes (
  id           bigint       PRIMARY KEY DEFAULT nextval('notificaciones_id_seq'),
  tipo         varchar(40)  NOT NULL,
  recurso_id   varchar(60)  NOT NULL,
  detalle      varchar(300),
  destinatario uuid         NOT NULL,
  fecha        timestamptz  NOT NULL DEFAULT now() CHECK (fecha >= '2026-10-26 00:00-05')
);
CREATE SUBSCRIPTION copia_recientes CONNECTION 'host=pg1 dbname=notificaciones user=presus' PUBLICATION recientes;
