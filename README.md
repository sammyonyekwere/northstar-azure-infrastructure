# Northstar Azure Infrastructure

This project uses Terraform to build a small, secure Azure environment for Northstar.

It creates:

- One virtual network with separate server and Azure Bastion subnets
- A Windows Server virtual machine
- IIS and basic Windows management tools
- Azure Bastion for remote access
- Azure Monitor logs and two metric alerts
- A Recovery Services vault with a daily VM backup policy
- Microsoft Entra ID security groups and Azure role assignments

Terraform does **not** create the Azure resource group. The resource group must already exist.

## Architecture

```mermaid
flowchart LR
    User["Operator"]

    subgraph Management["Management plane"]
        HCP["HCP Terraform<br/>northstar-infra"]
        Entra["Microsoft Entra ID<br/>sg-northstar-readers<br/>sg-northstar-operators"]
    end

    subgraph Azure["Azure subscription"]
        subgraph RG["Existing resource group"]
            subgraph Network["Virtual network: 10.0.0.0/16"]
                BastionSubnet["AzureBastionSubnet<br/>10.0.3.0/26"]
                ServerSubnet["Server subnet<br/>10.0.2.0/24"]
                Bastion["Azure Bastion"]
                NSG["Network security group<br/>RDP allowed from Bastion"]
                VM["Windows Server 2016<br/>Standard_B4ms<br/>IIS + Azure Monitor Agent"]

                BastionSubnet --- Bastion
                Bastion -->|"Private RDP: TCP 3389"| NSG
                NSG --> ServerSubnet
                ServerSubnet --> VM
            end

            DCR["Data collection rule<br/>Events + performance counters"]
            LAW["Log Analytics workspace<br/>PerGB2018 / 30 days"]
            Alerts["Metric alerts<br/>Network in + availability"]
            Email["Email action group"]
            Vault["Recovery Services vault<br/>Daily 23:00 UTC / 30 points"]
            RBAC["Reader + VM Contributor<br/>RBAC assignments"]
        end
    end

    User -->|"Secure HTTPS and RDP"| Bastion
    HCP -->|"Terraform provider operations"| Azure
    Entra -->|"Group membership and RBAC"| RBAC
    VM -->|"Windows events and counters"| DCR
    DCR --> LAW
    VM -->|"Azure platform metrics"| Alerts
    Alerts -->|"Notification"| Email
    VM -->|"Protected VM backup"| Vault
```

For the detailed architecture view, see [docs/architecture.md](docs/architecture.md).

## What is deployed

| Area | Resources |
|---|---|
| Networking | VNet, server subnet, AzureBastionSubnet, public IP, Bastion host, NSG |
| Compute | Windows Server VM, private network interface, IIS, Azure Monitor Windows Agent |
| Security | Entra reader and operator groups, Reader and Virtual Machine Contributor role assignments |
| Monitoring | Log Analytics workspace, data collection rule, network and availability metric alerts |
| Backup | Recovery Services vault, daily backup policy, 30-day daily retention |

The VM has no public IP. RDP access is expected through Azure Bastion.

## What you need

- An Azure subscription
- Permission to create resources in an existing resource group
- Permission to create Entra ID groups and Azure role assignments
- [Terraform](https://developer.hashicorp.com/terraform/downloads)
- An [HCP Terraform](https://app.terraform.io/) account
- Azure CLI, or Azure credentials configured for HCP Terraform

## 1. Create or choose an Azure resource group

Create a resource group once. Terraform expects it to already exist.

In Azure CLI:

```bash
az login
az group create --name northstar-rg --location eastus
```

You can use a different name or region. Remember the resource group name for the Terraform variables.

## 2. Configure HCP Terraform

The backend in `backend.tf` uses:

- Organization: `EcoSynd`
- Workspace: `northstar-infra`

Before using this project, either:

- Create those exact organization/workspace names, or
- Change `backend.tf` to use your own organization and workspace.

Log in and initialize Terraform:

```bash
terraform login
terraform init
```

## 3. Add Terraform variables

In HCP Terraform, open the workspace and add these variables:

| Variable | Example | Required | Purpose |
|---|---|---:|---|
| `resource_group_name` | `northstar-rg` | Yes | Existing Azure resource group |
| `vm_username` | `northstaradmin` | Yes | VM administrator user |
| `vm_password` | A strong password | Yes | VM administrator password; mark as sensitive |
| `client` | `Northstar` | Yes | Client tag value |
| `project` | `Azure Infrastructure` | Yes | Project tag value |
| `environment` | `Development` | No | Environment tag; defaults to `Development` |

Do not commit passwords or `terraform.tfvars` files. The repository ignores `*.tfvars`.

HCP Terraform also needs Azure access. Add Azure credentials as environment variables in the workspace, such as `ARM_SUBSCRIPTION_ID`, `ARM_TENANT_ID`, `ARM_CLIENT_ID`, and `ARM_CLIENT_SECRET`, or configure an approved OIDC setup.

The Azure CLI can be used for local authentication, but the AzureAD provider and Azure resource provider must receive valid Azure credentials.

## 4. Deploy

Run these commands from the repository root:

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Approve the plan when Terraform asks.

The remote HCP Terraform workspace will save the Terraform state and perform the deployment.

## 5. Verify in Azure

After the apply finishes, check:

1. The Windows VM is running.
2. Azure Bastion is available.
3. IIS is installed on the VM.
4. The Log Analytics workspace and data collection rule exist.
5. The recovery vault contains the VM backup registration.
6. The Entra groups and role assignments exist.

To connect:

1. Open the VM in the Azure portal.
2. Select **Connect**.
3. Choose **Bastion**.
4. Enter the VM username and password used in Terraform.

Do not open RDP publicly. The NSG allows RDP only from the Azure Bastion subnet.

## Monitoring

The Log Analytics workspace keeps collected data for 30 days.

The VM collection rule gathers:

- Windows Application and System events
- Processor usage
- Available memory
- Free disk space

The project creates email, network, and availability metric alerts:

- An availability alert triggers when `VmAvailabilityMetric` is below `1`.
- A network alert triggers when `Network In Total` is greater than `1,000,000` bytes over a 15-minute average window.

The action group sends notifications to the configured email address.

Update the email address in `modules/monitoring/main.tf` before deployment if the alert email should be different.

## Backup

The Recovery Services vault contains a daily VM backup policy:

- Runs at 23:00 UTC
- Keeps 30 daily recovery points

## Security groups

The security module creates:

- `sg-northstar-readers` with the **Reader** role
- `sg-northstar-operators` with the **Virtual Machine Contributor** role

The groups are created without listed members. Add approved users or service principals to them in Microsoft Entra ID or update `modules/security/main.tf`.

## Remove everything

Terraform can remove the resources it created, but it will keep the existing resource group.

```bash
terraform destroy
```

Review and approve the destroy plan before it runs.