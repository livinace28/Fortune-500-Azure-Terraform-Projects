Azure Container Apps and Azure Storage – Modular Terraform
Overview

This project provisions Azure Container Apps and Azure Storage infrastructure using a modular Terraform architecture and Azure DevOps CI/CD pipelines.

The solution demonstrates how to organize Azure infrastructure into reusable Terraform modules, deploy a containerized application on Azure Container Apps, and configure secure access to Azure Blob Storage and Azure Container Registry through a user-assigned managed identity.

Infrastructure is managed using Infrastructure as Code (IaC), with remote Terraform state stored in Azure Storage and authentication handled through OpenID Connect (OIDC).

The modular architecture separates infrastructure components into independent modules, improving maintainability, reusability, and scalability.

Architecture

The solution provisions the following Azure resources:

Azure Resource Group
Azure Log Analytics Workspace
Azure Container Registry (ACR)
Azure Storage Account
Private Azure Blob Storage Container
User-Assigned Managed Identity
Storage Blob Data Contributor role assignment
AcrPull role assignment
Azure Container Apps Environment
Azure Container App
Application and Identity Flow
The Resource Group module provides the common resource deployment scope.
The Log Analytics module provisions the workspace used for Container Apps logging.
The Container Registry module provisions an Azure Container Registry.
The Storage Account module provisions the application Storage Account and private Blob container.
The Managed Identity module provisions a user-assigned managed identity and configures the required Azure RBAC assignments.
The managed identity receives the Storage Blob Data Contributor role on the application Storage Account.
The managed identity receives the AcrPull role on the Azure Container Registry.
The Container Apps Environment module provisions the environment and integrates it with Log Analytics.
The Container App module deploys the containerized application using the user-assigned managed identity.

The Container App initially uses a public Microsoft sample container image. The ACR-based application image integration is intended as a subsequent enhancement.

Technology Stack
Microsoft Azure
Terraform
Terraform Modules
Azure Container Apps
Azure Container Registry
Azure Blob Storage
Azure Log Analytics
Azure User-Assigned Managed Identities
Azure Role-Based Access Control (RBAC)
Azure DevOps Pipelines
AzureRM Terraform Provider
OpenID Connect (OIDC) Authentication
Azure Storage Remote Backend
Repository Structure
text
Modular_Azure_ACA_Storage_Creation/
│
├── environments/
│   ├── dev/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   │
│   ├── prod/
│   └── test/
│
├── modules/
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── log-analytics/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── container-registry/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── storage-account/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── managed-identity/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── container-app-environment/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── container-app/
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

Modular Terraform Design

The infrastructure is divided into seven reusable modules.

Module	Responsibility
resource-group	Creates the Azure Resource Group
log-analytics	Creates the Log Analytics Workspace
container-registry	Provisions Azure Container Registry
storage-account	Creates Storage Account and Blob container
managed-identity	Creates managed identity and RBAC assignments
container-app-environment	Creates Container Apps Environment
container-app	Deploys the Azure Container App
Module Design Principles
Each module has its own main.tf, variables.tf, and outputs.tf.
Input variables allow modules to receive configuration from the root environment.
Outputs expose resource attributes required by other modules.
Resource dependencies are established through module output references.
The root environment configuration orchestrates the modules and their dependencies.
Environment-specific configuration is maintained separately from reusable module definitions.
Terraform Environment Configuration

The development environment is maintained under:

environments/dev

File	Responsibility
main.tf	Calls and connects the reusable Terraform modules
variables.tf	Declares environment-level input variables
outputs.tf	Exposes infrastructure outputs
providers.tf	Configures the AzureRM provider
backend.tf	Configures the Azure Storage remote backend
terraform.tfvars	Supplies environment-specific variable values
.terraform.lock.hcl	Locks provider versions and checksums

The prod and test directories provide separate locations for future environment-specific configurations.

Remote State Management

Terraform state is maintained remotely in Azure Blob Storage.

The modular project uses a dedicated state key, separate from the conventional Terraform implementation, to maintain independent state management.

Setting	Value
Resource Group	rg-terraform-state-dev
Storage Account	xxxstorageaccount
Container	tfstate
State Key	aca-storage-modular-dev.tfstate
Authentication	OIDC / Azure AD

