#!/bin/bash
# Une los nodos, carga las solicitudes y pone cada líder en su sitio.
sql() { /cockroach/cockroach sql --insecure --host=n1 "$@"; }

for i in $(seq 1 30); do
  salida=$(/cockroach/cockroach init --insecure --host=n1 2>&1) && break
  [[ $salida == *"already been initialized"* ]] && break
  sleep 1
done
# Tienen que estar los tres nodos antes de crear los fragmentos
until [[ $(/cockroach/cockroach node status --insecure --host=n1 --format=tsv 2>/dev/null | grep -c "sitio=") -eq 3 ]]; do sleep 1; done
sleep 3

sql -f /carga/solicitudes.sql >/dev/null 2>/tmp/carga.log || { cat /tmp/carga.log; exit 1; }

# CockroachDB separa los fragmentos unos segundos después de crear la tabla
echo "Esperando a que se separen los fragmentos..."
RANGOS="[SHOW RANGES FROM INDEX solicitudes@solicitudes_pkey WITH DETAILS]"
for i in $(seq 1 60); do
  n=$(sql -d presus --format=tsv -e "SELECT count(*) FROM $RANGOS WHERE array_length(replicas, 1) = 3" | tail -1)
  [[ $n -ge 3 ]] && break
  sleep 1
done

# Los líderes se mueven solos según lease_preferences, pero puede tardar minutos. Aquí se mueven de una vez.
mover() {  # mover <sitio> <condición sobre start_key>
  destino=$(sql -d presus --format=tsv -e "SELECT DISTINCT replicas[array_position(replica_localities, 'sitio=$1')] FROM $RANGOS" | tail -1)
  sql -d presus -e "ALTER RANGE RELOCATE LEASE TO $destino FOR SELECT range_id FROM $RANGOS WHERE $2" >/dev/null
}
mover central "start_key LIKE '%SPA-2026-2027\"'"
mover lamaria "start_key NOT LIKE '%SPA-2026-2027\"'"

sql -d presus --format=table -f /consultas/lideres.sql
echo "Listo."
