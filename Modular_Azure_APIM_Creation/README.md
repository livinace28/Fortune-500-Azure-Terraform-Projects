# Modular Azure API Management Platform with Terraform and Azure DevOps

## 1. Project Overview

This project demonstrates the design, provisioning, deployment, and verification of a modular Azure API Management (APIM) platform using **Terraform and Azure DevOps**.

The solution uses Azure API Management as the central API gateway and Azure App Service as its backend. Supporting Azure services provide identity management, secrets management, storage, governance, monitoring, alerting, and backup capabilities.

The infrastructure is provisioned using reusable Terraform modules and deployed through an Azure DevOps pipeline workflow that includes configuration validation, pull request validation, Terraform planning, approval-based deployment, and controlled infrastructure cleanup.

The project also includes a structured post-deployment verification process using the Azure Portal and the APIM Test console.

### 1.1 Project Objectives

- Provision Azure API Management using modular Terraform.
- Configure an API and connect it to an Azure App Service backend.
- Deploy a Linux App Service Plan and Web App.
- Create a User Assigned Managed Identity.
- Configure Azure Key Vault with RBAC authorization.
- Assign Azure Policy to restrict resource deployment locations.
- Provision Azure Storage Account, Blob Storage, and Azure Files.
- Configure Blob Storage versioning, soft deletion, and lifecycle management.
- Configure Azure Files backup using Azure Backup.
- Deploy Log Analytics and Azure Monitor resources.
- Configure diagnostic settings and an HTTP 5xx metric alert.
- Implement Azure DevOps pipelines for Terraform validation and deployment.
- Use OIDC authentication instead of long-lived service principal credentials.
- Store Terraform state remotely in Azure Storage.
- Verify deployed infrastructure and API-to-backend connectivity.

### 1.2 Project Scope

This is an infrastructure provisioning and verification project.

Terraform provisions the Azure infrastructure and configures the API gateway and backend association. The project does not include a separate application build and deployment pipeline.

The App Service is configured with a .NET 10 runtime, but no custom application content is deployed. The default Azure App Service landing page is therefore expected when accessing the Web App directly.

---

## 2. Solution Architecture

Azure API Management acts as the API gateway between API consumers and the backend application hosted on Azure App Service.

Supporting Azure services provide identity, secrets management, storage, governance, monitoring, and backup functionality.

### 2.1 Architecture Diagram

```mermaid
flowchart TB
    Client["API Consumer"]
    APIM["Azure API Management<br/>Consumption Tier"]
    API["Web App Backend API<br/>GET /"]
    App["Azure App Service<br/>Linux / .NET 10"]

    Client -->|"HTTPS + Subscription Key"| APIM
    APIM --> API
    API -->|"Backend request"| App

    subgraph Azure["Microsoft Azure"]
        subgraph Application["Application and API Layer"]
            APIM
            API
            App
            AppPlan["Linux App Service Plan<br/>B1"]
        end

        subgraph Identity["Identity and Secrets"]
            UAMI["User Assigned Managed Identity"]
            KV["Azure Key Vault<br/>RBAC"]
            UAMI --> KV
        end

        subgraph Storage["Storage Services"]
            SA["Storage Account<br/>StorageV2 / LRS"]
            Blob["Blob Container<br/>products"]
            Files["Azure File Share<br/>apimfiles"]
            SA --> Blob
            SA --> Files
        end

        subgraph Governance["Governance"]
            Policy["Azure Policy<br/>Allowed Locations"]
        end

        subgraph Observability["Monitoring and Alerting"]
            LAW["Log Analytics Workspace"]
            Diagnostics["Diagnostic Settings"]
            Alert["HTTP 5xx Metric Alert"]
            AG["Action Group<br/>Email"]
            Diagnostics --> LAW
            Alert --> AG
        end

        subgraph Recovery["Backup and Recovery"]
            RSV["Recovery Services Vault"]
            BackupPolicy["Daily Azure Files Backup Policy"]
            Files --> RSV
            RSV --> BackupPolicy
        end

        APIM --> Diagnostics
        App --> Diagnostics
    end
```

### 2.2 Architecture Components

| Component | Purpose |
|---|---|
| Azure API Management | Provides API gateway capabilities and exposes the backend API. |
| Azure App Service | Hosts the backend application endpoint. |
| App Service Plan | Provides the compute hosting plan for the Web App. |
| User Assigned Managed Identity | Provides an Azure-managed identity for resource access. |
| Azure Key Vault | Provides centralized secrets management with RBAC authorization. |
| Azure Policy | Restricts resource deployment to the approved Azure region. |
| Azure Storage Account | Provides Blob Storage and Azure Files capabilities. |
| Blob Container | Provides private object storage and lifecycle management. |
| Azure File Share | Provides managed SMB file storage. |
| Log Analytics Workspace | Receives supported diagnostic logs and metrics. |
| Azure Monitor Action Group | Provides email notification actions. |
| Azure Monitor Metric Alert | Monitors HTTP 5xx responses from the Web App. |
| Recovery Services Vault | Manages Azure Files backup protection and policies. |

---

## 3. Azure Resource Configuration

All project resources are deployed in the development environment.

### 3.1 Resource Group

| Setting | Value |
|---|---|
| Resource Group | `rg-apim-platform-dev` |
| Location | `centralindia` |
| Environment | `dev` |
| Managed By | Terraform |
| Project Tag | `Modular_Azure_APIM_Creation` |

The Resource Group acts as the logical container for the project infrastructure.

### 3.2 Azure API Management

