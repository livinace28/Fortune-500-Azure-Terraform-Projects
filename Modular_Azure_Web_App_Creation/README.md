Modular Azure Linux Web App Creation Using Terraform
Overview

This project demonstrates how to provision and manage an Azure Linux Web App using a modular Terraform architecture, integrated with Azure DevOps CI/CD pipelines.

The infrastructure is organized into reusable Terraform modules, while environment-specific configurations are maintained separately. Azure DevOps pipelines automate Terraform validation, planning, deployment, and infrastructure cleanup.

The project follows Infrastructure as Code (IaC) best practices, including remote Terraform state management, OIDC-based authentication, environment separation, deployment approvals, and controlled infrastructure changes.

Azure Resource Manager authentication is implemented using Workload Identity Federation (OIDC), eliminating the need to store client secrets or service principal credentials in the repository.

The solution includes four dedicated Azure DevOps pipelines to manage the Terraform lifecycle:

Terraform PR Validation
Terraform Smoke Test
Terraform Deployment
Terraform Cleanup
Architecture

The Terraform configuration provisions the following Azure resources:

Azure Resource Group
Azure App Service Plan (Linux)
Azure Linux Web App
Infrastructure Configuration
Component	Configuration
Resource Group	rg-webapp-dev
Azure Region	Central India
App Service Plan	asp-webapp-dev
Operating System	Linux
SKU	B1
Web App	abc-xxxx-webapp-dev
Runtime	Python 3.12
HTTPS Only	Enabled
Always On	Enabled
FTP Basic Authentication	Disabled
WebDeploy Basic Authentication	Disabled
Project Structure
text
Modular_Azure_Web_App_Creation/
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── providers.tf
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars
│
├── modules/
│   └── linux-web-app/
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

Terraform Module

The modules/linux-web-app directory contains the reusable infrastructure module.

It is responsible for creating and managing:

Azure Resource Group
Linux App Service Plan
Azure Linux Web App

The module accepts configuration through input variables and exposes relevant infrastructure information through outputs.

This approach promotes reusability, maintainability, and consistency across environments.

Environment Configuration

The environments/dev directory contains the development environment configuration.

It is responsible for:

Calling the reusable Linux Web App module.
Defining environment-specific input variables and defaults.
Configuring the AzureRM provider.
Configuring the remote Terraform backend.
Exposing module outputs.

This separation allows the same infrastructure module to be reused across additional environments, such as staging and production, without duplicating the underlying resource definitions.

Prerequisites

Before deploying the infrastructure, ensure the following requirements are met.

Azure Requirements
Active Microsoft Azure subscription.
Azure Storage Account for remote Terraform state.
App Registration / Service Principal configured for Workload Identity Federation.
Appropriate Azure RBAC permissions assigned to the App Registration.
Azure DevOps Requirements
Azure DevOps organization and project.
Azure Repos repository containing the Terraform configuration.
Azure Resource Manager service connection configured with Workload Identity Federation (OIDC).
Azure DevOps variable group.
Four Azure Pipelines configured using the YAML files in the pipelines directory.
Pipeline permissions granted to the required variable group and service connection.
Branch policies configured on the main branch.
Terraform Requirements
Component	Version
Terraform	1.17.2
AzureRM Provider	4.81.0

Additional tools:

Git
Azure and Azure DevOps Setup Requirements

This section describes the external Azure and Azure DevOps configuration required before executing the pipelines.

1. App Registration and Azure RBAC Permissions

An App Registration with a corresponding Service Principal must be configured for Workload Identity Federation.

The identity is used by Azure DevOps to authenticate with Azure without storing client secrets.

The following Azure RBAC permissions must be assigned.

Role	Scope	Purpose
Contributor	Azure Subscription	Allows Terraform to create, update, and manage Azure infrastructure.
Storage Blob Data Contributor	Terraform State Storage Account	Allows Terraform to access and manage blobs containing remote state and state lock information.

Important:

The Contributor role must be assigned at the subscription scope.
Storage Blob Data Contributor must be assigned at the Storage Account containing the Terraform state.
Ensure the federated identity credentials match the Azure DevOps service connection configuration.
Allow sufficient time for Azure RBAC role assignments to propagate.

The storage permission is required because Terraform uses Azure AD authentication to access the remote state container.

2. Azure Resource Manager Service Connection

Create an Azure Resource Manager service connection in Azure DevOps.

Setting	Value
Service Connection Name	sc-terraform-azure-dev
Authentication	Workload Identity Federation
Identity	App Registration / Service Principal
Scope	Azure Subscription

The service connection is used by all four Terraform pipelines to authenticate with Azure.

Pipeline permissions:

The service connection must be authorized for the pipelines that use it.

Ensure the following:

Grant the required pipelines permission to access the service connection.
Alternatively, enable access for all pipelines if permitted by your organization's security policy.
Verify that the service connection is available to the pipeline execution identity.
3. Azure DevOps Variable Group

