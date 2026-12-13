// Parámetros del entorno de desarrollo
using '../main.bicep'

param environmentName = 'dev'
param projectName = 'comandina'
param storageSkuName = 'Standard_LRS'
param tags = {
  proyecto: 'comercial-andina'
  entorno: 'dev'
}
