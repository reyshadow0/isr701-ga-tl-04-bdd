# Resultado de la prueba de las tres reglas — Luis Quintero

- **Fecha:** 2027-01-01
- **Equipo:** `cachyos-x8125` — CachyOS Linux (`Linux 7.4.0-6-cachyos`), Intel Core i3-1115G4 (4 hilos), 15 GiB RAM
- **Docker:** Docker 29.10.2, Docker Compose 5.8.1
- **Imágenes usadas por el entorno:** `cockroachdb/cockroach:v26.4.3` y `postgres:17.12-alpine`

## Comandos ejecutados

Desde `docs/tl04/pruebas`:

```bash
docker compose run --rm preparar
docker compose exec n1 cockroach sql --insecure -d presus -f /consultas/reglas-solicitudes.sql
docker compose exec pg1 psql -f /consultas/reglas-notificaciones.sql
docker compose down -v
```

Al preparar el entorno de tres nodos, CockroachDB dejó el fragmento del periodo vigente con líder en `sitio=central` (N1) y los rangos de periodos cerrados con líder en `sitio=lamaria` (N2), todos con tres réplicas (`central`, `lamaria`, `nube`).

## 1. Reglas sobre `solicitudes` (CockroachDB)

```text
=== Completitud: filas que no caen en ningún fragmento (debe dar 0)
  sin_fragmento
-----------------
              0
(1 row)
=== Reconstrucción: la unión de los fragmentos contra la tabla (diferencia debe dar 0)
  filas_union | filas_tabla | diferencia
--------------+-------------+-------------
           36 |          36 |          0
(1 row)
=== Disyunción: filas que están en los dos fragmentos (debe dar 0)
  en_los_dos
--------------
           0
(1 row)
=== Un periodo nulo no cumple ningún predicado (los dos salen NULL)
   p   | no_p
-------+-------
  NULL | NULL
(1 row)
=== Por eso la tabla no lo acepta (debe dar error)
ERROR: null value in column "periodo" violates not-null constraint
SQLSTATE: 23502
ERROR: null value in column "periodo" violates not-null constraint
SQLSTATE: 23502
Failed running "sql"
```

## 2. Reglas sobre `notificaciones` (PostgreSQL 17)

```text
=== Completitud y disyunción: cada fila sale una sola vez, en el fragmento de su fecha
         fragmento         | filas |   desde    |   hasta    
---------------------------+-------+------------+------------
 notificaciones_recientes  |    12 | 2026-11-10 | 2026-11-21
 notificaciones_anteriores |    12 | 2025-11-11 | 2025-11-22
(2 rows)

 en_los_dos 
------------
          0
(1 row)

=== Reconstrucción: la unión de los fragmentos contra la tabla (diferencia debe dar 0)
 filas_union | filas_tabla | diferencia 
-------------+-------------+------------
          24 |          24 |          0
(1 row)

=== Dos avisos justo en el corte: el primero va a anteriores y el segundo a recientes
BEGIN
         fragmento         |        fecha        
---------------------------+---------------------
 notificaciones_anteriores | 2026-10-25 23:59:59
 notificaciones_recientes  | 2026-10-26 00:00:00
(2 rows)

INSERT 0 2
ROLLBACK
=== Un aviso sin fecha (debe dar error)
psql:/consultas/reglas-notificaciones.sql:19: ERROR:  no partition of relation "notificaciones" found for row
DETAIL:  Partition key of the failing row contains (fecha) = (null).
```

## Resumen y comparación con la sección 2

| Prueba | `solicitudes` | `notificaciones` | ¿Coincide con el documento? |
|---|---|---|---|
| **Completitud** | `sin_fragmento = 0` | 12 filas en `notificaciones_recientes` y 12 en `notificaciones_anteriores` (24 total) | Sí |
| **Reconstrucción** | `filas_union = 36`, `filas_tabla = 36`, `diferencia = 0` | `filas_union = 24`, `filas_tabla = 24`, `diferencia = 0` | Sí |
| **Disyunción** | `en_los_dos = 0` | `en_los_dos = 0` | Sí |
| **Corte de fecha** | No aplica (reparto por lista de `periodo`) | `2026-10-25 23:59:59` → `notificaciones_anteriores`; `2026-10-26 00:00:00` → `notificaciones_recientes` | Sí |
| **Fila con valor nulo** | `p` y `no_p` devuelven `NULL`; el `INSERT` falla con `ERROR: null value in column "periodo" violates not-null constraint` (`SQLSTATE: 23502`) | El `INSERT` falla con `ERROR: no partition of relation "notificaciones" found for row` (`DETAIL: Partition key of the failing row contains (fecha) = (null).`) | Sí, con un matiz en PostgreSQL |

La prueba confirma todo lo planteado en `docs/tl04/secciones/02-fragmentacion.tex`. Como detalle para ajustar el sábado 02/01: en PostgreSQL 17, aunque `fecha` también está declarada `NOT NULL`, al intentar insertar una fila con `fecha = NULL` en la tabla particionada el motor la rechaza antes por no encontrar partición (`no partition of relation "notificaciones" found for row`).

La captura de terminal con ambos comandos y sus salidas está en `captura-luis.png`.
