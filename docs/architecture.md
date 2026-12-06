# Northstar Azure Architecture

HCP Terraform deploys this project into an existing Azure resource group.

## Simple architecture

```mermaid
flowchart LR
    Operator["Operator"]
    subgraph ControlPlane["Management plane"]
        HCP["HCP Terraform<br/>Organization: EcoSynd<br/>Workspace: northstar-infra"]
        Entra["Microsoft Entra ID<br/>sg-northstar-readers<br/>sg-northstar-operators"]
    end

    subgraph Azure["Azure subscription"]
        subgraph Connectivity["Network security boundary"]
            Bastion["Azure Bastion"]
            NSG["Network security group"]
        end

        subgraph RG["Existing resource group"]
            subgraph VNet["Virtual network: 10.0.0.0/16"]
                BastionSubnet["AzureBastionSubnet<br/>10.0.3.0/26"]
                ServerSubnet["Server subnet<br/>10.0.2.0/24"]
                VM["Windows Server 2016 VM<br/>Standard_B4ms / IIS<br/>Private IP only"]
            end

            DCR["Data collection rule"]
            LAW["Log Analytics workspace"]
            Alerts["Network and availability alerts"]
            Email["Email action group"]
            Vault["Recovery Services vault"]
            RBAC["Azure RBAC assignments"]
        end
    end

    Operator -->|"Secure portal connection"| Bastion
    BastionSubnet --- Bastion
    Bastion -->|"Private RDP: TCP 3389"| NSG
    NSG --> ServerSubnet
    ServerSubnet --> VM
    HCP -->|"Creates and manages Azure resources"| Azure
    Entra -->|"Assigns group principals"| RBAC
    VM -->|"Windows events and performance counters"| DCR
    DCR -->|"Routes collected data"| LAW
    VM -->|"Platform metrics"| Alerts
    Alerts -->|"Sends notifications"| Email
    VM -->|"Protects VM disks"| Vault
```

## Network flow

- The virtual network uses `10.0.0.0/16`.
- The server subnet uses `10.0.2.0/24`.
- The Azure Bastion subnet uses `10.0.3.0/26`.
- The VM has a private IP and no public IP.
- The NSG allows TCP port `3389` only from the Bastion subnet.
- Users connect to the VM through Azure Bastion.

## Terraform structure

| File or folder | Purpose |
|---|---|
| `main.tf` | Connects the networking, compute, security, monitoring, and backup modules |
| `variables.tf` | Defines the top-level deployment values |
| `backend.tf` | Configures the HCP Terraform organization and workspace |
| `providers.tf` | Configures Azure Resource Manager and Microsoft Entra ID |
| `modules/networking` | Creates the VNet, subnets, Bastion host, NIC, and NSG |
| `modules/compute` | Creates the Windows VM and installs IIS and Azure Monitor Agent |
| `modules/security` | Creates Entra groups and Azure role assignments |
| `modules/monitoring` | Creates Log Analytics, collection rules, and alerts |
| `modules/backup` | Creates the vault, backup policy, and VM backup registration |

## Security and operations

- Remote administration enters through Azure Bastion, not a public VM IP.
- The NSG limits RDP to traffic from the Bastion subnet.
- Windows event and performance data is collected into Log Analytics.
- Alerts send email notifications through an Azure Monitor action group.
- Backups run in the Recovery Services vault.
- Entra groups separate read-only users from VM operators.