The Azure Storage backend provides centralized state management and state locking for Terraform operations.

Security Considerations
Azure DevOps authenticates to Azure using workload identity federation and OIDC.
No client secrets are stored in Terraform configuration.
The Container App uses a user-assigned managed identity.
Blob Storage container access is private.
Public access to nested Storage Account items is disabled.
HTTPS-only traffic and TLS 1.2 are configured for the Storage Account.
ACR administrative access is disabled.
Anonymous image pulls are disabled.
Azure RBAC grants the managed identity the required Storage and ACR permissions.
Terraform state is maintained separately from application Blob Storage.
Deployment and cleanup operations are protected through Azure DevOps environment approvals.
Azure DevOps CI/CD Configuration

The project uses four Azure DevOps pipelines to manage Terraform validation, smoke testing, infrastructure deployment, and cleanup.

In addition to creating the pipeline YAML definitions, the following Azure DevOps configurations are required.

1. Azure Service Connection

An Azure Resource Manager service connection must be configured in the Azure DevOps project.

The service connection uses Workload Identity Federation (OIDC) to authenticate securely with Azure without storing client secrets.

Required configuration:

Create an Azure Resource Manager service connection.
Configure workload identity federation.
Associate the service connection with the required Azure App Registration.
Configure the appropriate Azure subscription and tenant.
Ensure the service connection is available to the four Terraform pipelines.
Grant the required pipeline permissions to use the service connection.
2. Azure App Registration and RBAC Permissions

The Azure App Registration associated with the service connection must have the required Azure RBAC permissions.

The following permissions are required:

Scope	Required Role	Purpose
Azure Subscription	Contributor	Allows Terraform to provision and manage Azure infrastructure resources
Terraform State Storage Account	Storage Blob Data Contributor	Allows access to the Blob Storage container holding the Terraform state file

Important:

The Contributor role must be assigned at the subscription scope.
Storage Blob Data Contributor must be assigned at the scope of the Storage Account containing the Terraform state file.
These permissions must be assigned to the service connection's associated application/service principal.
The required RBAC assignments must be completed before executing the Terraform pipelines.

The subscription-level Contributor permission also provides the resource management permissions required for the infrastructure deployment. Additional permissions may be necessary if the Terraform configuration performs operations outside the scope of this role.

3. Azure DevOps Variable Group

An Azure DevOps variable group has been created to centralize the configuration values required by the Terraform pipelines.

The variable group contains the common pipeline configuration, including the Azure subscription-related variables required for authentication and Terraform execution.

Required configuration:

Create and maintain the variable group in Azure DevOps Library.
Add the required variables used by the pipeline YAML definitions.
Reference the variable group from the relevant pipeline definitions.
Ensure that all four pipelines have permission to access the variable group.
Enable the required pipeline authorization so that the pipelines can consume its variables.
4. Pipeline Permissions

All four Azure DevOps pipelines must have the required permissions to access both the Azure service connection and the variable group.

The following authorization must be configured:

Resource	Required Configuration
Azure Service Connection	Grant access to all four Terraform pipelines
Azure DevOps Variable Group	Grant access to all four Terraform pipelines
Pipeline Authorization	Ensure each pipeline is explicitly authorized where required

The four pipelines must be able to retrieve the required variables and authenticate with Azure through the configured service connection.

Without these permissions, pipeline execution may fail during variable group access or Azure authentication.

5. Branch Validation

Branch validation is configured to enforce Terraform validation before changes are merged into the main branch.

The pull request validation pipeline is integrated with the repository's branch policies.

Branch validation includes:

Pull request validation before merging changes.
Execution of the Terraform PR Validation pipeline.
Terraform formatting checks.
Terraform initialization and validation.
Terraform plan generation.
Validation of proposed infrastructure changes.

The branch policy helps prevent invalid Terraform configurations from being merged into the protected branch.

Azure DevOps CI/CD Pipelines

Four Azure DevOps pipelines support Terraform validation, initialization, deployment, and cleanup.

1. Terraform PR Validation

File: terraform-pr-validation.yml

Validates Terraform configuration and changes.

Activities include:

