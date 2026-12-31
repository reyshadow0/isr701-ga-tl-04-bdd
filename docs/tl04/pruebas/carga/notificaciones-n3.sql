-- N3: copia asíncrona de los avisos anteriores.
CREATE TABLE notificaciones_anteriores (
  id           bigint       PRIMARY KEY,
  tipo         varchar(40)  NOT NULL,
  recurso_id   varchar(60)  NOT NULL,
  detalle      varchar(300),
  destinatario uuid         NOT NULL,
  fecha        timestamptz  NOT NULL CHECK (fecha < '2026-10-26 00:00-05')
);
CREATE SUBSCRIPTION copia_anteriores CONNECTION 'host=pg2 dbname=notificaciones user=presus' PUBLICATION anteriores;