Create an Azure DevOps variable group with the following name:

vg-web-app-dev

The variable group contains shared configuration required by the Terraform pipelines.

For example:

Variable	Purpose
web_app_name	Azure Linux Web App name

Additional environment-specific variables can be maintained in this group when required.

Pipeline permissions:

The variable group must be authorized for the pipelines that consume it.

Ensure that:

All applicable pipelines have permission to access the variable group.
The variable group is linked correctly in the pipeline YAML.
Secret variables, if introduced, are maintained as secret variables rather than committed to source control.
4. Azure DevOps Environments

Create the following Azure DevOps environments:

Environment	Purpose
terraform-webapp-dev	Controls approval for infrastructure deployment.
terraform-webapp-cleanup	Controls approval for infrastructure destruction.

Configure the appropriate approval checks on both environments.

The deployment and cleanup stages must receive approval before executing their respective infrastructure operations.

5. Branch Policies and Validation

Branch validation is configured on the main branch to ensure Terraform changes are validated before they are merged.

The Pull Request validation pipeline is integrated with Azure Repos branch policies.

Recommended branch policy configuration:

Require Pull Requests before merging into main.
Enable the Terraform PR Validation pipeline as a required build validation.
Prevent direct changes to the protected branch where appropriate.
Require successful validation before completing a Pull Request.

This ensures that Terraform formatting, initialization, validation, and planning checks are completed before changes reach the main branch.

Terraform Configuration
Terraform Version

The project uses a fixed Terraform version to maintain consistency across local development and Azure DevOps pipelines.

hcl
required_version = "= 1.17.2"

AzureRM Provider

The project uses the AzureRM provider to provision Azure infrastructure.

hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.81.0"
    }
  }
}

provider "azurerm" {
  features {}
}

Remote Backend

Terraform state is stored remotely in Azure Storage using Azure AD authentication and OIDC.

Setting	Value
Resource Group	rg-terraform-state-dev
Storage Account	xxxxstorageaccount
Container	tfstate
State Key	azure-webapp-modular/dev/webapp.tfstate
Azure AD Authentication	Enabled
OIDC Authentication	Enabled

The modular project uses a separate state key from the earlier conventional Terraform implementation.

This ensures that both implementations maintain independent Terraform state files and do not interfere with each other's infrastructure management.

Remote state provides centralized state storage and supports collaboration between pipeline executions.

Azure DevOps CI/CD Pipelines

The project contains four independent Azure DevOps pipelines to manage the Terraform infrastructure lifecycle.

All pipelines use the configured Azure Resource Manager service connection and the shared variable group wherever required.

1. Terraform PR Validation

File: terraform-pr-validation.yml

Purpose: Validate Terraform changes before they are merged into the main branch.

Responsibilities:

Validate Terraform formatting.
Initialize the remote Terraform backend.
Validate Terraform configuration.
Generate a Terraform execution plan.
Execute as part of Pull Request branch validation.

The pipeline operates from the modular development environment directory.

It performs validation and planning only and does not deploy infrastructure.

2. Terraform Smoke Test

File: terraform-smoke-test.yml

Purpose: Verify that the Azure authentication and Terraform initialization process works correctly.

Responsibilities:

Authenticate with Azure through OIDC.
Configure Terraform OIDC authentication.
Initialize the remote Terraform backend.
Validate Terraform configuration.
Verify that the pipeline can successfully authenticate and initialize the Terraform working directory.

This pipeline provides an additional verification step for the Azure DevOps and Terraform integration.

3. Terraform Deployment

File: terraform-deployment.yml

Purpose: Provision and manage Azure infrastructure through a controlled deployment process.

The deployment pipeline contains two stages.

Plan Stage

Authenticate with Azure through OIDC.
Initialize the Terraform backend.
Validate the Terraform configuration.
Generate a Terraform execution plan.
Detect destructive changes and block deployment if deletions or replacements are detected.
Publish the generated Terraform plan as a pipeline artifact.

Apply Stage

Requires approval through the terraform-webapp-dev Azure DevOps environment.
Downloads the previously generated Terraform plan.
Verifies the Terraform version.
Verifies the source commit.
Initializes the remote backend.
Applies the previously reviewed Terraform plan.

Deployment restrictions:

Deployment is restricted to the main branch.
Infrastructure changes require approval before applying.
The Apply stage uses the previously generated plan rather than generating a new plan.

This provides a controlled deployment process and reduces the risk of unreviewed infrastructure changes.

4. Terraform Cleanup

File: terraform-cleanup.yml

Purpose: Safely destroy the infrastructure provisioned through Terraform.

The cleanup pipeline contains two stages.

Destroy Plan Stage

