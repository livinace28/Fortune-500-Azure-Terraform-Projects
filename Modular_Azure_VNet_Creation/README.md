Modular Azure Virtual Network Provisioning Using Terraform
Overview

This project demonstrates the provisioning of Azure Virtual Network infrastructure using Terraform, reusable Infrastructure as Code (IaC) modules, and Azure DevOps CI/CD pipelines.

The implementation follows a modular Terraform architecture, separating environment-specific configurations from reusable infrastructure components. This approach improves maintainability, scalability, consistency, and reusability across different environments.

The project also demonstrates secure Azure authentication using OpenID Connect (OIDC), remote Terraform state management using Azure Blob Storage, and controlled infrastructure deployment through automated Azure DevOps pipelines.

The implementation consists of four independent CI/CD pipelines covering pull request validation, authentication testing, infrastructure deployment, and infrastructure cleanup.

Architecture

The Terraform implementation provisions the following Azure resources:

Azure Resource	Resource Name
Resource Group	rg-vnet-dev
Virtual Network	vnet-dev-01
Web Subnet	snet-web-dev
App Subnet	snet-app-dev
Web Network Security Group	nsg-web-dev
App Network Security Group	nsg-app-dev
Web Subnet–NSG Association	Web subnet association
App Subnet–NSG Association	App subnet association
Network Configuration
Configuration	Value
Azure Region	centralindia
Virtual Network Address Space	10.30.0.0/16
Web Subnet Address Space	10.30.1.0/24
App Subnet Address Space	10.30.2.0/24

The Web and App subnets are independently associated with their respective Network Security Groups (NSGs).

No custom NSG security rules are configured in this implementation. Azure default NSG rules remain applicable.

Technology Stack
Cloud Platform: Microsoft Azure
Infrastructure as Code: Terraform 1.17.2
Terraform Provider: AzureRM 4.x
CI/CD Platform: Azure DevOps
Pipeline Definition: YAML
Authentication: OpenID Connect (OIDC)
Remote State: Azure Blob Storage
Version Control: Git
Repository Structure
text
Modular_Azure_VNet_Creation/
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── providers.tf
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── terraform.tfvars
│       └── .terraform.lock.hcl
│
├── modules/
│   └── virtual-network/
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

Terraform Module Architecture

The project follows a reusable module-based architecture with a clear separation between the root module and child module.

1. Root Module – Environment Configuration

Location: environments/dev/

The root module manages the development environment configuration and acts as the entry point for Terraform execution.

Responsibilities:

Configure the AzureRM Terraform provider.
Configure the Azure Blob Storage remote backend.
Define environment-specific input variables.
Reference and deploy the reusable Virtual Network module.
Manage module inputs and outputs.
Expose infrastructure outputs for verification and integration.
2. Child Module – Virtual Network Infrastructure

Location: modules/virtual-network/

The child module contains reusable Terraform resource definitions responsible for provisioning Azure networking infrastructure.

Resources provisioned:

Azure Resource Group.
Azure Virtual Network.
Multiple subnets using Terraform for_each.
Web Network Security Group.
App Network Security Group.
Subnet-to-NSG associations.

The module uses input variables and outputs to avoid hardcoding environment-specific configurations, allowing the same module to be reused across development, testing, and production environments.

Remote Terraform State Management

Terraform state is maintained remotely using Azure Blob Storage.

Backend Configuration
Setting	Value
Resource Group	rg-terraform-state-dev
Storage Account	xxxxstorageaccount
Container	tfstate
State File	modular-vnet-dev.tfstate

The project maintains an independent Terraform state file within the configured storage container.

This provides state isolation from other infrastructure projects, even when multiple projects share the same storage account and container.

Azure AD-based authentication and OIDC are used for secure backend access without embedding long-lived credentials in the Terraform configuration.

Azure Authentication and Access Configuration

Before executing the Terraform pipelines, the required Microsoft Entra ID and Azure DevOps resources must be configured.

1. Microsoft Entra ID App Registration

An App Registration must be created in Microsoft Entra ID to establish federated authentication between Azure DevOps and Azure using OpenID Connect (OIDC).

The associated application identity/service principal is used by the Azure DevOps service connection to authenticate with Azure.

Azure RBAC Permissions

The application identity requires the following Azure RBAC role assignments:

Scope	Required Role	Purpose
Azure Subscription	Contributor	Allows Terraform to create, update, and manage Azure infrastructure resources.
Terraform State Storage Account	Storage Blob Data Contributor	Allows Terraform to read and write state files in Azure Blob Storage.

Permission requirements:

Assign the Contributor role at the subscription level.
Assign the Storage Blob Data Contributor role at the storage account level where the Terraform state file is maintained.
Configure federated identity credentials to establish trust between the Azure DevOps service connection and the Microsoft Entra ID application.
Ensure the federated credential issuer, subject, and audience match the Azure DevOps workload identity federation configuration.