| Setting | Value |
|---|---|
| Service Name | `apim-platform-unique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| SKU | `Consumption_0` |
| Publisher Name | `APIM Learning Project` |
| API Display Name | `Web App Backend API` |
| API Path | `app` |
| API Revision | `1` |
| Operation | `GET` |
| Operation Display Name | `Get Web App Home` |
| Operation URL Template | `/` |
| Backend | Azure App Service |
| Subscription Required | Enabled |
| User Authorization | None |

The API Management service exposes the backend application through a configured API.

The API uses the following gateway URL:

```text
https://apim-platform-unique.azure-api.net
```

The API-specific base URL is:

```text
https://apim-platform-unique.azure-api.net/app
```

The configured GET operation is:

```text
GET /
```

The resulting API request URL is:

```text
https://apim-platform-unique.azure-api.net/app/
```

The backend application endpoint is:

```text
https://app-apimplatform-unique.azurewebsites.net
```

The API Management service uses the Consumption tier to demonstrate a consumption-based API gateway deployment model.

**Subscription authentication**

The API requires an APIM subscription key.

Requests must include the following HTTP header:

```http
Ocp-Apim-Subscription-Key: <YOUR_APIM_SUBSCRIPTION_KEY>
```

The subscription key must be treated as a secret. It must not be committed to source control or included in public documentation.

### 3.3 Azure App Service

| Setting | Value |
|---|---|
| App Service Plan | `asp-apim-platform-dev` |
| Web App | `app-apimplatform-unique` |
| Operating System | Linux |
| SKU | `B1` |
| Runtime | .NET 10 |
| HTTPS Only | Enabled |
| Minimum TLS Version | 1.2 |
| Managed Identity | User Assigned |

The App Service hosts the backend endpoint consumed through Azure API Management.

The App Service infrastructure is provisioned and running.

**Application deployment status**

No custom .NET application package has been deployed as part of this infrastructure project.

When accessing the App Service directly, Azure displays its default landing page :

```text
Your web app is running and waiting for your content.
We don't have your content yet.
```

This is expected for the current project scope.

The APIM-to-App-Service integration is nevertheless verified through a successful HTTP 200 response.

### 3.4 Managed Identity

| Setting | Value |
|---|---|
| Identity Name | `id-apim-platform-dev` |
| Identity Type | User Assigned Managed Identity |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |

The User Assigned Managed Identity provides an Azure-managed identity that can be assigned permissions to supported Azure resources.

The identity is configured with the Key Vault Secrets User role assignment.

### 3.5 Azure Key Vault

| Setting | Value |
|---|---|
| Key Vault | `kv-apimplatform-unique` |
| Resource Group | `rg-apim-platform-dev` |
| Pricing Tier | Standard |
| Authorization Model | Azure RBAC |
| Identity Role | Key Vault Secrets User |

The Key Vault provides centralized secrets management.

RBAC authorization is enabled, and the User Assigned Managed Identity receives the following role:

```text
Key Vault Secrets User
```

This role allows the identity to read secret contents according to its assigned permissions.

The project establishes the identity and authorization configuration without adding an application-level secret retrieval workflow.

### 3.6 Azure Governance

| Setting | Value |
|---|---|
| Assignment Name | `allowed-locations-dev` |
| Display Name | Restrict APIM project resources to approved region |
| Policy Definition | Allowed locations |
| Scope | `rg-apim-platform-dev` |
| Allowed Location | `centralindia` |
| Effect | `Deny` |
| Enforcement | Default |

Azure Policy restricts resources covered by the assignment to the configured Azure region.

The assignment is scoped to the project Resource Group.

The policy uses the following parameters:

```text
listOfAllowedLocations = ["centralindia"]
effect = "Deny"
```

### 3.7 Azure Storage Account

| Setting | Value |
|---|---|
| Storage Account | `stapimplatformunique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Account Kind | StorageV2 |
| Performance | Standard |
| Replication | LRS |
| Default Access Tier | Hot |
| Minimum TLS Version | TLS 1.2 |
| Secure Transfer Required | Enabled |
| Blob Anonymous Access | Disabled |
| Default Azure Portal Authorization | Microsoft Entra authorization |

The Storage Account provides the underlying storage platform for Blob Storage and Azure Files.

#### Blob Storage configuration

| Setting | Value |
|---|---|
| Container | `products` |
| Access Level | Private |
| Blob Versioning | Enabled |
| Blob Soft Delete | 7 days |
| Container Soft Delete | 7 days |
| Permanent Delete | Disabled |

The Blob Storage lifecycle management policy includes:

| Action | Configuration |
|---|---|
| Move blobs to Cool tier | After 30 days |
| Delete eligible blobs | After 365 days |

The lifecycle management configuration helps manage storage costs and retention of eligible blob data.

### 3.8 Azure Files

| Setting | Value |
|---|---|
| Storage Account | `stapimplatformunique` |
| File Share | `apimfiles` |
| Protocol | SMB |
| Configured Terraform Quota | 5 GiB |
| Redundancy | LRS |
| Access Tier | Transaction optimized |

Azure Files provides managed SMB file storage.

The file share is associated with the Recovery Services Vault for backup configuration.

**Quota verification note:** During post-deployment Portal verification, the File Share Overview displayed a maximum storage value of 102400 GiB, despite the Terraform configuration specifying 5 GiB. An attempt to change the quota through the Portal was not successful, and the value was left unchanged. This discrepancy should be investigated before treating the deployed quota as verified.

The configured Terraform value and the Portal-displayed value should not be assumed to match.

### 3.9 Monitoring and Alerting

| Setting | Value |
|---|---|
| Log Analytics Workspace | `law-apimplatform-dev` |
| Action Group | `ag-apim-platform-dev` |
| Alert Rule | `alert-webapp-http5xx` |
| Alert Severity | 2 – Warning |
| Alert Scope | `app-apimplatform-unique` |
| Metric | HTTP 5xx |
| Threshold | Greater than 5 |
| Action | Email notification |

Diagnostic settings are configured for:

- Azure API Management.
- Azure App Service.

Supported diagnostics are sent to the Log Analytics Workspace.

The HTTP 5xx metric alert monitors the Web App and invokes the Action Group when the configured threshold is met.

The Action Group contains an email notification action.