Requires explicit confirmation through the confirmDestroy parameter.
Initializes the Terraform backend.
Generates a Terraform destroy plan.
Publishes the destroy plan as a pipeline artifact.
Records the source commit and Terraform version.

Destroy Stage

Requires approval through the terraform-webapp-cleanup Azure DevOps environment.
Downloads and verifies the destroy plan.
Verifies the source commit and Terraform version.
Initializes the remote backend.
Executes the previously generated destroy plan.

Cleanup restrictions:

The pipeline is restricted to the main branch.
Cleanup does not execute automatically.
Explicit confirmation is required.
Approval is required before infrastructure destruction.

This ensures that infrastructure cleanup is intentional and controlled.

Azure DevOps Configuration Summary

The following Azure DevOps resources must be configured before running the pipelines.

Configuration	Name
Service Connection	sc-terraform-azure-dev
Variable Group	vg-web-app-dev
Deployment Environment	terraform-webapp-dev
Cleanup Environment	terraform-webapp-cleanup
Protected Branch	main
PR Validation	Terraform PR Validation

Important permission requirements:

The pipelines must have permission to access the Azure Resource Manager service connection.
The pipelines must have permission to access the variable group.
Deployment and cleanup environments must have the appropriate approval checks.
The PR validation pipeline must be configured as branch validation for the main branch.
The Azure identity must have the required subscription-level and Storage Account-level RBAC permissions.
Authentication and Security

The project follows a passwordless authentication approach using OpenID Connect (OIDC).

Key security practices include:

No client secrets are stored in the Terraform configuration or repository.
Azure authentication is handled through the Azure DevOps Workload Identity Federation service connection.
Azure RBAC permissions are assigned to the App Registration / Service Principal.
Terraform state is stored remotely in Azure Storage.
Azure AD authentication is used for remote state access.
The Terraform dependency lock file is committed to source control.
Terraform state files and plan files are excluded through .gitignore.
Deployment and cleanup operations are restricted to the main branch.
Deployment requires approval before applying infrastructure changes.
Cleanup requires explicit confirmation and approval.
The deployment pipeline checks for destructive changes before publishing its plan.
The Apply stage uses the previously reviewed Terraform plan.

These controls help maintain infrastructure consistency, secure authentication, and controlled infrastructure changes.

Terraform Outputs

The root environment exposes the following Terraform outputs:

Resource Group Name
App Service Plan ID
Web App Name
Web App Default Hostname
Web App URL

These outputs provide useful infrastructure information after successful deployment.

Deployment Workflow

The intended infrastructure deployment workflow is:

Develop or modify Terraform configuration in a feature branch.
Run Terraform formatting and validation checks.
Push the changes to Azure Repos.
Create a Pull Request targeting main.
Execute the Terraform PR Validation pipeline through branch validation.
Review and resolve any validation failures.
Complete the Pull Request after successful validation and required approvals.
Trigger the Terraform Deployment pipeline from main.
Review the generated Terraform execution plan.
Approve the Apply stage through the configured Azure DevOps environment.
Apply the previously generated Terraform plan.
Verify the deployed Azure resources.

Infrastructure cleanup is handled separately through the dedicated Terraform Cleanup pipeline.

Important Notes
The project follows a modular Terraform architecture.
The Linux Web App module is designed to be reusable across multiple environments.
The development environment maintains its own configuration and remote state.
Azure DevOps manages infrastructure validation, deployment, and cleanup.
Four dedicated pipelines manage the Terraform workflow.
Azure authentication uses Workload Identity Federation (OIDC).
A service connection and variable group must be configured in Azure DevOps.
Pipeline permissions must be granted for the service connection and variable group.
Branch validation is configured to validate Pull Requests targeting main.
The App Registration requires Contributor access at the Azure subscription scope.
The App Registration requires Storage Blob Data Contributor access to the Storage Account containing the Terraform state.
Deployment and cleanup operations are protected through approval and confirmation mechanisms.
Local Terraform operations are intended for formatting, initialization, validation, and planning. Infrastructure deployment and destruction are managed through Azure DevOps pipelines.
Technologies Used
Microsoft Azure
Azure Resource Manager
Azure App Service
Azure Linux Web Apps
Azure App Service Plan
Terraform
Terraform AzureRM Provider
Azure DevOps
Azure Repos
Azure Pipelines
Azure Storage
Azure Role-Based Access Control (RBAC)
OpenID Connect (OIDC)
Workload Identity Federation
Git
Conclusion

This project demonstrates an end-to-end approach to managing Azure infrastructure using modular Terraform and Azure DevOps CI/CD pipelines.

By combining reusable Terraform modules, remote state management, passwordless OIDC authentication, Azure RBAC, branch validation, and approval-based deployment workflows, the solution provides a structured and secure foundation for managing Azure Linux Web Apps through Infrastructure as Code.

The architecture can be extended to support additional environments and Azure resources while maintaining consistent infrastructure management practices.