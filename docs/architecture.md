# Northstar Azure Architecture

HCP Terraform deploys the infrastructure into an **existing Azure resource group**.

```mermaid
architecture-beta
    group subscription(cloud)[Azure subscription]
    group rg(cloud)[Existing resource group] in subscription

    service network(azure:networking-61-virtual-networks)[Networking: VNet, Bastion, NSG] in rg
    service vm(azure:compute-21-virtual-machine)[Compute: Windows VM, IIS, Azure Monitor Agent] in rg
    service monitor(azure:manage-317-monitor)[Monitoring: DCR, Log Analytics, metric alerts] in rg
    service action_group(azure:manage-320-alerts)[Action group: email notifications] in rg
    service backup(azure:manage-315-recovery-services-vaults)[Backup: daily, 30-day retention] in rg
    service rbac(server)[RBAC: Reader and VM Contributor] in rg

    group entra(cloud)[Microsoft Entra ID]
    service groups(server)[Reader and operator groups] in entra

    network:R --> L:vm
    vm:R --> L:monitor
    monitor:R --> L:action_group
    vm:B --> T:backup
    groups:R --> L:rbac{group}