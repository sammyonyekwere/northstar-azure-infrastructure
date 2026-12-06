# Northstar Azure Architecture

HCP Terraform deploys this project into an existing Azure resource group.

## Simple architecture

```mermaid

flowchart LR
    subgraph Management["Management"]
        HCP["HCP Terraform"]
        Entra["Microsoft Entra ID"]
    end

    subgraph Azure["Azure — Northstar Infrastructure"]
        subgraph VNet["Virtual Network"]
            Bastion["Azure Bastion"]
            NSG["Server NSG"]
            VM["Windows VM · IIS"]
        end

        subgraph Operations["Monitoring & Backup"]
            AMA["Azure Monitor"]
            LAW["Log Analytics"]
            Alerts["Metric Alerts"]
            AG["Action Group"]
            Backup["Recovery Services Vault"]
        end
    end

    HCP -.-> VNet
    Entra -.-> VM
    Bastion -->|RDP| NSG
    NSG --> VM
    VM --> AMA
    AMA --> LAW
    VM --> Alerts
    Alerts --> AG
    VM --> Backup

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