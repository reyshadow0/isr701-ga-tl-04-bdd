# Prueba de consultas sobre los fragmentos

**Responsable:** Steffanny del Rocío Loor Suárez  
**Fecha:** 01/01/2027

## Entorno de prueba

La prueba se realizó en una computadora con Windows 11 y Docker Desktop. Se levantaron tres nodos de CockroachDB 26.4.3 y tres de PostgreSQL 17.12, utilizando los datos ficticios preparados para el taller.

## Comandos ejecutados

```powershell
docker compose run --rm preparar
docker compose ps
docker compose exec n1 cockroach sql --insecure -d presus -f /consultas/lecturas-solicitudes.sql
docker compose exec pg1 psql -f /consultas/lecturas-notificaciones.sql
```

## Resultados de solicitudes

| Consulta | Resultado |
|---|---|
| C1: Por ID | Utiliza el índice secundario `solicitudes_id` y un `index join` |
| C2: Por estudiante | Realiza un `FULL SCAN` con 36 filas estimadas, considerando ambos fragmentos |
| C2: Con periodo | El recorrido se limita a 12 filas estimadas del periodo vigente |
| C3: Por periodo y estado | Solo se abarca las 12 filas estimadas del fragmento vigente |

Al agregar el periodo en C2 las filas estimadas para el recorrido disminuyeron de 36 a 12, lo que representa una reducción del 66,67 %. En C1, el plan utiliza un índice secundario por lo que no se puede determinar directamente qué fragmentos físicos fueron accedidos.

## Resultados de notificaciones

| Consulta | Resultado |
|---|---|
| C1: Avisos de una solicitud | Considera los fragmentos recientes y anteriores |
| C1: Con fecha | Considera solo las notificaciones recientes |
| C2: Avisos de un estudiante con fecha | Considera únicamente las notificaciones recientes |
| C3: Últimos 50 avisos | Considera ambos fragmentos mediante `Merge Append` |
| C3: Con fecha | Solamente se busca las notificaciones recientes |

En las consultas sin filtro de fecha aparece `Foreign Scan` sobre el fragmento de notificaciones anteriores ubicado en N2. Al agregar la fecha de corte del 26/10/2026, este fragmento deja de aparecer en el plan de ejecución.

## Comparación con el documento

Los resultados coinciden con la propuesta de fragmentación por periodo para solicitudes y por fecha para notificaciones. Agregar estos filtros permite limitar los fragmentos considerados por las consultas siempre que no se necesite consultar información histórica.

La prueba se realizó con `EXPLAIN`, por lo que los valores de CockroachDB corresponden a estimaciones del plan de ejecución. No se midieron los tiempos de comunicación entre campus ni se comprobó el comportamiento ante particiones de red.

## Evidencia

La siguiente captura muestra las líneas principales de los planes de ejecución obtenidos en ambas bases de datos.

![Resultados de las consultas](captura-steffanny.png)