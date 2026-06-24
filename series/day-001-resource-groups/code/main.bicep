// Day 001 — Azure Resource Groups
// Subscription-scoped deployment that provisions a standardised set of resource groups
// following enterprise naming conventions and lifecycle-based grouping.

targetScope = 'subscription'

@description('The Azure region for resource group metadata')
param location string = 'australiaeast'

@description('Environment identifier: dev | test | prod')
@allowed(['dev', 'test', 'prod'])
param environment string = 'dev'

@description('Workload or application name (lowercase, no spaces)')
param workloadName string = 'myapp'

@description('Cost centre tag value')
param costCentre string

@description('Owner email or team name')
param owner string

var regionShort = {
  australiaeast: 'aue'
  australiasoutheast: 'ause'
  eastus: 'eus'
  westeurope: 'weu'
}

var shortRegion = regionShort[location]

var commonTags = {
  Environment: environment
  WorkloadName: workloadName
  CostCentre: costCentre
  Owner: owner
  ManagedBy: 'Bicep'
  CreatedDate: utcNow('yyyy-MM-dd')
}

// Application workload resource group
resource rgApp 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-${workloadName}-${environment}-${shortRegion}-001'
  location: location
  tags: union(commonTags, { Purpose: 'Application' })
}

// Networking resource group
resource rgNetworking 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-networking-${workloadName}-${environment}-${shortRegion}-001'
  location: location
  tags: union(commonTags, { Purpose: 'Networking' })
}

// Data / storage resource group
resource rgData 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-data-${workloadName}-${environment}-${shortRegion}-001'
  location: location
  tags: union(commonTags, { Purpose: 'Data' })
}

// Monitoring and observability resource group
resource rgMonitoring 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-monitoring-${workloadName}-${environment}-${shortRegion}-001'
  location: location
  tags: union(commonTags, { Purpose: 'Monitoring' })
}

// Apply CanNotDelete lock on production resource groups
module lockApp 'modules/rg-lock.bicep' = if (environment == 'prod') {
  name: 'lock-rg-app'
  scope: rgApp
  params: {
    resourceGroupName: rgApp.name
  }
}

output resourceGroupNames object = {
  application: rgApp.name
  networking: rgNetworking.name
  data: rgData.name
  monitoring: rgMonitoring.name
}
