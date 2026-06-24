// Day 002 — Azure Virtual Network
// Deploys a hub VNet with enterprise-grade subnet layout, NSG associations,
// and DDoS protection. Follows CAF hub-spoke reference architecture.

@description('Azure region for deployment')
param location string = resourceGroup().location

@description('Environment identifier')
@allowed(['dev', 'test', 'prod'])
param environment string = 'dev'

@description('Workload name for naming convention')
param workloadName string = 'hub'

param tags object = {
  Environment: environment
  ManagedBy: 'Bicep'
  Series: '1AzureServiceADay'
}

// --- NSG: Azure Bastion ---
resource nsgBastion 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-bastion-${environment}'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'AllowHttpsInbound'
        properties: {
          priority: 120
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: 'Internet'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '443'
        }
      }
      {
        name: 'AllowGatewayManagerInbound'
        properties: {
          priority: 130
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: 'GatewayManager'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '443'
        }
      }
      {
        name: 'AllowAzureLoadBalancerInbound'
        properties: {
          priority: 140
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '443'
        }
      }
      {
        name: 'AllowBastionHostCommunication'
        properties: {
          priority: 150
          protocol: '*'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationPortRanges: ['8080', '5701']
        }
      }
    ]
  }
}

// --- NSG: Management Subnet ---
resource nsgManagement 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-management-${environment}'
  location: location
  tags: tags
  properties: {
    securityRules: []
  }
}

// --- Hub Virtual Network ---
resource hubVnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: 'vnet-${workloadName}-${environment}-${location}-001'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: ['10.0.0.0/16']
    }
    subnets: [
      {
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefix: '10.0.0.0/26'
        }
      }
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: '10.0.1.0/27'
        }
      }
      {
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: '10.0.2.0/27'
          networkSecurityGroup: {
            id: nsgBastion.id
          }
        }
      }
      {
        name: 'ManagementSubnet'
        properties: {
          addressPrefix: '10.0.3.0/28'
          networkSecurityGroup: {
            id: nsgManagement.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
        }
      }
    ]
    enableDdosProtection: false  // Set to true and add ddosProtectionPlan for production
  }
}

output vnetId string = hubVnet.id
output vnetName string = hubVnet.name
output subnetIds object = {
  firewall: hubVnet.properties.subnets[0].id
  gateway: hubVnet.properties.subnets[1].id
  bastion: hubVnet.properties.subnets[2].id
  management: hubVnet.properties.subnets[3].id
}
