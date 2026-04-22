// ---------------------------------------------------------------------------
// Network module — VNet, Subnet, and NSG for the web tier
// ---------------------------------------------------------------------------

@description('Azure region for all resources.')
param location string

@description('Base name prefix for resource naming.')
param namePrefix string

@description('Tags to apply to all resources.')
param tags object

// NSG: allow HTTP inbound, deny everything else by default
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: '${namePrefix}-nsg'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Allow-HTTP-Inbound'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: '${namePrefix}-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
  }
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: vnet
  name: 'snet-web'
  properties: {
    addressPrefix: '10.0.1.0/24'
    networkSecurityGroup: {
      id: nsg.id
    }
  }
}

@description('Resource ID of the web subnet.')
output subnetId string = subnet.id

@description('Resource ID of the VNet.')
output vnetId string = vnet.id
