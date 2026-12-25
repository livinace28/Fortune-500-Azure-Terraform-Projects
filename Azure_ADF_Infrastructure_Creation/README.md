# Azure Data Factory and ADLS Gen2 – Modular Terraform

## Overview

This project provisions Azure Data Factory and Azure Data Lake Storage Gen2 (ADLS Gen2) infrastructure using a modular Terraform architecture and Azure DevOps CI/CD pipelines.

The solution demonstrates how to organize Azure infrastructure into reusable Terraform modules, provision a secure data lake foundation, and configure Azure Data Factory with a system-assigned managed identity for accessing Azure Storage.

Infrastructure is managed using Infrastructure as Code (IaC), with remote Terraform state stored in Azure Storage and authentication handled through OpenID Connect (OIDC).

The modular architecture separates infrastructure components into independent modules, improving maintainability, reusability, and scalability.

The project focuses on provisioning the foundational infrastructure required by a data engineering team. Data Factory pipelines, datasets, linked services, and data movement activities are outside the scope of this implementation.

## Architecture

The solution provisions the following Azure resources:

- Azure Resource Group
- Azure Data Lake Storage Gen2 Storage Account
- Private Storage Containers
- Azure Data Factory
- System-Assigned Managed Identity
- Storage Blob Data Contributor role assignment

### Data Factory and identity flow

1. The Resource Group module creates the common resource deployment scope.
2. The Storage Account module provisions the ADLS Gen2 Storage Account.
3. The Storage Container module creates the required private data lake containers.
4. The Data Factory module provisions Azure Data Factory with a system-assigned managed identity.
5. The Role Assignment module grants the Data Factory managed identity the **Storage Blob Data Contributor** role at the Storage Account scope.
6. The Data Factory managed identity can use its assigned Azure RBAC permissions to access the Storage Account without requiring storage account keys.

### Storage container organization

The Storage Account contains three private containers:

| Container | Intended purpose |
|---|---|
| `raw` | Stores incoming source data |
| `processed` | Stores transformed or intermediate data |
| `curated` | Stores refined data prepared for consumption |

These containers provide a foundational data lake structure. Actual data ingestion, transformation, and consumption workflows are managed separately.

## Technology Stack

- Microsoft Azure
- Terraform
- Terraform Modules
- Azure Data Factory
- Azure Data Lake Storage Gen2
- Azure Storage Accounts and Blob Containers
- Azure Managed Identities
- Azure Role-Based Access Control (RBAC)
- Azure DevOps Pipelines
- AzureRM Terraform Provider
- OpenID Connect (OIDC) Authentication
- Azure Storage Remote Backend

## Repository Structure

```text
Azure_ADF_Infrastructure_Creation/
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       └── .terraform.lock.hcl
│
├── modules/
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── storage-account/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── storage-container/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── data-factory/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── role-assignment/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── pipelines/
│   ├── terraform-pr-validation.yml
│   ├── terraform-smoke-test.yml
│   ├── terraform-deployment.yml
│   └── terraform-cleanup.yml
│
├── .gitignore
└── README.md
```

## Modular Terraform Design

The infrastructure is divided into five reusable modules.

| Module | Responsibility |
|---|---|
| resource-group | Creates the Azure Resource Group |
| storage-account | Provisions the ADLS Gen2 Storage Account |
| storage-container | Creates private data lake containers |
| data-factory | Provisions Azure Data Factory with a system-assigned managed identity |
| role-assignment | Configures Azure RBAC permissions for the Data Factory identity |

### Module design principles

- Each module has its own `main.tf`, `variables.tf`, and `outputs.tf`.
- Input variables allow modules to receive configuration from the root environment.
- Outputs expose resource attributes required by other modules.
- Resource dependencies are established through module output references.
- The root environment configuration orchestrates the modules and their dependencies.
- Environment-specific configuration is maintained separately from reusable module definitions.

## Terraform Environment Configuration

The development environment is maintained under:

`environments/dev`

| File | Responsibility |
|---|---|
| `main.tf` | Calls and connects the reusable Terraform modules |
| `variables.tf` | Declares environment-level input variables |
| `outputs.tf` | Exposes infrastructure outputs |
| `providers.tf` | Configures the AzureRM provider |
| `backend.tf` | Configures the Azure Storage remote backend |
| `terraform.tfvars` | Supplies environment-specific variable values |
| `.terraform.lock.hcl` | Locks provider versions and checksums |

The project currently contains the development environment configuration. Additional environments can be introduced separately when required.

## Remote State Management

Terraform state is maintained remotely in Azure Blob Storage.

The project uses a dedicated state key to maintain independent state management for this modular implementation.

| Setting | Value |
|---|---|
| Resource Group | `rg-terraform-state-dev` |
| Storage Account | `yjbstorageaccount` |
| Container | `tfstate` |
| State Key | `azure-adf-infrastructure-dev.tfstate` |
| Authentication | OIDC / Azure AD |

The Azure Storage backend provides centralized state management and state locking for Terraform operations.

The Terraform state Storage Account is separate from the ADLS Gen2 Storage Account provisioned by this project.

## Security Considerations

