#!/bin/bash
# Genera o compara el snapshot de un entorno (ejecutar desde la carpeta del repositorio).
#   ./scripts/snapshot.sh dev validate     -> compara con la referencia guardada
#   ./scripts/snapshot.sh test overwrite   -> guarda una nueva referencia
#
# La suscripción y el grupo de recursos son de prueba (no existen en Azure),
# pero uso siempre los mismos para que el snapshot salga igual cada vez.
set -e

bicep snapshot parameters/$1.bicepparam --mode $2 \
  --subscription-id 00000000-0000-0000-0000-000000000000 \
  --resource-group rg-comandina-$1 \
  --location eastus2

if [ "$2" = "validate" ]; then
  echo "OK: el snapshot de $1 no tiene diferencias con la referencia"
else
  echo "OK: referencia de $1 guardada en parameters/$1.snapshot.json"
fi