The subscription-level Contributor permission enables infrastructure management, while the storage-level data permission provides access to Terraform state blobs.

These are separate RBAC assignments and must be configured independently.

2. Azure DevOps Service Connection

An Azure Resource Manager service connection must be created in Azure DevOps to establish authenticated communication between the pipelines and Azure.

Configuration	Value
Service Connection Name	sc-terraform-azure-dev
Authentication Method	Workload Identity Federation (OIDC)
Azure Identity	Configured App Registration
Scope	Azure Subscription

The service connection uses federated authentication instead of storing long-lived Azure client secrets in pipeline YAML.

Pipeline authorization:

The service connection must be authorized for the pipelines that reference it.

The project includes four pipelines:

Terraform PR Validation.
Terraform Smoke Test.
Terraform Deployment.
Terraform Cleanup.

Configure the appropriate pipeline permissions in Azure DevOps to allow the pipelines to use the service connection.

3. Azure DevOps Variable Group

A variable group must be created in the Azure DevOps Library to centralize environment-specific configuration.

Configuration	Value
Variable Group Name	vg-azure-vnet-dev
Purpose	Centralized Terraform and Azure environment configuration

The variable group contains environment-specific values, including:

Azure Subscription ID.
Azure Region.
Azure Resource Group Name.

Pipeline authorization:

The variable group must be authorized for all four Terraform pipelines.

Ensure that each pipeline has the required permission to access the variable group during execution.

This provides consistent configuration across validation, smoke testing, deployment, and cleanup workflows.

4. Azure DevOps Resource Permissions

Both the Azure service connection and variable group require appropriate pipeline authorization.

Pipeline	Service Connection Access	Variable Group Access
Terraform PR Validation	As referenced in YAML	Required
Terraform Smoke Test	Required	Required
Terraform Deployment	Required	Required
Terraform Cleanup	Required	Required

Pipeline permissions should be explicitly configured in Azure DevOps rather than assuming that creating the service connection and variable group automatically authorizes every pipeline.

Azure DevOps CI/CD Pipeline Implementation

The project implements four independent Azure DevOps YAML pipelines, each responsible for a specific stage of the infrastructure lifecycle.

1. Terraform PR Validation Pipeline

File: pipelines/terraform-pr-validation.yml

Purpose: Validate Terraform configuration before merging changes into the primary branch.

Responsibilities:

Verify Terraform code formatting using terraform fmt.
Initialize Terraform using the committed provider dependency lock file.
Validate Terraform configuration using terraform validate.
Generate a Terraform execution plan.
Integrate with Azure DevOps pull-request branch policies.

Outcome: Identifies formatting issues, configuration errors, and proposed infrastructure changes before code is merged.

2. Terraform Smoke Test Pipeline

File: pipelines/terraform-smoke-test.yml

Purpose: Verify Azure authentication and Terraform backend connectivity without provisioning infrastructure.

Responsibilities:

Validate Azure service connection authentication.
Verify the configured Azure subscription.
Test OIDC-based authentication.
Initialize the Terraform remote backend.
Validate Terraform configuration.

Outcome: Confirms that Azure DevOps can authenticate with Azure and initialize the Terraform environment successfully.

This pipeline does not deploy or modify infrastructure.

3. Terraform Deployment Pipeline

File: pipelines/terraform-deployment.yml

Purpose: Provision or update Azure infrastructure through a controlled deployment process.

Responsibilities:

Initialize and validate Terraform configuration.
Generate a Terraform execution plan.
Publish the generated plan as a pipeline artifact.
Review planned infrastructure changes.
Apply safeguards against unintended resource deletion or replacement.
Require manual approval through the terraform-vnet-dev Azure DevOps environment.
Apply the exact saved Terraform plan that received approval.

Deployment Controls:

Deployment is restricted to the main branch.
Infrastructure changes are reviewed before application.
Environment approval is required.
The approved Terraform plan is used for execution.

Outcome: Provides a controlled and auditable infrastructure deployment workflow.

4. Terraform Cleanup Pipeline

File: pipelines/terraform-cleanup.yml

Purpose: Safely remove the provisioned infrastructure when required.

Responsibilities:

Require explicit confirmation through the confirmDestroy parameter.
Generate a Terraform destroy plan.
Publish the destroy plan as a pipeline artifact.
Verify the source commit and Terraform version.
Require manual approval through the terraform-vnet-cleanup environment.
Execute the exact approved destroy plan.

Cleanup Controls:

Cleanup is restricted to the main branch.
Explicit destruction confirmation is mandatory.
The destroy plan must be reviewed.
Environment approval is required before execution.

Outcome: Provides a controlled infrastructure decommissioning process and reduces the risk of accidental resource deletion.

Azure DevOps Branch Validation and Governance

Branch validation is configured to maintain code quality and prevent unvalidated Terraform changes from reaching the primary branch.

The project uses a feature branch for development and the main branch as the primary integration and deployment branch.

