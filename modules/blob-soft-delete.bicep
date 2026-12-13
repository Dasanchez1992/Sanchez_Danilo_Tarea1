// Módulo nuevo para la tarea S1:
// - Activa la eliminación temporal (soft delete) de los blobs
// - Crea un contenedor privado para los documentos

param storageAccountName string

@description('Días que se pueden recuperar los archivos eliminados')
@minValue(1)
@maxValue(365)
param retentionDays int

param containerName string

// Uso la cuenta que ya crea el módulo storage-account
resource storageAccount 'Microsoft.Storage/storageAccounts@2025-01-01' existing = {
  name: storageAccountName
}

// Soft delete: un blob eliminado se puede recuperar durante "retentionDays" días
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2025-01-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: retentionDays
    }
  }
}

// Contenedor privado: publicAccess 'None' significa que no hay acceso anónimo
resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2025-01-01' = {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
  }
}