**Alert verification note:** The alert rule was initially not visible in the general Azure Monitor Alert Rules listing. It was subsequently opened directly from the Resource Group and verified. Its scope, condition, severity, enabled state, and Action Group configuration were inspected.

### 3.10 Backup and Recovery

| Setting | Value |
|---|---|
| Recovery Services Vault | `rsv-apimplatform-dev` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Backup Policy | `policy-apim-files-daily` |
| Protected Workload | Azure Files |
| Backup Frequency | Daily |
| Scheduled Time | 23:00 UTC |
| Daily Retention | 1 day |

The Recovery Services Vault manages backup protection for Azure Files.

The backup policy defines a daily schedule with one-day daily retention.

Backup protection and registration should be considered during infrastructure cleanup because they may affect the deletion of the File Share and Storage Account.

---

## 4. Repository Structure

The repository follows an environment-based and modular Terraform layout.

```text
Modular_Azure_APIM_Creation/
│
├── environments/
│   └── dev/
│       │
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       ├── .terraform.lock.hcl
│       │
│       └── modules/
│           │
│           ├── resource-group/
│           ├── identity/
│           ├── key-vault/
│           ├── governance/
│           ├── storage-account/
│           ├── blob-storage/
│           ├── azure-files/
│           ├── app-service/
│           ├── apim/
│           ├── monitoring/
│           └── backup-recovery/
│
├── pipelines/
│   ├── terraform-smoke-test.yml
│   ├── terraform-pr-validation.yml
│   ├── terraform-deployment.yml
│   └── terraform-cleanup.yml
│
├── .gitignore
└── README.md
```

### Repository Organization

| Directory/File | Responsibility |
|---|---|
| `environments/dev` | Development environment Terraform configuration. |
| `backend.tf` | Remote state backend and Terraform requirements. |
| `main.tf` | Root module configuration and module references. |
| `providers.tf` | AzureRM provider configuration. |
| `variables.tf` | Root input variable declarations. |
| `terraform.tfvars` | Environment-specific Terraform values. |
| `outputs.tf` | Infrastructure outputs. |
| `.terraform.lock.hcl` | Locked provider version and dependency checksums. |
| `modules/` | Reusable Terraform modules. |
| `pipelines/` | Azure DevOps pipeline definitions. |
| `.gitignore` | Excludes local Terraform artifacts and sensitive files. |

---

## 5. Terraform Module Design

The project uses 11 reusable Terraform modules.

Each module has a focused responsibility and exposes the required inputs and outputs to the root environment configuration.

| Module | Responsibility |
|---|---|
| `resource-group` | Creates the Azure Resource Group and applies tags. |
| `identity` | Creates the User Assigned Managed Identity. |
| `key-vault` | Creates Azure Key Vault and configures RBAC authorization and role assignment. |
| `governance` | Creates the Allowed locations Azure Policy assignment. |
| `storage-account` | Creates the Storage Account and configures blob properties. |
| `blob-storage` | Creates the private Blob Container and lifecycle management configuration. |
| `azure-files` | Creates the Azure File Share. |
| `app-service` | Creates the Linux App Service Plan and Web App. |
| `apim` | Creates API Management, API configuration, backend, and operation. |
| `monitoring` | Creates Log Analytics, Action Group, diagnostic settings, and metric alert. |
| `backup-recovery` | Creates the Recovery Services Vault and Azure Files backup configuration. |

### 5.1 Module Design Principles

- Each module owns a clearly defined responsibility.
- Inputs are declared through module variables.
- Outputs expose only the attributes required by other modules or the root environment.
- Dependencies are passed through Terraform resource references.
- Environment-specific configuration is maintained outside reusable module definitions.
- Resource names and tags are consistently defined.
- Modules avoid unnecessary duplication of resource configuration.
- The root module coordinates the complete infrastructure deployment.

### 5.2 Dependency Management

Terraform references are used to establish dependencies between resources.

Examples include:

- The Key Vault role assignment references the User Assigned Managed Identity.
- The App Service references the managed identity.
- The APIM backend references the App Service endpoint.
- Blob Storage and Azure Files reference the Storage Account.
- Diagnostic settings reference the Log Analytics Workspace.
- The metric alert references the Web App and Action Group.
- Backup configuration references the Storage Account and File Share.

Terraform determines resource creation order from these references and explicit dependencies where required.

---

## 6. Terraform Configuration and Remote State

### 6.1 Terraform and Provider Versions

| Component | Version |
|---|---|
| Terraform | 1.17.2 |
| AzureRM Provider Constraint | `~> 4.0` |
| Selected AzureRM Provider | 4.81.0 |

The Terraform provider lock file records the selected AzureRM provider version and dependency checksums.

The lock file is committed to source control to provide consistent provider selection across local validation and pipeline execution.

### 6.2 AzureRM Provider

The AzureRM provider uses the subscription ID supplied through Terraform variables.

Azure authentication is handled through the Azure DevOps service connection during pipeline execution.

The provider configuration does not contain a hardcoded client secret.

### 6.3 Remote Backend Configuration

Terraform state is stored in Azure Storage using the AzureRM backend.

| Setting | Value |
|---|---|
| Backend Type | AzureRM |
| State Resource Group | `rg-terraform-state-dev` |
| Storage Account | `xxxstorageaccount` |
| Container | `tfstate` |
| State Key | `modular-azure-apim-creation-dev.tfstate` |
| Authentication | OIDC |
| Azure AD Authentication | Enabled |