Branch Configuration
Configuration	Value
Primary Branch	main
Feature Branch	feature/modular-terraform-azure-vnet
PR Validation Pipeline	terraform-pr-validation.yml
Branch Validation Controls

The PR Validation pipeline is integrated with Azure DevOps branch policies.

The intended workflow includes:

Developers make Terraform changes in the feature branch.
Pull requests are created targeting main.
The PR Validation pipeline executes automatically through branch validation.
Terraform formatting and configuration validation are performed.
Required branch policies must be satisfied before merging.
Changes are merged into main only after successful validation and required reviews.

Deployment and cleanup pipelines are restricted to the primary branch.

This establishes a validation gate between Terraform development and infrastructure deployment.

Security and Governance

Security and deployment governance are incorporated throughout the Terraform and Azure DevOps implementation.

The following practices are implemented:

OIDC Authentication: Uses federated authentication instead of storing long-lived Azure client secrets in pipeline YAML.
App Registration: Uses a Microsoft Entra ID application identity for Azure authentication.
Subscription-Level RBAC: Assigns Contributor access to the application identity at the Azure subscription scope.
Storage-Level RBAC: Assigns Storage Blob Data Contributor access at the Terraform state storage account scope.
Azure Service Connection: Provides authenticated access to Azure resources through Azure DevOps.
Variable Group Authorization: Restricts pipeline access to the required environment-specific variables.
Remote State Management: Stores Terraform state in Azure Blob Storage.
State Isolation: Maintains a dedicated state file for the modular VNet project.
Provider Version Control: Commits .terraform.lock.hcl to maintain consistent provider dependencies.
Sensitive File Protection: Excludes local Terraform variable files, state files, and sensitive configuration from Git.
Branch-Based Deployment: Restricts infrastructure deployment and cleanup to the primary branch.
Branch Validation: Integrates PR validation with Azure DevOps branch policies.
Approval Gates: Requires environment-based approval before deployment and destruction.
Plan-Based Execution: Uses saved Terraform plan artifacts to ensure the reviewed plan is the one executed.
Infrastructure Delivery Workflow

The following workflow represents the intended development and deployment lifecycle:

Create the Microsoft Entra ID App Registration.
Configure OIDC federated credentials.
Assign Contributor access at the Azure subscription level.
Assign Storage Blob Data Contributor access at the Terraform state storage account level.
Create the Azure DevOps service connection using Workload Identity Federation.
Create the Azure DevOps variable group and configure the required variables.
Authorize the four pipelines to access the service connection and variable group as required.
Configure Azure DevOps environments and approval checks.
Configure branch validation and PR policies for the main branch.
Develop Terraform changes in the feature branch.
Execute the PR Validation pipeline to verify formatting and configuration.
Execute the Smoke Test pipeline to validate Azure authentication and backend connectivity.
Create a pull request targeting main.
Complete the required pull-request validation and merge the changes.
Execute the Terraform Deployment pipeline.
Review the generated Terraform execution plan.
Obtain the required Azure DevOps environment approval.
Apply the approved Terraform plan.
Verify the provisioned Azure resources.
When infrastructure removal is required, execute the Cleanup pipeline with explicit confirmation and approval.
Key Learning Outcomes

This project demonstrates practical implementation experience in the following areas:

Terraform and Infrastructure as Code
Designing reusable Terraform modules.
Separating root modules and child modules.
Working with Terraform variables and outputs.
Using for_each for dynamic resource creation.
Managing Terraform provider versions and dependency lock files.
Implementing remote Terraform state management.
Microsoft Azure
Provisioning Azure Virtual Network infrastructure.
Creating and managing subnets.
Configuring Network Security Groups.
Associating NSGs with subnets.
Configuring Microsoft Entra ID App Registrations.
Implementing Azure RBAC at subscription and storage account scopes.
Integrating Terraform with Azure OIDC authentication.
Azure DevOps and CI/CD
Building four independent YAML-based Azure DevOps pipelines.
Integrating Azure Resource Manager service connections.
Implementing Workload Identity Federation.
Managing Azure DevOps variable groups and pipeline permissions.
Separating validation, deployment, and cleanup workflows.
Managing pipeline artifacts.
Implementing branch validation and PR policies.
Configuring deployment environments and approval gates.
Applying controlled infrastructure deployment and destruction workflows.
Conclusion

This project demonstrates a modular, reusable, secure, and controlled approach to provisioning Azure networking infrastructure using Terraform and Azure DevOps.

By combining reusable Terraform modules, remote state management, OIDC authentication, Azure RBAC, branch validation, and automated CI/CD pipelines, the implementation establishes a structured foundation for managing Azure infrastructure through Infrastructure as Code.

The separation of infrastructure configuration, authentication, pipeline authorization, validation, deployment, and cleanup provides better maintainability and governance.

The architecture can be extended to support additional environments and Azure services, making it a suitable foundation for scalable and maintainable cloud infrastructure automation.