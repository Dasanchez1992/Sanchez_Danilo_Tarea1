# Version para PowerShell (Windows) del script snapshot.sh
# Ejecutar desde la carpeta del repositorio:
#   .\scripts\snapshot.ps1 dev validate     -> compara con la referencia guardada
#   .\scripts\snapshot.ps1 test overwrite   -> guarda una nueva referencia
#
# La suscripcion y el grupo de recursos son de prueba (no existen en Azure),
# pero uso siempre los mismos para que el snapshot salga igual cada vez.
param(
    [string]$Entorno,
    [string]$Modo
)

bicep snapshot "parameters/$Entorno.bicepparam" --mode $Modo `
    --subscription-id 00000000-0000-0000-0000-000000000000 `
    --resource-group "rg-comandina-$Entorno" `
    --location eastus2

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($Modo -eq "validate") {
    Write-Host "OK: el snapshot de $Entorno no tiene diferencias con la referencia"
} else {
    Write-Host "OK: referencia de $Entorno guardada en parameters/$Entorno.snapshot.json"
}