The backend uses:

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state-dev"
    storage_account_name = "xxxstorageaccount"
    container_name       = "tfstate"
    key                  = "modular-azure-apim-creation-dev.tfstate"

    use_oidc         = true
    use_azuread_auth = true
  }
}
```

Remote state provides centralized state management and enables multiple Azure DevOps pipeline runs to work with the same Terraform state.

The state storage account is a pre-existing shared infrastructure dependency and is not created by this project.

### 6.4 Terraform Variables

Environment-specific configuration is maintained through Terraform variables.

Important inputs include:

- Azure subscription ID.
- Azure region.
- Resource names.
- Resource tags.
- Storage replication settings.
- App Service SKU and runtime.
- API Management SKU and publisher information.
- Monitoring configuration.
- Backup policy settings.

The Azure subscription ID is supplied through the Azure DevOps variable group.

Sensitive information, subscription credentials, and subscription keys must not be committed to source control.

### 6.5 Terraform Outputs

The root module exposes useful resource information through Terraform outputs.

Depending on the declared outputs, these can include:

- Resource Group information.
- Managed Identity identifiers.
- Key Vault information.
- Storage Account information.
- Blob Container details.
- Azure File Share details.
- App Service URL.
- API Management gateway URL.
- Log Analytics Workspace information.
- Recovery Services Vault information.

---

## 7. Azure DevOps Configuration

The project uses Azure DevOps for source control, validation, Terraform planning, deployment, and cleanup.

### 7.1 Azure DevOps Prerequisites

The following Azure DevOps resources are configured:

| Configuration | Value |
|---|---|
| Azure Repos Repository | `Modular_Azure_APIM_Creation` |
| Development Branch | `feature/azure-apim-creation` |
| Main Branch | `main` |
| Service Connection | `sc-terraform-azure-dev` |
| Authentication | Workload Identity Federation / OIDC |
| Variable Group | `vg-azure-apim-dev` |
| Terraform Version | `1.17.2` |
| Working Directory | `environments/dev` |
| Deployment Environment | `terraform-apim-dev` |
| Cleanup Environment | `terraform-apim-cleanup` |

### 7.2 Service Connection

The Azure Resource Manager service connection uses Workload Identity Federation.

This enables Azure DevOps to authenticate to Azure without maintaining a long-lived client secret in the pipeline.

The service connection is named:

```text
sc-terraform-azure-dev
```

The pipeline exposes the service principal ID, tenant ID, and OIDC ID token to the Terraform execution environment through the supported Azure DevOps authentication mechanism.

### 7.3 Variable Group

The configured variable group is:

```text
vg-azure-apim-dev
```

It contains the following variable:

| Variable | Purpose |
|---|---|
| `subscription_id` | Identifies the Azure subscription used by Terraform. |

The subscription ID is not hardcoded in the Terraform provider configuration.

### 7.4 Azure Permissions

The service principal associated with the service connection requires permissions for the operations performed by Terraform.

The configured permissions include:

| Role | Scope | Purpose |
|---|---|---|
| Contributor | Subscription | Manage Azure resources. |
| Storage Blob Data Contributor | Terraform state Storage Account | Access Terraform state blobs. |
| Role Based Access Control Administrator | Subscription | Create required Azure role assignments. |
| Resource Policy Contributor | Subscription | Create Azure Policy assignments. |

These permissions support the current project configuration.

The configured subscription-level permissions are broad. A production implementation should evaluate narrower resource scopes and custom roles based on organizational security requirements.

The Terraform service principal permissions are separate from the permissions assigned to the interactive Azure user.

### 7.5 Azure DevOps Environments

Two Azure DevOps environments are used:

| Environment | Purpose |
|---|---|
| `terraform-apim-dev` | Controls approval for infrastructure deployment. |
| `terraform-apim-cleanup` | Controls approval for infrastructure cleanup. |

Approval checks can be configured on these environments to prevent unintended infrastructure modifications or deletion.

---

## 8. Azure DevOps Pipelines

The repository contains four Terraform pipelines.

| Pipeline | YAML File | Purpose |
|---|---|---|
| Smoke Test | `terraform-smoke-test.yml` | Performs Terraform initialization and configuration validation. |
| PR Validation | `terraform-pr-validation.yml` | Validates Terraform changes and generates a plan. |
| Deployment | `terraform-deployment.yml` | Generates a plan artifact and applies the approved saved plan. |
| Cleanup | `terraform-cleanup.yml` | Generates and applies a destroy plan following confirmation and approval. |

### 8.1 Terraform Smoke Test

The smoke-test pipeline provides an initial configuration validation workflow.

Main operations:

1. Authenticate with Azure using the configured OIDC service connection.
2. Verify the Azure subscription.
3. Install the configured Terraform version.
4. Initialize Terraform.
5. Validate the Terraform configuration.

This pipeline checks whether the Terraform configuration can initialize and validate successfully.

It does not deploy the project infrastructure.

### 8.2 Terraform PR Validation

The PR validation pipeline checks Terraform changes before they are merged into the main branch.

Main operations:

1. Configure Azure OIDC authentication.
2. Verify the Azure subscription.
3. Install Terraform.
4. Check Terraform formatting.
5. Initialize the remote backend.
6. Validate the Terraform configuration.
7. Generate a Terraform execution plan.

The pipeline is configured as a branch build-validation policy in Azure Repos.

This ensures that pull requests undergo validation before being merged into `main`.

### 8.3 Terraform Deployment

The deployment pipeline provisions infrastructure through separate Plan and Apply stages.

#### Plan Stage

1. Authenticate with Azure using OIDC.
2. Initialize Terraform.
3. Generate the Terraform execution plan.
4. Save the binary plan file.
5. Generate a readable plan output.
6. Publish the plan as a pipeline artifact.
7. Record the Terraform version and source commit.

The pipeline includes configured safety checks for planned deletion and replacement operations.

#### Apply Stage

1. Download the published Terraform plan artifact.
2. Verify the Terraform version.
3. Verify the source commit associated with the plan.
4. Initialize Terraform.
5. Apply the saved Terraform plan.

The Apply stage uses the reviewed plan artifact rather than generating a new plan.

The deployment environment provides an approval checkpoint before infrastructure changes are applied.

### 8.4 Terraform Cleanup

The cleanup pipeline provides a controlled Terraform destroy workflow.

Main operations:

1. Require explicit destroy confirmation using the `confirmDestroy` parameter.
2. Restrict cleanup to the configured main branch.
3. Generate a Terraform destroy plan.
4. Publish the destroy plan as a pipeline artifact.
5. Record the Terraform version and source commit.
6. Require cleanup environment approval.
7. Verify the plan artifact and execution metadata.
8. Apply the saved destroy plan.

The confirmation parameter and approval environment provide safeguards against accidental infrastructure deletion.

**Important:** Azure Backup protection and Recovery Services Vault registration can affect deletion of Azure Files and its underlying Storage Account. Review and handle backup protection before executing cleanup.

---

## 9. Deployment Workflow

The project follows a feature-branch and pull-request-based infrastructure deployment workflow.

### 9.1 End-to-End Workflow

```mermaid
flowchart TD
    A["Create Feature Branch"] --> B["Develop Terraform Modules"]
    B --> C["Run Smoke Test"]
    C --> D["Push Feature Branch"]
    D --> E["Create Pull Request"]
    E --> F["PR Validation Pipeline"]
    F --> G["Review Terraform Plan"]
    G --> H["Approve and Merge PR"]
    H --> I["Main Branch Deployment Trigger"]
    I --> J["Terraform Plan Stage"]
    J --> K["Publish Plan Artifact"]
    K --> L["Review Plan"]
    L --> M["Deployment Approval"]
    M --> N["Apply Saved Plan"]
    N --> O["Azure Portal Verification"]
    O --> P["APIM Functional Testing"]