- Azure DevOps authenticates to Azure using workload identity federation and OIDC.
- No client secrets are stored in Terraform configuration.
- The Data Factory uses a system-assigned managed identity.
- The managed identity receives the **Storage Blob Data Contributor** role at the Storage Account scope.
- ADLS Gen2 hierarchical namespace is enabled.
- Storage Account shared key access is disabled.
- OAuth is configured as the default authentication method.
- Public access to nested Storage Account items is disabled.
- Local users are disabled on the Storage Account.
- Storage containers are private.
- HTTPS-only traffic is enforced.
- Minimum TLS version is configured as TLS 1.2.
- Terraform state is maintained separately from application data storage.
- Sensitive variable files and Terraform state files must not be committed to source control.
- Deployment and cleanup operations are designed to use protected Azure DevOps environments.

## Azure DevOps CI/CD Pipelines

Four Azure DevOps pipelines support Terraform validation, initialization, deployment, and cleanup.

### 1. Terraform PR Validation

**File:** `terraform-pr-validation.yml`

Validates Terraform configuration and proposed infrastructure changes.

Activities include:

- Azure service connection authentication.
- OIDC authentication configuration.
- Terraform formatting validation across the repository.
- Remote backend initialization.
- Terraform configuration validation.
- Terraform plan generation.

For Azure Repos Git, pull request validation is configured through the target branch's build validation policy.

### 2. Terraform Smoke Test

**File:** `terraform-smoke-test.yml`

Performs a non-deployment verification of the Terraform environment.

Activities include:

- Azure service connection authentication.
- OIDC authentication configuration.
- Remote backend initialization.
- Terraform configuration validation.

This pipeline verifies the Terraform configuration and backend initialization without provisioning or modifying infrastructure.

### 3. Terraform Deployment

**File:** `terraform-deployment.yml`

Defines the deployment workflow for the modular infrastructure from the `main` branch.

The pipeline separates Terraform planning and application into different stages.

Activities include:

- Azure subscription verification.
- OIDC authentication.
- Terraform initialization and validation.
- Terraform plan generation.
- Detection of destructive changes.
- Publishing the Terraform plan as a pipeline artifact.
- Source commit and Terraform version verification.
- Applying the saved Terraform plan after environment approval.

The Apply stage uses the previously generated plan to ensure that the reviewed infrastructure changes are the changes applied.

### 4. Terraform Cleanup

**File:** `terraform-cleanup.yml`

Provides a controlled infrastructure teardown process.

The cleanup process includes:

- Manual pipeline execution.
- Explicit `confirmDestroy` parameter.
- Main branch restriction.
- Terraform destroy plan generation.
- Publishing the destroy plan as a pipeline artifact.
- Source commit and Terraform version verification.
- Protected Azure DevOps environment approval.
- Execution of the approved destroy plan.

The cleanup pipeline targets only this project's modular Terraform state.

## Deployment Workflow

The intended infrastructure delivery workflow is:

1. Develop Terraform changes in a feature branch.
2. Push the feature branch to Azure DevOps.
3. Create a pull request targeting `main`.
4. Execute PR Validation through the configured branch policy.
5. Execute the Terraform Smoke Test when required.
6. Review and merge the pull request.
7. Execute the Deployment pipeline from `main`.
8. Review the generated Terraform plan.
9. Obtain the required Azure DevOps environment approval.
10. Apply the saved Terraform plan.
11. Verify the deployed Azure infrastructure.

Infrastructure cleanup is performed separately through the protected Cleanup pipeline when required.

## Prerequisites

- An active Microsoft Azure subscription.
- Azure DevOps organization and project.
- Azure Resource Manager service connection configured with workload identity federation.
- Required Azure RBAC permissions for resource provisioning, role assignments, and Terraform remote state access.
- Azure DevOps variable group containing the subscription ID.
- Azure DevOps environments configured with appropriate approval checks.
- Terraform CLI.
- Committed Terraform provider lock file with required platform checksums.
- Git repository containing the Terraform modules, environment configuration, and pipeline definitions.

## Important Notes

- This project provisions the foundational Azure Data Factory and ADLS Gen2 infrastructure only.
- Data Factory linked services, datasets, pipelines, triggers, and copy activities are not included.
- The data engineering team is responsible for implementing and managing data integration workflows.
- The `raw`, `processed`, and `curated` containers provide the initial data lake organization.
- The Data Factory managed identity is granted Storage Blob Data Contributor at the Storage Account scope.
- The Terraform state Storage Account and application ADLS Gen2 Storage Account serve different purposes.
- Terraform state files and sensitive variable files must not be committed to source control.
- The Terraform dependency lock file must be committed.
- All infrastructure provisioning and cleanup should be performed through the approved Azure DevOps pipelines.
- The project currently maintains only the development environment configuration.

## Project Objective

The objective is to demonstrate a maintainable and reusable Azure data platform infrastructure deployment architecture using modular Terraform, Azure Data Factory, ADLS Gen2, managed identities, RBAC, remote state management, and approval-controlled Azure DevOps CI/CD pipelines.

The project emphasizes infrastructure modularity, separation of concerns, secure identity-based access, reusable components, and controlled infrastructure lifecycle management.