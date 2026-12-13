// Proyecto Bicep de clase - Comercial Andina
// La misma plantilla se usa para dev y test.
// Lo que cambia entre entornos está en los archivos de la carpeta parameters.

@description('Nombre del entorno')
@allowed([
  'dev'
  'test'
])
param environmentName string

@description('Nombre corto del proyecto')
param projectName string

@description('Región donde se crean los recursos')
param location string = resourceGroup().location

@description('Tipo de replicación de la cuenta de almacenamiento')
param storageSkuName string

@description('Etiquetas de los recursos')
param tags object

// El nombre de la cuenta debe ser único en Azure y tener máximo 24 caracteres
var storageAccountName = take('st${projectName}${environmentName}${uniqueString(resourceGroup().id)}', 24)

module storageAccount 'modules/storage-account.bicep' = {
  name: 'storageAccount-${environmentName}'
  params: {
    name: storageAccountName
    location: location
    skuName: storageSkuName
    tags: tags
  }
}

output storageAccountName string = storageAccount.outputs.name