```

### 9.2 Terraform Commands

Run local Terraform commands from the development environment directory.

```bash
cd environments/dev
```

Format Terraform files:

```bash
terraform fmt --recursive
```

Initialize Terraform:

```bash
terraform init
```

Validate Terraform configuration:

```bash
terraform validate
```

Generate a Terraform plan:

```bash
terraform plan -var="subscription_id=YOUR_SUBSCRIPTION_ID"
```

Local validation and planning can be used during development.

Infrastructure deployment follows the Azure DevOps approval workflow.

Do not perform an unapproved local Terraform apply.

---

## 10. Deployment Execution and Results

This section documents the actual project deployment.

### 10.1 Initial Validation

The following checks were completed successfully:

| Validation | Result |
|---|---|
| Terraform initialization | Successful |
| AzureRM provider installation | Successful |
| Terraform formatting | Successful |
| Terraform validation | Successful |
| Backend initialization | Successful |
| Provider lock file | Generated and committed |

### 10.2 Smoke Test

The Terraform smoke-test pipeline completed successfully.

It verified:

- Azure OIDC authentication.
- Subscription access.
- Terraform initialization.
- Terraform configuration validation.

No infrastructure was created by the smoke-test pipeline.

### 10.3 PR Validation

The PR validation pipeline completed successfully.

The Terraform plan reported:

```text
Plan: 23 to add, 0 to change, 0 to destroy.
```

The pull request was reviewed and merged into the `main` branch.

### 10.4 Deployment Plan

The deployment pipeline generated the Terraform plan artifact.

The Plan stage completed successfully.

The reviewed plan reported:

```text
Plan: 23 to add, 0 to change, 0 to destroy.
```

The plan contained no unexpected resource deletions or replacements.

The plan artifact was published successfully and reviewed before approval.

The reviewed configuration included:

- Azure API Management.
- Azure App Service.
- Managed Identity.
- Key Vault and RBAC.
- Azure Policy assignment.
- Storage Account.
- Blob Container and lifecycle configuration.
- Azure File Share.
- Log Analytics.
- Action Group.
- HTTP 5xx alert.
- Recovery Services Vault.
- Azure Files backup policy.

### 10.5 Deployment Apply

The deployment approval was completed.

The Apply stage successfully provisioned the infrastructure using the saved Terraform plan.

**Deployment result: Successful.**

### 10.6 Post-Deployment Status

The deployed infrastructure was subsequently reviewed through the Azure Portal.

The APIM-to-App-Service API request also returned HTTP 200 OK.

The detailed verification process is documented in the next section.

---

## 11. Azure Portal Post-Deployment Verification

Post-deployment verification confirms that the Terraform-created Azure resources exist and that their important configuration settings match the intended project design.

The following verification steps were performed after deployment.

### 11.1 Resource Group Verification

Portal navigation:

```text
Azure Portal
  → Resource Groups
    → rg-apim-platform-dev
```

Verify:

| Setting | Expected Value |
|---|---|
| Name | `rg-apim-platform-dev` |
| Location | Central India |
| Environment Tag | `dev` |
| Managed By Tag | `terraform` |
| Project Tag | `Modular_Azure_APIM_Creation` |

The Resource Group displayed the expected tags.

The top-level resource list included:

- `ag-apim-platform-dev`
- `alert-webapp-http5xx`
- `apim-platform-unique`
- `app-apimplatform-unique`
- `asp-apim-platform-dev`
- `id-apim-platform-dev`
- `kv-apimplatform-unique`
- `law-apimplatform-dev`
- `rsv-apimplatform-dev`
- `stapimplatformunique`

Some Terraform-managed objects are nested resources or child configurations and are not displayed as separate top-level Resource Group resources.

### 11.2 API Management Verification

Portal navigation:

```text
Azure Portal
  → API Management services
    → apim-platform-unique
```

Verify:

| Setting | Expected Result |
|---|---|
| Name | `apim-platform-unique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Status | Online |
| SKU | Consumption |
| Units | 0 |
| Total APIs | 1 |
| Current APIs | 1 |
| Gateway URL | `https://apim-platform-unique.azure-api.net` |

The APIM service was verified as Online.

The API Management service exposed the configured gateway URL.

### 11.3 API Design Verification

Portal navigation:

```text
API Management
  → APIs
    → Web App Backend API
      → Design
```

Verify:

| Setting | Expected Result |
|---|---|
| API Name | Web App Backend API |
| Revision | 1 |
| Operation | GET |
| Operation Name | Get Web App Home |
| URL Template | `/` |
| Backend URL | `https://app-apimplatform-unique.azurewebsites.net` |

