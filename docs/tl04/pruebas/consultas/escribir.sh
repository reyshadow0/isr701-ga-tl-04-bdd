#!/bin/bash
# Cambia el estado de una solicitud del periodo vigente una y otra vez, conectado a N3, y anota la hora (de Ecuador)
# y lo que tardó cada intento.
# Uso: bash /consultas/escribir.sh [segundos]
fin=$((SECONDS + ${1:-60}))
while ((SECONDS < fin)); do
  inicio=$(date +%s%3N)
  if timeout 8 /cockroach/cockroach sql --insecure --host=n3 -d presus \
      -e "UPDATE solicitudes SET estado = 'INFORME_ENTREGADO' WHERE periodo = 'SPA-2026-2027' AND id = '00000000-0000-0000-0001-000000000001'" \
      >/dev/null 2>&1; then r="ok"; else r="SIN RESPUESTA"; fi
  echo "$(TZ='<-05>5' date +%T)  $r  $(($(date +%s%3N) - inicio)) ms"
  sleep 0.5
done
