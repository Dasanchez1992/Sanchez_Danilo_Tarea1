# Sanchez_Danilo_Tarea1

**Tarea S1 – Implementación de infraestructura reproducible con Bicep**
Danilo Sánchez · Diplomado DevOps – UDLA

**Video:** https://drive.google.com/file/d/1-jgga9F4cVtrbhjKNCnmpgpdjZC5Xznu/view?usp=sharing

## 1. Descripción de la solución

Para esta tarea partí del proyecto Bicep que hicimos en clase. Ese proyecto crea una cuenta de almacenamiento para los entornos **dev** y **test** usando la misma plantilla (`main.bicep`) y un archivo de parámetros para cada entorno.

Comercial Andina necesita recuperar documentos que se eliminan por error. Revisando la documentación de Microsoft encontré que esto se hace con la **eliminación temporal (soft delete)** del servicio Blob, que se configura en el recurso `blobServices` con la propiedad `deleteRetentionPolicy`. Lo agregué en un módulo nuevo, `modules/blob-soft-delete.bicep`, que:

- activa el soft delete y recibe los días de retención como parámetro (`retentionDays`),
- crea el contenedor privado `documentos` con `publicAccess: 'None'` (sin acceso anónimo).

No cambié el módulo de la cuenta de almacenamiento, así que se mantiene la configuración de seguridad que ya teníamos: TLS 1.2, solo HTTPS y sin acceso público a los blobs.

```mermaid
flowchart LR
  dev["dev.bicepparam<br/>7 días"] --> main["main.bicep"]
  test["test.bicepparam<br/>14 → 30 días"] --> main
  main --> sa["storage-account.bicep<br/>cuenta de almacenamiento"]
  main --> sd["blob-soft-delete.bicep<br/>soft delete + contenedor privado"]
```

## 2. Estructura del repositorio

```
├── main.bicep                    # plantilla principal (la misma para dev y test)
├── bicepconfig.json              # reglas del linter
├── modules/
│   ├── storage-account.bicep     # cuenta de almacenamiento (de la clase)
│   └── blob-soft-delete.bicep    # nuevo: soft delete y contenedor privado
├── parameters/
│   ├── dev.bicepparam   + dev.snapshot.json
│   └── test.bicepparam  + test.snapshot.json
├── scripts/
│   ├── snapshot.sh               # genera o compara el snapshot (Linux, Mac o Git Bash)
│   └── snapshot.ps1              # lo mismo para PowerShell en Windows
└── evidencias/                   # salida de los comandos de cada paso
```

## 3. Configuración de los entornos

| Entorno | Retención inicial | Retención final |
|---|---|---|
| dev | 7 días | 7 días (sin cambios) |
| test | 14 días | 30 días |

Los dos entornos usan el contenedor `documentos` y la cuenta `Standard_LRS`. En el parámetro `retentionDays` puse `@minValue(1)` y `@maxValue(365)` porque Azure solo permite ese rango.

## 4. Cómo ejecutarlo

Se necesita Bicep CLI 0.41.2 o superior (yo usé la 0.49.2). No hace falta una cuenta de Azure porque todo se valida localmente.

```bash
bicep build main.bicep                     # compilar
bicep lint main.bicep                      # revisar con el linter
./scripts/snapshot.sh dev validate         # comparar dev con su referencia
./scripts/snapshot.sh test validate        # comparar test con su referencia
```

En Windows hice una versión del script para PowerShell, `scripts/snapshot.ps1`, que se usa igual: `.\scripts\snapshot.ps1 test validate`. Si PowerShell no deja ejecutar scripts, antes se ejecuta `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` (solo afecta a esa terminal). También agregué un archivo `.gitattributes` para que `snapshot.sh` mantenga finales de línea LF y funcione en Git Bash si se clona el repositorio en Windows.

El snapshot necesita una suscripción, un grupo de recursos y una región para calcular el nombre de la cuenta (uso `uniqueString(resourceGroup().id)`). Como no se despliega nada, puse datos de prueba en `scripts/snapshot.sh` para no escribirlos cada vez y para que el resultado salga siempre igual.

## 5. Pasos realizados y evidencias