The API operation and backend URL were verified in the APIM Design blade.

### 11.4 API Settings Verification

Portal navigation:

```text
API Management
  → APIs
    → Web App Backend API
      → Settings
```

Verify:

| Setting | Expected Result |
|---|---|
| API URL Suffix | `app` |
| Base URL | `https://apim-platform-unique.azure-api.net/app` |
| Subscription Required | Enabled |
| User Authorization | None |

The API was configured to require a subscription key.

The API was not associated with an APIM product during this project. Product-based API publishing is therefore outside the current project scope.

### 11.5 Managed Identity Verification

Portal navigation:

```text
Azure Portal
  → Managed Identities
    → id-apim-platform-dev
```

Verify:

- Identity exists.
- Resource Group is `rg-apim-platform-dev`.
- Location is Central India.
- Identity properties are populated.
- Client ID and Tenant ID are available.

The User Assigned Managed Identity was verified successfully.

### 11.6 Key Vault Verification

Portal navigation:

```text
Azure Portal
  → Key Vaults
    → kv-apimplatform-unique
```

Verify:

| Setting | Expected Result |
|---|---|
| Name | `kv-apimplatform-unique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Pricing Tier | Standard |
| Permission Model | Azure RBAC |

Then navigate to:

```text
Key Vault
  → Access control (IAM)
    → Role assignments
```

Verify that:

```text
id-apim-platform-dev
    → Key Vault Secrets User
```

The Key Vault and its RBAC role assignment were verified successfully.

### 11.7 Storage Account Verification

Portal navigation:

```text
Azure Portal
  → Storage accounts
    → stapimplatformunique
```

Verify:

| Setting | Expected Result |
|---|---|
| Storage Account | `stapimplatformunique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Performance | Standard |
| Account Kind | StorageV2 |
| Replication | LRS |

Then navigate to:

```text
Storage Account
  → Security + networking
    → Configuration
```

Verify:

| Setting | Expected Result |
|---|---|
| Secure Transfer Required | Enabled |
| Minimum TLS Version | TLS 1.2 |
| Allow Blob Anonymous Access | Disabled |
| Default Microsoft Entra Authorization | Enabled |

The Storage Account configuration was verified successfully.

### 11.8 Blob Container Verification

Portal navigation:

```text
Storage Account
  → Data storage
    → Containers
      → products
```

Verify:

| Setting | Expected Result |
|---|---|
| Container Name | `products` |
| Access Level | Private |

Then navigate to:

```text
Storage Account
  → Data management
    → Lifecycle management
```

Verify:

| Lifecycle Action | Expected Configuration |
|---|---|
| Move blobs to Cool | After 30 days |
| Delete eligible blobs | After 365 days |

The Blob Container and lifecycle configuration were included in the deployment plan and reviewed during post-deployment verification.

**Access permissions:** Listing container data through the Azure Portal requires an appropriate Blob data-plane role. Subscription-level Owner access alone does not automatically provide Blob data access.

The interactive Azure user was assigned Storage Blob Data Contributor at subscription scope to allow Blob data verification.

This data-plane permission is separate from the Terraform service principal's permission to access the remote state container.

### 11.9 Azure Files Verification

Portal navigation:

```text
Storage Account
  → Data storage
    → File shares
      → apimfiles
```

Verify:

| Setting | Expected Configuration |
|---|---|
| File Share | `apimfiles` |
| Protocol | SMB |
| Location | Central India |
| Redundancy | LRS |
| Access Tier | Transaction optimized |
| Terraform Quota | 5 GiB |

The File Share was present.

The Portal displayed:

- Backup: Configured.
- Soft delete: 14 days.
- Redundancy: LRS.
- Access tier: Transaction optimized.

**Quota discrepancy**

The Portal displayed a maximum storage value of 102400 GiB rather than the expected 5 GiB.

The Edit quota option was inspected, but the quota could not be changed successfully. The existing Portal value was retained.

This remains a verification item for a future Terraform configuration/state review.

### 11.10 App Service Verification

Portal navigation:

```text
Azure Portal
  → App Services
    → app-apimplatform-unique
```

Verify:

| Setting | Expected Result |
|---|---|
| Web App | `app-apimplatform-unique` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Status | Running |
| App Service Plan | `asp-apim-platform-dev` |
| Runtime | .NET 10 |
| Operating System | Linux |

The Web App was verified as Running.

The App Service Plan was also checked and verified.

### 11.11 App Service Backend Verification

Open the direct App Service URL:

```text
https://app-apimplatform-unique.azurewebsites.net
```

The application returned the default Azure App Service landing page:

```text
Your web app is running and waiting for your content.
We don't have your content yet.
```

This confirms that the App Service infrastructure is running and publicly accessible.

A custom application package was not deployed as part of this infrastructure project.

### 11.12 Log Analytics Workspace Verification

Portal navigation:

```text
Azure Portal
  → Log Analytics workspaces
    → law-apimplatform-dev
```

Verify:

| Setting | Expected Result |
|---|---|
| Workspace | `law-apimplatform-dev` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Provisioning State | Succeeded |

The Log Analytics Workspace was verified successfully.

### 11.13 Action Group Verification

Portal navigation:

```text
Azure Portal
  → Azure Monitor
    → Alerts
      → Action groups
        → ag-apim-platform-dev
```

Verify:

| Setting | Expected Result |
|---|---|
| Action Group | `ag-apim-platform-dev` |
| Resource Group | `rg-apim-platform-dev` |
| Notification | Email |

The Action Group and email notification configuration were verified.

### 11.14 HTTP 5xx Alert Rule Verification

The alert rule is:

```text
alert-webapp-http5xx
```

The general Alert Rules listing initially did not display the rule.

Instead, the rule was opened directly from the Resource Group:

```text
Resource Groups
  → rg-apim-platform-dev
    → alert-webapp-http5xx
```

