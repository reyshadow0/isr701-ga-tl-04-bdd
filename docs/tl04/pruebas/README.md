# Prueba del diseño con tres nodos

Levanta el reparto del documento en una sola computadora, con datos ficticios.

| Nodo | `solicitudes` (CockroachDB) | `notificaciones` (PostgreSQL 17) |
|---|---|---|
| N1, campus Central | `n1` | `pg1`: avisos recientes |
| N2, campus La María | `n2` | `pg2`: avisos anteriores y copia de los recientes |
| N3, nube | `n3` | `pg3`: copia de los anteriores |

Los tres nodos comparten la misma máquina, así que los tiempos no sirven para hablar de la red entre campus.

## Encender

Con Docker Desktop abierto, desde `docs/tl04/pruebas`:

```powershell
docker compose run --rm preparar
```

La primera vez descarga las imágenes. Al final muestra una tabla con el líder de cada parte de `solicitudes`: el periodo
vigente en `sitio=central` y los cerrados en `sitio=lamaria`. Si algo queda a medias, borrar todo y empezar otra vez:

```powershell
docker compose down -v
```

## Steffanny: qué fragmentos lee cada consulta

```powershell
docker compose exec n1 cockroach sql --insecure -d presus -f /consultas/lecturas-solicitudes.sql
```

```powershell
docker compose exec pg1 psql -f /consultas/lecturas-notificaciones.sql
```

Anotar, para cada consulta de la tabla 1, si lee un fragmento o los dos, y qué cambia al agregar el periodo o la fecha.
Los comentarios de cada archivo dicen en qué fijarse.

## Luis: las tres reglas

```powershell
docker compose exec n1 cockroach sql --insecure -d presus -f /consultas/reglas-solicitudes.sql
```

```powershell
docker compose exec pg1 psql -f /consultas/reglas-notificaciones.sql
```

Anotar qué salió en completitud, reconstrucción y disyunción, en qué fragmento cayó cada aviso del corte y qué error da
la fila nula. El último error de cada archivo es el que se busca.

## Dayver: caída del líder

N1 se apaga mientras otra ventana sigue escribiendo. Si se apaga cuando ya terminó, no se ve el cambio de líder.

Abrir dos ventanas de PowerShell en `docs/tl04/pruebas` y dejar copiado en la ventana 2 el primer comando que le toca.

**Ventana 1.** Escribe en `solicitudes` durante dos minutos y anota la hora de cada intento. No hay que esperar a que
termine:

```powershell
docker compose exec n3 bash /consultas/escribir.sh 120
```

**Ventana 2.** A los 10 segundos, con la ventana 1 todavía escribiendo, apagar N1 de golpe:

```powershell
docker compose kill n1 pg1
```

En la ventana 1 una escritura tarda más que las otras y luego todo sigue. Unos 20 segundos después, en la ventana 2, mirar
quién lidera ahora:

```powershell
docker compose exec n3 cockroach sql --insecure -d presus -f /consultas/lider-vigente.sql
```

Y apagar N2, también antes de que termine la ventana 1:

```powershell
docker compose kill n2
```

Anotar cuánto tardó la primera escritura después de apagar N1, quién quedó de líder y qué pasa al apagar N2. Repetirlo
tres veces, con `docker compose down -v` y `docker compose run --rm preparar` entre una y otra, porque el tiempo cambia.

Después, en `pg2`, se comprueba que la copia de los avisos sigue ahí y qué pasa al escribir en ella:

```powershell
docker compose exec pg2 psql -c "SELECT count(*), max(id) FROM notificaciones_recientes"
```

```powershell
docker compose exec pg2 psql -c "INSERT INTO notificaciones_recientes (tipo, recurso_id, destinatario) VALUES ('PRUEBA', 'caida', gen_random_uuid()) RETURNING id"
```

La primera inserción falla por la secuencia. Se adelanta con esto y se repite la inserción:

```powershell
docker compose exec pg2 psql -c "SELECT setval('notificaciones_id_seq', (SELECT max(id) FROM notificaciones_recientes))"
```

## Qué sube cada uno

- `resultado-<nombre>.md`: fecha, computadora, qué se ejecutó, qué salió y si coincide con el documento.
- `captura-<nombre>.png`: la terminal con el resultado.

## Apagar

```powershell
docker compose down -v
```