Azure authentication verification.
Terraform formatting validation across the repository.
Remote backend initialization.
Terraform configuration validation.
Terraform plan generation.

This pipeline is used as part of pull request branch validation to ensure that Terraform changes meet the required validation checks before merging.

2. Terraform Smoke Test

File: terraform-smoke-test.yml

Performs a non-deployment verification of the Terraform environment.

Activities include:

Azure service connection authentication.
Azure subscription verification.
OIDC authentication configuration.
Remote backend initialization.
Terraform configuration validation.

This pipeline verifies the authentication and Terraform execution prerequisites without deploying infrastructure.

3. Terraform Deployment

File: terraform-deployment.yml

Deploys the modular infrastructure from the main branch.

The pipeline separates Terraform planning and application into different stages.

Activities include:

Azure subscription verification.
OIDC authentication.
Terraform initialization and validation.
Terraform plan generation.
Detection of destructive changes.
Publishing the Terraform plan as a pipeline artifact.
Source commit and Terraform version verification.
Applying the saved Terraform plan after environment approval.

The Apply stage uses the previously generated plan to ensure that the reviewed infrastructure changes are the changes applied.

4. Terraform Cleanup

File: terraform-cleanup.yml

Provides a controlled infrastructure teardown process.

The cleanup process includes:

Manual pipeline execution.
Explicit confirmDestroy parameter.
Main branch restriction.
Terraform destroy plan generation.
Publishing the destroy plan as a pipeline artifact.
Source commit and Terraform version verification.
Protected Azure DevOps environment approval.
Execution of the approved destroy plan.

The cleanup pipeline targets only the modular project's Terraform state.

Deployment Workflow

The intended infrastructure delivery workflow is:

Develop Terraform changes in a feature branch.
Create a pull request targeting main.
Execute PR Validation through the configured branch validation policy.
Execute the Terraform Smoke Test when required.
Review and merge the pull request.
Execute the Deployment pipeline from main.
Review the generated Terraform plan.
Obtain the required Azure DevOps environment approval.
Apply the saved Terraform plan.
Verify the deployed Azure infrastructure.

Infrastructure cleanup is performed separately through the protected Cleanup pipeline when required.

Prerequisites
An active Microsoft Azure subscription.
Azure DevOps organization and project.
Azure Resource Manager service connection configured with workload identity federation.
Azure App Registration associated with the service connection.
Contributor role assigned to the App Registration at the Azure subscription level.
Storage Blob Data Contributor role assigned to the App Registration on the Terraform state Storage Account.
Azure DevOps variable group created with the required pipeline variables.
All four pipelines authorized to access the variable group.
All four pipelines authorized to use the Azure service connection.
Azure DevOps branch validation configured for pull requests targeting the main branch.
Azure DevOps environments configured with appropriate approval checks.
Terraform CLI.
Committed Terraform provider lock file with required platform checksums.
Git repository containing the Terraform modules, environment configuration, and pipeline definitions.
Important Notes
The application Storage Account and Terraform state Storage Account serve different purposes.
The conventional and modular Terraform implementations use separate state keys.
Terraform state files must not be committed to source control.
Sensitive variable files must not be committed.
The Terraform dependency lock file must be committed.
The initial Container App uses a public Microsoft sample image.
ACR image integration and custom application deployment are intended as subsequent enhancements.
Actual Blob upload and download application testing is a subsequent enhancement.
All four pipelines must have the appropriate service connection and variable group permissions.
The Azure App Registration must have the required subscription-level and Terraform state Storage Account-level RBAC assignments.
Branch validation must remain configured to enforce pull request checks.
All infrastructure provisioning and cleanup must be performed through the approved Azure DevOps pipelines.
Project Objective

The objective is to demonstrate a maintainable and reusable Azure infrastructure deployment architecture using modular Terraform, Azure managed identities, RBAC, remote state management, and approval-controlled Azure DevOps CI/CD pipelines.

The project emphasizes infrastructure modularity, separation of concerns, secure authentication, reusable components, and controlled infrastructure lifecycle management.

It also demonstrates the integration of Azure DevOps service connections, workload identity federation, variable groups, pipeline authorization, branch validation, and Azure RBAC permissions to establish a secure and controlled infrastructure deployment process.