Verify:

| Setting | Verified Result |
|---|---|
| Alert Rule | `alert-webapp-http5xx` |
| Location | Global |
| Severity | 2 – Warning |
| Scope | `app-apimplatform-unique` |
| Metric | HTTP 5xx |
| Condition | Greater than 5 |
| Action Group | `ag-apim-platform-dev` |
| Notification | 1 Email |

The alert configuration was verified successfully.

### 11.15 Recovery Services Vault Verification

Portal navigation:

```text
Azure Portal
  → Recovery Services vaults
    → rsv-apimplatform-dev
```

Verify:

| Setting | Expected Result |
|---|---|
| Vault | `rsv-apimplatform-dev` |
| Resource Group | `rg-apim-platform-dev` |
| Location | Central India |
| Provisioning State | Succeeded |

The Recovery Services Vault was verified successfully.

### 11.16 Azure Files Backup Policy Verification

Portal navigation:

```text
Recovery Services Vault
  → Backup policies
    → policy-apim-files-daily
```

Verify:

| Setting | Expected Configuration |
|---|---|
| Policy | `policy-apim-files-daily` |
| Workload | Azure Files |
| Frequency | Daily |
| Scheduled Time | 23:00 UTC |
| Daily Retention | 1 day |

The backup policy configuration was reviewed in the Portal.

Where applicable, check:

```text
Recovery Services Vault
  → Backup items
    → Azure Storage (Azure Files)
```

Confirm the File Share is registered and protected if protection has been configured.

### 11.17 Azure Policy Verification

Portal navigation:

```text
Azure Portal
  → Policy
    → Assignments
      → allowed-locations-dev
```

Verify:

| Setting | Verified Result |
|---|---|
| Assignment Name | `allowed-locations-dev` |
| Display Name | Restrict APIM project resources to approved region |
| Scope | `rg-apim-platform-dev` |
| Policy Definition | Allowed locations |
| Allowed Locations | `centralindia` |
| Effect | `Deny` |
| Enforcement | Default |

The policy assignment was verified successfully.

The assignment ensures that resources covered by the policy are restricted to the configured Azure region.

---

## 12. APIM Functional Testing

Infrastructure verification is followed by a functional API test to confirm that API Management can forward a request to the backend application.

### 12.1 APIM Test Console

Portal navigation:

```text
Azure Portal
  → API Management
    → apim-platform-unique
      → APIs
        → Web App Backend API
          → Test
            → Get Web App Home
```

The configured request URL is:

```text
https://apim-platform-unique.azure-api.net/app/
```

The HTTP method is:

```http
GET
```

### 12.2 Subscription Key

The API requires an APIM subscription key.

In the Test console, add the following request header:

| Header | Value |
|---|---|
| `Ocp-Apim-Subscription-Key` | Primary key of an authorized APIM subscription |

The subscription key should be obtained securely from the APIM subscription configuration.

Never publish the key in source control, documentation, screenshots, or logs.

### 12.3 Test Execution

Send the GET request through the APIM Test console.

Expected request:

```http
GET /app/ HTTP/1.1
Host: apim-platform-unique.azure-api.net
Ocp-Apim-Subscription-Key: <YOUR_APIM_SUBSCRIPTION_KEY>
```

### 12.4 Actual Test Result

The API request returned:

```http
HTTP/1.1 200 OK
```

The response included:

```text
content-type: text/html
cache-control: private
accept-ranges: bytes
```

**Functional test result: Successful.**

This confirms that:

1. The APIM gateway is reachable.
2. The subscription key is accepted.
3. The configured GET operation executes successfully.
4. APIM forwards the request to the App Service backend.
5. The backend returns an HTTP 200 response.

The response body is the default Azure App Service landing page because no custom application content was deployed.

This test validates infrastructure connectivity and API routing, not custom application functionality.

---

## 13. Security and Governance

The project incorporates several Azure security and governance capabilities.

### 13.1 Identity Management

- Uses a User Assigned Managed Identity.
- Avoids embedding application credentials in Terraform configuration.
- Uses Azure RBAC for Key Vault authorization.

### 13.2 Key Vault

- Enables RBAC authorization.
- Assigns Key Vault Secrets User to the managed identity.
- Separates identity configuration from application code.

### 13.3 Storage Security

- Requires secure HTTPS traffic.
- Enforces TLS 1.2.
- Disables anonymous Blob Container access.
- Enables blob versioning.
- Enables blob and container soft-delete retention.
- Uses lifecycle management for storage optimization.

### 13.4 API Management

- Exposes the backend through an API gateway.
- Uses HTTPS gateway access.
- Requires a subscription key for API access.
- Keeps subscription keys outside source control.

### 13.5 Governance

- Assigns the Allowed locations Azure Policy.
- Restricts covered resources to Central India.
- Uses the Deny effect.

### 13.6 Pipeline Security

- Uses OIDC-based authentication.
- Avoids long-lived Azure client secrets in pipeline YAML.
- Uses Azure DevOps variable groups for configuration.
- Uses approval checkpoints for deployment and cleanup.
- Publishes and applies reviewed Terraform plan artifacts.

---

## 14. Monitoring and Backup

### 14.1 Monitoring

Azure Monitor and Log Analytics provide visibility into the deployed services.

The monitoring configuration includes:

- Log Analytics Workspace.
- APIM diagnostic settings.
- App Service diagnostic settings.
- Action Group for email notifications.
- HTTP 5xx metric alert.

The HTTP 5xx alert monitors the Web App and uses the configured Action Group.

This provides a foundation for identifying backend application errors and notifying administrators.

### 14.2 Backup

Azure Backup is configured for the Azure File Share through the Recovery Services Vault.

The backup policy specifies:

- Daily backup frequency.
- Scheduled time of 23:00 UTC.
- One-day daily retention.

Backup protection should be reviewed before deleting the Storage Account or File Share.

---

## 15. Cost Management

