// Parámetros del entorno de pruebas
using '../main.bicep'

param environmentName = 'test'
param projectName = 'comandina'
param storageSkuName = 'Standard_LRS'
param tags = {
  proyecto: 'comercial-andina'
  entorno: 'test'
}

// Tarea S1: recuperación de archivos eliminados
param containerName = 'documentos'
param retentionDays = 30
