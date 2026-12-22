Modular Azure Function App Creation Using Terraform
Overview

This project provisions an Azure Function App using a modular Terraform architecture. It uses reusable Terraform modules to manage individual Azure resources and Azure DevOps pipelines to automate infrastructure validation, deployment, smoke testing, and cleanup.

The Function App runs on Azure Functions Flex Consumption (FC1) with a Linux hosting environment and Python runtime.

The project follows Infrastructure as Code (IaC) principles, with a focus on modularity, reusability, automation, security, and controlled infrastructure deployments.

Architecture

The infrastructure consists of the following Azure resources:

Azure Resource Group
Azure Storage Account
Azure Blob Storage Container for Function App deployment
Azure Application Insights
Azure App Service Plan (Linux Flex Consumption)
Azure Function App (Python)

Terraform modules are used to provision and manage these resources independently while maintaining a centralized root configuration.

Repository Structure
text
Modular_Function_App_Creation/
│
├── modules/
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── storage/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── application-insights/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── service-plan/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── function-app/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars
│
├── pipelines/
│   ├── terraform-pr-validation.yml
│   ├── terraform-deployment.yml
│   ├── terraform-smoke-test.yml
│   └── terraform-cleanup.yml
│
├── .gitignore
└── README.md

Terraform Modules
Module	Responsibility
resource-group	Creates the Azure Resource Group
storage	Creates the Storage Account and private deployment container
application-insights	Creates Application Insights for monitoring
service-plan	Creates the Linux Flex Consumption hosting plan
function-app	Creates the Azure Function App and configures its runtime, storage, and monitoring integration

Each module maintains its own main.tf, variables.tf, and outputs.tf files to promote reusability and separation of concerns.

Technology Stack
Microsoft Azure
Terraform
AzureRM Provider
Azure Functions Flex Consumption
Python 3.12
Azure Storage
Azure Application Insights
Azure DevOps Pipelines
Azure Resource Manager Workload Identity Federation (OIDC)
Prerequisites

Before using this project, ensure the following are available:

An active Azure subscription.
Terraform CLI version 1.17.2.
Azure DevOps project and Git repository.
Azure Resource Manager service connection configured with OIDC.
Appropriate Azure RBAC permissions for infrastructure deployment.
A pre-existing Terraform remote state Storage Account and Blob Container.
Azure DevOps variable group named vg-function-app-modular-dev.
An Azure DevOps Environment configured for deployment approvals, where applicable.
Azure DevOps Configuration

The Azure DevOps project requires a service connection, a variable group, and appropriate pipeline permissions before the pipelines can execute successfully.

1. Service Connection

An Azure Resource Manager service connection must be configured in Azure DevOps using Workload Identity Federation (OIDC).

Service connection name:

sc-terraform-azure-dev

The service connection is used by the pipelines to authenticate with Azure without storing client secrets in pipeline YAML files.

Ensure that:

The service connection is configured with the correct Azure subscription.
Workload Identity Federation (OIDC) is configured correctly.
The associated application registration or service principal has the required Azure RBAC permissions.
All four pipelines are granted permission to use the service connection.
2. Variable Group

The following Azure DevOps variable group has been created:

vg-function-app-modular-dev

The variable group contains the configuration values required by the Terraform pipelines.

At a minimum, the following variable must be available:

Variable	Description
subscription_id	Azure subscription ID used for infrastructure deployment

Additional environment-specific configuration variables can be maintained in this group as required.

Pipeline permissions:

All four pipelines must be granted permission to access the variable group.

Navigate to:

Azure DevOps → Pipelines → Library → vg-function-app-modular-dev

Configure the pipeline permissions to authorize the following pipelines:

Terraform PR Validation
Terraform Deployment
Terraform Smoke Test
Terraform Cleanup

Ensure that the variable group is referenced correctly in the respective pipeline YAML files.

3. Pipeline Permissions

The four pipelines require explicit access to the Azure DevOps service connection and variable group.

Pipeline	Service Connection Access	Variable Group Access
Terraform PR Validation	Required	Required
Terraform Deployment	Required	Required
Terraform Smoke Test	Required	Required
Terraform Cleanup	Required	Required

Grant the required permissions through the Azure DevOps service connection security settings and variable group pipeline permissions.

Without these permissions, pipeline execution may fail during Azure authentication or variable group loading.

4. Branch Validation

Branch validation is configured to ensure that changes are validated before they are merged into the main branch.

The Terraform PR Validation pipeline is used to validate Terraform changes during pull request processing.

Branch validation helps enforce:

Terraform formatting checks.
Terraform initialization.
Terraform configuration validation.
Terraform plan generation.
Validation of infrastructure changes before merging.

The branch policy should ensure that the required validation pipeline completes successfully before a pull request can be completed.

Azure RBAC Permissions

The Azure application registration associated with the Azure DevOps service connection must have the appropriate Azure RBAC permissions.

The following permissions are required.

1. Subscription-Level Contributor Access

Assign the Contributor role to the application registration at the Azure subscription scope.

Scope:

Subscription

Role:

Contributor

This permission allows Terraform to create, update, and manage the Azure resources required by the Function App infrastructure.

The role should be assigned to the application registration or associated service principal used by the OIDC service connection.

2. Storage Account-Level Storage Contributor Access

