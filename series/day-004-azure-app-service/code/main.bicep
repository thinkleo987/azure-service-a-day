// Day 004 — Azure App Service
// Production-grade App Service with Premium v3 plan, VNet integration,
// private endpoint, managed identity, and Key Vault secret references.

@description('Azure region for deployment')
param location string = resourceGroup().location

@description('Environment identifier')
@allowed(['dev', 'test', 'prod'])
param environment string = 'dev'

@description('Application name')
param appName string = 'myapp'

@description('Runtime stack')
@allowed(['DOTNET|8.0', 'NODE|20-lts', 'PYTHON|3.12', 'JAVA|21-java21'])
param runtimeStack string = 'DOTNET|8.0'

@description('Subnet resource ID for VNet Integration')
param vnetIntegrationSubnetId string = ''

@description('Subnet resource ID for Private Endpoint')
param privateEndpointSubnetId string = ''

@description('Key Vault name for secret references')
param keyVaultName string = ''

param tags object = {
  Environment: environment
  Application: appName
  ManagedBy: 'Bicep'
  Series: '1AzureServiceADay'
}

var isProd = environment == 'prod'
var planSku = isProd ? { name: 'P1v3', tier: 'PremiumV3', capacity: 2 } : { name: 'B2', tier: 'Basic', capacity: 1 }

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: 'asp-${appName}-${environment}-${location}-001'
  location: location
  kind: 'linux'
  tags: tags
  sku: planSku
  properties: {
    reserved: true  // Required for Linux
    zoneRedundant: isProd
  }
}

// App Service
resource webApp 'Microsoft.Web/sites@2023-01-01' = {
  name: 'app-${appName}-${environment}-${location}-001'
  location: location
  kind: 'app,linux'
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    publicNetworkAccess: empty(privateEndpointSubnetId) ? 'Enabled' : 'Disabled'
    siteConfig: {
      linuxFxVersion: runtimeStack
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      http20Enabled: true
      alwaysOn: isProd
      healthCheckPath: '/health'
      vnetRouteAllEnabled: !empty(vnetIntegrationSubnetId)
      appSettings: [
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: empty(keyVaultName) ? '' : '@Microsoft.KeyVault(SecretUri=https://${keyVaultName}.vault.azure.net/secrets/appinsights-connection-string/)'
        }
        {
          name: 'WEBSITE_RUN_FROM_PACKAGE'
          value: '1'
        }
      ]
    }
    virtualNetworkSubnetId: empty(vnetIntegrationSubnetId) ? null : vnetIntegrationSubnetId
  }
}

// Staging deployment slot (prod only)
resource stagingSlot 'Microsoft.Web/sites/slots@2023-01-01' = if (isProd) {
  parent: webApp
  name: 'staging'
  location: location
  kind: 'app,linux'
  tags: union(tags, { Slot: 'staging' })
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    publicNetworkAccess: 'Disabled'
    siteConfig: {
      linuxFxVersion: runtimeStack
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      http20Enabled: true
      healthCheckPath: '/health'
    }
  }
}

// Private endpoint for inbound access
resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-09-01' = if (!empty(privateEndpointSubnetId)) {
  name: 'pe-${webApp.name}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'sites'
        properties: {
          privateLinkServiceId: webApp.id
          groupIds: ['sites']
        }
      }
    ]
  }
}

// Key Vault RBAC assignment for managed identity
resource kvRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(keyVaultName)) {
  name: guid(webApp.id, 'KeyVaultSecretsUser', keyVaultName)
  scope: resourceGroup()
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6') // Key Vault Secrets User
    principalId: webApp.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

output appServiceId string = webApp.id
output appServiceName string = webApp.name
output defaultHostname string = webApp.properties.defaultHostName
output managedIdentityPrincipalId string = webApp.identity.principalId
