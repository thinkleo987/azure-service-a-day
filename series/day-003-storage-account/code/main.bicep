// Day 003 — Azure Storage Account
// Production-hardened storage account with private endpoint, RBAC,
// soft delete, versioning, and lifecycle management policies.

@description('Azure region for deployment')
param location string = resourceGroup().location

@description('Environment identifier')
@allowed(['dev', 'test', 'prod'])
param environment string = 'dev'

@description('Workload name — used in storage account name (lowercase, no hyphens)')
@maxLength(11)
param workloadName string = 'myapp'

@description('Subnet resource ID for private endpoint')
param privateEndpointSubnetId string = ''

param tags object = {
  Environment: environment
  ManagedBy: 'Bicep'
  Series: '1AzureServiceADay'
}

// Storage account name must be globally unique, 3-24 chars, lowercase alphanumeric
var storageAccountName = 'st${workloadName}${environment}${uniqueString(resourceGroup().id)}'

// ZRS for production, LRS for lower environments
var redundancy = environment == 'prod' ? 'Standard_ZRS' : 'Standard_LRS'

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-04-01' = {
  name: take(storageAccountName, 24)
  location: location
  kind: 'StorageV2'
  sku: {
    name: redundancy
  }
  tags: tags
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    allowBlobPublicAccess: false
    allowSharedKeyAccess: environment != 'prod'  // Disable shared key in production
    publicNetworkAccess: empty(privateEndpointSubnetId) ? 'Enabled' : 'Disabled'
    networkAcls: {
      defaultAction: empty(privateEndpointSubnetId) ? 'Allow' : 'Deny'
      bypass: 'AzureServices,Logging,Metrics'
    }
    encryption: {
      services: {
        blob: { enabled: true, keyType: 'Account' }
        file: { enabled: true, keyType: 'Account' }
      }
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: environment == 'prod'
    }
  }
}

// Blob service configuration
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-04-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: environment == 'prod' ? 30 : 7
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: environment == 'prod' ? 30 : 7
    }
    isVersioningEnabled: environment == 'prod'
    changeFeed: {
      enabled: environment == 'prod'
    }
  }
}

// Lifecycle management — auto-tier blobs to reduce cost
resource lifecyclePolicy 'Microsoft.Storage/storageAccounts/managementPolicies@2023-04-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    policy: {
      rules: [
        {
          name: 'TierToCoolAfter30Days'
          enabled: true
          type: 'Lifecycle'
          definition: {
            filters: { blobTypes: ['blockBlob'] }
            actions: {
              baseBlob: {
                tierToCool: { daysAfterModificationGreaterThan: 30 }
                tierToArchive: { daysAfterModificationGreaterThan: 180 }
              }
            }
          }
        }
      ]
    }
  }
}

// Private endpoint (only deployed when subnet ID is provided)
resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-09-01' = if (!empty(privateEndpointSubnetId)) {
  name: 'pe-${storageAccount.name}-blob'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'blob'
        properties: {
          privateLinkServiceId: storageAccount.id
          groupIds: ['blob']
        }
      }
    ]
  }
}

output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
output primaryBlobEndpoint string = storageAccount.properties.primaryEndpoints.blob