The application registration must also have the Storage Blob Data Contributor role on the Storage Account that contains the Terraform remote state file.

Scope:

The specific Terraform state Storage Account.

Role:

Storage Blob Data Contributor

This permission allows Terraform to access and manage the state blob required for remote state operations.

The state Storage Account is separate from the application infrastructure storage account.

Note: The management-plane Contributor role and the blob data-plane role serve different purposes. The application registration requires the appropriate permissions for both infrastructure deployment and Terraform state access.

Remote State Configuration

Terraform state is stored remotely in Azure Blob Storage.

Setting	Value
Resource Group	rg-terraform-state-dev
Storage Account	xxxx
Container	tfstate
State File	modular-function-app-dev.tfstate

A dedicated state key is used to isolate this modular implementation from the conventional Terraform implementation.

OIDC authentication and Azure AD authentication are used for backend access.

The application registration associated with the service connection must have Storage Blob Data Contributor access to the remote state Storage Account.

This ensures that Terraform can initialize the backend, read the existing state, and write updated state information during infrastructure deployment.

Terraform Initialization

Navigate to the development environment directory:

bash
cd environments/dev


Initialize Terraform:

bash
terraform init


Validate the configuration:

bash
terraform validate


Check Terraform formatting:

bash
terraform fmt -check -recursive


The .terraform.lock.hcl file is committed to the repository to maintain consistent provider selections across environments.

Azure DevOps Pipelines

Four Azure DevOps pipelines are included to automate the infrastructure lifecycle.

1. Terraform PR Validation

File: terraform-pr-validation.yml

Responsibilities:

Azure authentication using OIDC.
Terraform formatting verification.
Terraform initialization.
Terraform configuration validation.
Terraform execution plan generation.
Validation of infrastructure changes during pull requests.

This pipeline ensures that Terraform configuration changes are validated before they are merged into the main branch.

2. Terraform Deployment

File: terraform-deployment.yml

Responsibilities:

Triggered by changes to the main branch.
Azure authentication using OIDC.
Terraform initialization and validation.
Terraform plan generation.
Detection and prevention of destructive changes.
Publication of the Terraform plan as a pipeline artifact.
Deployment approval through an Azure DevOps Environment.
Application of the exact reviewed Terraform plan.

This pipeline manages the deployment of the Azure Function App infrastructure.

3. Terraform Smoke Test

File: terraform-smoke-test.yml

Responsibilities:

Verifies Azure authentication.
Initializes Terraform with the remote backend.
Validates the Terraform configuration.

This pipeline does not create or modify Azure infrastructure.

It provides a basic verification mechanism to confirm that the Terraform configuration and authentication setup are functioning correctly.

4. Terraform Cleanup

File: terraform-cleanup.yml

Responsibilities:

Requires explicit destruction confirmation.
Generates a Terraform destroy plan.
Publishes the destroy plan as a pipeline artifact.
Requires approval through an Azure DevOps Environment.
Applies the exact approved destroy plan.

Cleanup execution is restricted to the main branch and requires confirmDestroy to be set to true.

This ensures that infrastructure destruction is an intentional and controlled operation.

Security Considerations

The project incorporates the following security practices:

OIDC authentication is used instead of storing Azure client secrets in pipeline YAML.
Sensitive configuration values are supplied through Azure DevOps variable groups.
Pipeline permissions are explicitly configured for the service connection and variable group.
The application registration has subscription-level Contributor access for infrastructure deployment.
Storage Blob Data Contributor access is assigned at the remote state Storage Account scope.
Terraform state is stored remotely in Azure Blob Storage.
Branch validation is configured to validate changes before merging.
The deployment pipeline prevents destructive infrastructure changes.
Cleanup requires explicit confirmation and approval.
The Storage Account disallows public access to nested storage items and enforces HTTPS traffic.

Terraform state files and plan artifacts may contain sensitive information. Access to these artifacts and the remote state container should be restricted appropriately.

Infrastructure Outputs

The root Terraform configuration exposes useful infrastructure details, including:

Resource Group name and ID.
Storage Account name and ID.
Deployment container name.
Service Plan name and ID.
Application Insights name and ID.
Function App name and ID.
Function App hostname and HTTPS URL.
Deployment Prerequisites Checklist

Before executing the pipelines, verify the following configuration:

Azure subscription is available.
Azure application registration has been created.
OIDC federation is configured for the application registration.
Azure DevOps service connection sc-terraform-azure-dev is configured.
Application registration has Contributor access at subscription scope.
Application registration has Storage Blob Data Contributor access on the remote state Storage Account.
Remote state Storage Account and tfstate container are available.
Variable group vg-function-app-modular-dev has been created.
Required variables, including subscription_id, are configured.
All four pipelines have permission to access the variable group.
All four pipelines have permission to use the service connection.
Branch validation is configured for pull requests.
Azure DevOps Environment approval settings are configured for deployment and cleanup.
Future Enhancements
Develop and deploy a custom Python Function App application.
Integrate Azure Container Registry where appropriate for supporting workloads.
Test Function App triggers and HTTP endpoints.
Perform actual Blob Storage upload and download operations.
Further strengthen infrastructure security using managed identities and network restrictions.
License

This project is intended for learning, demonstration, and hands-on practice with Azure infrastructure provisioning, Terraform modules, Azure RBAC, and Azure DevOps CI/CD automation.