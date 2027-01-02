# Prueba de la caída de los nodos

Mario Castro Coello, 2 de enero de 2027. Windows 11 con Docker Desktop, los tres nodos en la misma computadora.

## Qué se ejecutó

El entorno se levantó con `docker compose run --rm preparar`. En una ventana se dejó escribiendo a N3 durante dos minutos:

```powershell
docker compose exec n3 bash /consultas/escribir.sh 120
```

En otra ventana, mientras la primera seguía, se apagó N1, se consultó el líder y se apagó N2:

```powershell
docker compose kill n1 pg1
docker compose exec n3 cockroach sql --insecure -d presus -f /consultas/lider-vigente.sql
docker compose kill n2
```

## Qué salió

| Momento | Escrituras en `solicitudes` |
|---|---|
| Con los tres nodos | Entre 187 y 285 ms |
| Al apagar N1 | Una escritura tardó 3968 ms y se confirmó |
| Con N2 y N3 | Entre 179 y 300 ms. El líder del periodo vigente pasó a `sitio=lamaria` (N2) |
| Al apagar también N2 | Siete intentos seguidos sin respuesta, con 8 segundos de espera en cada uno |

Parte de la salida:

```text
12:00:14  ok  285 ms
12:00:18  ok  3968 ms
12:00:19  ok  259 ms
...
12:00:56  ok  202 ms
12:01:04  SIN RESPUESTA  8010 ms
12:01:13  SIN RESPUESTA  8013 ms
```

## Comparación con el documento

Coincide con la sección 3. Con un nodo caído quedan dos réplicas, que son mayoría: se elige otro líder y se sigue
escribiendo. Con dos caídos no hay mayoría y la tabla se detiene.

Es una sola corrida, así que los 3,97 segundos son un ejemplo y no un promedio. Cada tiempo incluye abrir el cliente de
CockroachDB. Como todo corre en una computadora, tampoco dice nada de la red entre los campus.

## Otras comprobaciones

El 31 de diciembre se corrieron también las consultas de lectura, las tres reglas y la copia de avisos en `pg2`. Las
reglas se cumplieron en las dos tablas. En `pg2` la primera inserción falló porque la secuencia seguía en 1001; después
de adelantarla con `setval`, el aviso entró con el `id` 1013.

La captura muestra las dos ventanas. A la izquierda llega hasta las 12:00:41; lo que siguió está en la salida de arriba.

![Caída de N1 y N2](captura-mario.png)
