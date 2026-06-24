// Day 005 — Azure Key Vault
// Enterprise Key Vault with RBAC model, purge protection, private endpoint,
// and diagnostic logging to Log Analytics.

@description('Azure region for deployment')
param location string = resourceGroup().location

@description('Environment identifier')
@allowed(['dev', 'test', 'prod'])
param environment string = 'dev'

@description('Workload name')
param workloadName string = 'myapp'

@description('Object IDs of admin users/groups to assign Key Vault Administrator role')
param adminObjectIds array = []

@description('Object IDs of application managed identities to assign Secrets User role')
param appIdentityObjectIds array = []

@description('Log Analytics Workspace resource ID for diagnostics')
param logAnalyticsWorkspaceId string = ''

@description('Subnet resource ID for private endpoint')
param privateEndpointSubnetId string = ''

param tags object = {
  Environment: environment
  WorkloadName: workloadName
  ManagedBy: 'Bicep'
  Series: '1AzureServiceADay'
}

var isProd = environment == 'prod'

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-${workloadName}-${environment}-${uniqueString(resourceGroup().id)}'
  location: location
  tags: tags
  properties: {
    sku: {
      family: 'A'
      name: isProd ? 'premium' : 'standard'
    }
    tenantId: subscription().tenantId
    enableRbacAuthorization: true       // RBAC model — not legacy access policies
    enableSoftDelete: true
    softDeleteRetentionInDays: isProd ? 90 : 7
    enablePurgeProtection: isProd       // Only in prod — prevents purge during retention
    publicNetworkAccess: empty(privateEndpointSubnetId) ? 'Enabled' : 'Disabled'
    networkAcls: {
      defaultAction: empty(privateEndpointSubnetId) ? 'Allow' : 'Deny'
      bypass: 'AzureServices'
    }
  }
}

// Key Vault Administrator role for admin principals
var kvAdminRoleId = '00482a5a-887f-4fb3-b363-3b7fe8e74483'
resource adminRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (objectId, i) in adminObjectIds: {
  name: guid(keyVault.id, objectId, kvAdminRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvAdminRoleId)
    principalId: objectId
    principalType: 'User'
  }
}]

// Key Vault Secrets User role for application identities
var kvSecretsUserRoleId = '4633458b-17de-408a-b874-0445c86b69e6'
resource appRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (objectId, i) in appIdentityObjectIds: {
  name: guid(keyVault.id, objectId, kvSecretsUserRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: objectId
    principalType: 'ServicePrincipal'
  }
}]

// Diagnostic settings — audit all access events
resource diagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = if (!empty(logAnalyticsWorkspaceId)) {
  name: 'diag-${keyVault.name}'
  scope: keyVault
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'AuditEvent'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
      {
        category: 'AzurePolicyEvaluationDetails'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

// Private endpoint
resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-09-01' = if (!empty(privateEndpointSubnetId)) {
  name: 'pe-${keyVault.name}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'vault'
        properties: {
          privateLinkServiceId: keyVault.id
          groupIds: ['vault']
        }
      }
    ]
  }
}

output keyVaultId string = keyVault.id
output keyVaultName string = keyVault.name
output keyVaultUri string = keyVault.properties.vaultUri