The project uses Azure resources that may incur charges.

Important cost considerations include:

| Resource | Cost Consideration |
|---|---|
| API Management | Consumption tier usage and applicable gateway charges. |
| App Service | B1 App Service Plan charges. |
| Storage Account | Capacity, transactions, and data transfer. |
| Azure Files | Storage capacity and transactions. |
| Log Analytics | Data ingestion and retention. |
| Azure Backup | Protected storage and backup usage. |
| Key Vault | Operations and applicable service charges. |
| Recovery Services Vault | Backup-related usage and applicable charges. |

Actual costs depend on usage, region, pricing model, and retention configuration.

Review Azure pricing and resource usage before deployment.

Resources that are no longer required should be cleaned up using the controlled Terraform cleanup workflow.

---

## 16. Infrastructure Cleanup

The project includes a dedicated Terraform cleanup pipeline.

Before executing cleanup:

1. Confirm the intended target environment.
2. Review the Terraform destroy plan.
3. Verify the cleanup confirmation parameter.
4. Check the affected resources and dependencies.
5. Obtain the required cleanup approval.
6. Apply the saved destroy plan.

### 16.1 Backup Considerations

Azure Backup protection and Recovery Services Vault registration can affect deletion of the Azure File Share and Storage Account.

Before cleanup:

- Review the protected Azure Files items.
- Check backup protection status.
- Stop or remove protection using the appropriate Azure Backup workflow where necessary.
- Follow the supported process for unregistering the storage account if required.
- Verify that dependent resources can be deleted safely.

Do not bypass backup protection or delete resources without understanding the dependencies.

### 16.2 Remote Terraform State

The Terraform state backend is hosted in the shared state Storage Account:

```text
Storage Account: yjbstorageaccount
Container: tfstate
State Key: modular-azure-apim-creation-dev.tfstate
```

The project cleanup pipeline should destroy only the infrastructure managed by this project's state.

The shared Terraform state infrastructure must not be deleted as part of this project cleanup.

---

## 17. Technologies Used

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| AzureRM Provider | Azure resource provisioning |
| Azure API Management | API gateway |
| Azure App Service | Backend application hosting |
| Azure Key Vault | Secrets management |
| Azure Managed Identity | Identity-based authentication |
| Azure Storage | Blob Storage and Azure Files |
| Azure Policy | Governance |
| Azure Monitor | Monitoring and alerting |
| Log Analytics | Centralized diagnostics |
| Azure Backup | Backup and recovery |
| Azure DevOps | CI/CD automation |
| Azure Repos | Source control |
| OIDC | Secure pipeline authentication |
| Git | Version control |
| Mermaid | Architecture and workflow diagrams |

---

## 18. Learning Objectives

This project demonstrates practical experience with:

1. Designing reusable Terraform modules for Azure.
2. Provisioning Azure API Management.
3. Configuring APIs and backend operations.
4. Integrating APIM with Azure App Service.
5. Testing API gateway functionality using subscription keys.
6. Provisioning Linux App Service infrastructure.
7. Configuring User Assigned Managed Identity.
8. Configuring Azure Key Vault with RBAC.
9. Implementing Azure Policy assignments.
10. Provisioning Azure Storage services.
11. Configuring Blob Storage versioning and soft deletion.
12. Implementing Blob Storage lifecycle management.
13. Provisioning Azure Files.
14. Configuring Azure Files backup.
15. Configuring Log Analytics and Azure Monitor.
16. Creating metric alerts and Action Groups.
17. Managing Terraform remote state.
18. Implementing OIDC authentication in Azure DevOps.
19. Automating Terraform validation, planning, deployment, and cleanup.
20. Using saved Terraform plan artifacts for controlled deployment.
21. Performing post-deployment verification through Azure Portal.
22. Troubleshooting Azure RBAC and resource verification issues.

---

## 19. Project Completion Summary

### 19.1 Infrastructure Deployment

| Activity | Result |
|---|---|
| Terraform initialization | Successful |
| Terraform formatting | Successful |
| Terraform validation | Successful |
| Smoke-test pipeline | Successful |
| PR validation pipeline | Successful |
| Terraform plan | 23 resources to add |
| Plan artifact publication | Successful |
| Pull request merge | Successful |
| Deployment approval | Completed |
| Terraform Apply | Successful |

### 19.2 Post-Deployment Verification

| Resource / Component | Verification Result |
|---|---|
| Resource Group | Verified |
| API Management | Verified |
| API Configuration | Verified |
| APIM Subscription Requirement | Verified |
| APIM-to-App-Service Connectivity | HTTP 200 OK |
| User Assigned Managed Identity | Verified |
| Key Vault | Verified |
| Key Vault RBAC | Verified |
| Storage Account | Verified |
| Blob Container | Reviewed |
| Blob Lifecycle Configuration | Reviewed |
| Azure File Share | Verified |
| App Service Plan | Verified |
| App Service | Verified |
| Log Analytics Workspace | Verified |
| Action Group | Verified |
| HTTP 5xx Alert Rule | Verified directly |
| Recovery Services Vault | Verified |
| Azure Files Backup Policy | Reviewed |
| Azure Policy Assignment | Verified |

---

## 20. Conclusion

The Modular Azure API Management Platform project demonstrates how Terraform and Azure DevOps can be combined to provision, deploy, and verify a modular Azure infrastructure solution.

Azure API Management acts as the central API gateway and successfully communicates with an Azure App Service backend.

Supporting services provide identity management, secrets management, storage, governance, monitoring, alerting, and backup capabilities.

The project follows an Infrastructure as Code approach using reusable Terraform modules, remote state, OIDC authentication, Azure DevOps validation pipelines, saved plan artifacts, and approval-based deployment.

The completed deployment and post-deployment verification provide practical experience with multiple Azure services and the infrastructure automation practices used in enterprise cloud environments.

**Project status: Infrastructure deployment successful and post-deployment verification completed.**