**Paso 1 – Compilación y linter.** `bicep build` y `bicep lint` no dieron errores ni advertencias. También probé poner 400 días para ver si funcionaba la validación del parámetro y Bicep mostró el error `BCP327` (el máximo es 365). → [evidencia 1](evidencias/01-build-y-linter.log)

**Paso 2 – Snapshots iniciales.** Generé `dev.snapshot.json` y `test.snapshot.json` y revisé que dev tenga `"days": 7`, test `"days": 14` y el contenedor `"publicAccess": "None"`. → [evidencia 2](evidencias/02-snapshots-iniciales.log)

**Paso 3 – Commit de la solución inicial** (tag `version-inicial`). Después volví a generar los snapshots y `git status` no mostró cambios, es decir, salen iguales cada vez. → [evidencia 3](evidencias/03-commit-inicial-y-validacion.log)

**Paso 4 – Cambio solicitado: test a 30 días.** Cambié solo `retentionDays` en `test.bicepparam` y comparé los dos entornos **antes** de actualizar las referencias:

```text
$ ./scripts/snapshot.sh test validate
Snapshot validation failed. Expected no changes, but found the following:

Scope: /subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-comandina-test

  ~ Microsoft.Storage/storageAccounts/stcomandinatest5iwewqz4z/blobServices/default
    ~ properties.deleteRetentionPolicy.days: 14 => 30
(código de salida: 1)

$ ./scripts/snapshot.sh dev validate
OK: el snapshot de dev no tiene diferencias con la referencia
(código de salida: 0)
```

Cómo interpreté el resultado:

- El símbolo `~` indica que el recurso se **modifica**; no se crea ni se elimina nada.
- En test solo cambia `deleteRetentionPolicy.days` de 14 a 30 en el servicio Blob. La cuenta y el contenedor no aparecen, por lo que no hay otros cambios.
- dev termina con código 0, o sea que su snapshot sigue igual a la referencia. El cambio no afecta a dev porque el valor solo está en `test.bicepparam`.

→ [evidencia 4](evidencias/04-cambio-test-30-dias-antes-de-actualizar.log)

**Paso 5 – Actualizo solo la referencia de test** y vuelvo a validar los dos entornos: ambos salen OK. El `git diff` del snapshot muestra solo la línea `"days": 14` → `"days": 30`. Después hice el commit final (tag `version-final`). → [evidencia 5](evidencias/05-actualizo-test-y-valido-de-nuevo.log)

## 6. Resultados

- test quedó con 30 días de retención.
- dev mantiene sus 7 días y su snapshot no se modificó.
- No hubo cambios inesperados: el commit final solo cambia `test.bicepparam` y `test.snapshot.json` (se puede ver con `git show --stat version-final`).
- No realicé el despliegue en Azure porque era opcional.

## 7. Historial de cambios

| Commit | Tag |
|---|---|
| Proyecto base de clase: cuenta de almacenamiento con parámetros para dev y test | |
| Agrego soft delete de blobs y contenedor privado (dev 7 días, test 14 días) con sus snapshots | `version-inicial` |
| Cambio la retención de test a 30 días y actualizo solo el snapshot de test | `version-final` |
| Agrego README y evidencias | |
| Agrego .gitattributes para que el script funcione en Windows | |
| Agrego versión del script para PowerShell | |

## 8. Lo que aprendí

- El snapshot permite ver qué va a cambiar sin conectarse a Azure, parecido a what-if pero local.
- Guardar el snapshot en Git sirve como referencia de cómo debe quedar cada entorno; si algo cambia sin querer, la validación falla.
- Al tener una sola plantilla y un archivo de parámetros por entorno, un cambio para test no puede afectar a dev por accidente.

## 9. Referencias

- [Microsoft.Storage storageAccounts/blobServices – Microsoft Learn](https://learn.microsoft.com/es-es/azure/templates/microsoft.storage/storageaccounts/blobservices)
- [Microsoft.Storage storageAccounts/blobServices/containers – Microsoft Learn](https://learn.microsoft.com/es-es/azure/templates/microsoft.storage/storageaccounts/blobservices/containers)
- [Bicep snapshots – Microsoft Learn](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/snapshots)
- [Operación what-if de Bicep – Microsoft Learn](https://learn.microsoft.com/es-es/azure/azure-resource-manager/bicep/deploy-what-if)
