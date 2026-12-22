Modular Azure Linux VM Creation Using Terraform
Overview

This project demonstrates a reusable and modular approach to provisioning Linux Virtual Machines on Microsoft Azure using Terraform.

The infrastructure is organized using reusable Terraform modules, with environment-specific configurations maintained separately.

Currently, the project supports only the Development (dev) environment. The modular design makes it easier to extend the infrastructure to additional environments in the future.

The project also integrates Azure DevOps pipelines to automate Terraform formatting, validation, planning, deployment, smoke testing, and infrastructure cleanup.

Project Objectives
Implement reusable and maintainable Terraform modules.
Follow Infrastructure as Code (IaC) best practices.
Provision Azure infrastructure using Terraform.
Implement remote Terraform state management.
Integrate Azure DevOps CI/CD pipelines.
Implement secure Azure authentication using Workload Identity Federation (OIDC).
Separate environment configuration from reusable infrastructure definitions.
Implement branch validation and controlled deployment workflows.
Maintain a scalable structure for future environment expansion.
Project Architecture

The project follows a modular architecture that separates environment-specific configurations, reusable Terraform modules, and Azure DevOps pipeline definitions.

Repository Structure
text
Modular_VM_Creation/
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── terraform.tfvars
│       └── variables.tf
│
├── modules/
│   └── linux-vm/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── README.md
│
├── pipelines/
│   ├── terraform-pr-validation.yml
│   ├── terraform-deployment.yml
│   ├── terraform-smoke-test.yml
│   └── terraform-cleanup.yml
│
├── .gitignore
└── README.md

Directory Description
Directory / File	Description
environments/dev/	Contains Development environment configuration.
modules/linux-vm/	Contains reusable Linux VM infrastructure definitions.
pipelines/	Contains four Azure DevOps pipeline YAML files.
backend.tf	Configures Terraform remote state.
providers.tf	Defines Terraform providers and Azure configuration.
terraform.tfvars	Contains Development environment variable values.
variables.tf	Declares input variables.
outputs.tf	Defines Terraform output values.
.gitignore	Excludes local and sensitive files from Git.
Azure Resources

The reusable linux-vm module provisions the following Azure resources:

Azure Resource Group
Virtual Network (VNet)
Subnet
Network Security Group (NSG)
Public IP Address
Network Interface (NIC)
Network Interface and NSG Association
Linux Virtual Machine (Ubuntu 22.04 LTS)

These resources provide the networking and compute infrastructure required to deploy a Linux Virtual Machine in Azure.

Technology Stack
Technology	Purpose
Microsoft Azure	Cloud infrastructure platform
Terraform	Infrastructure as Code
AzureRM Provider	Azure resource provisioning and management
Azure DevOps	CI/CD pipeline automation
Git	Source control and version management
YAML	Pipeline configuration
OIDC	Secure Azure authentication
Ubuntu Linux	Virtual Machine operating system
PowerShell	Local administration and command execution
Prerequisites

Ensure the following tools and access are available before starting:

Terraform >= 1.5.0
Azure CLI
Git
Visual Studio Code (recommended)
Active Azure subscription
Azure DevOps organization and project access
SSH key pair for Linux VM authentication

The following Azure and Azure DevOps configurations must also be completed:

Microsoft Entra ID application registration.
Azure Resource Manager service connection using Workload Identity Federation (OIDC).
Azure RBAC permissions for the application registration's service principal.
Azure DevOps variable group.
Pipeline permissions for the service connection and variable group.
Branch policies with Terraform PR validation.
Azure and Azure DevOps Configuration
1. Microsoft Entra ID App Registration

An application registration is created in Microsoft Entra ID to establish the identity used by Azure DevOps for authenticating with Azure.

The application registration is associated with the Azure DevOps service connection through Workload Identity Federation (OIDC).

This approach eliminates the need to store long-lived client secrets in the pipeline.

The associated service principal must have the required Azure RBAC permissions.

Required Azure RBAC Permissions
Scope	Role	Purpose
Azure Subscription	Contributor	Allows Terraform to create, update, and delete infrastructure resources.
Azure Storage Account	Storage Blob Data Contributor	Allows Terraform to read and write the remote state blob.
Azure Storage Account	Storage Account Contributor	Required only if the workflow also needs to manage the Storage Account itself.

Important: The Storage Blob Data Contributor role is required for Azure AD-based access to the Terraform state blob. The Contributor role at subscription level does not automatically provide blob data-plane access.

Assign the required roles to the service principal associated with the application registration.

2. Azure DevOps Service Connection

An Azure Resource Manager service connection is configured in the Azure DevOps project.

The service connection uses Workload Identity Federation (OIDC) to authenticate with the Azure subscription.

The service connection allows Terraform pipelines to securely access Azure resources without maintaining client secrets.

Ensure that:

The service connection is configured with Workload Identity Federation.
The correct Azure subscription and tenant are selected.
The service connection is associated with the intended Microsoft Entra ID application registration.
The associated service principal has the required Azure RBAC permissions.
All four pipelines are authorized to use the service connection.
3. Azure DevOps Variable Group

A variable group has been created under:

Azure DevOps → Pipelines → Library

The variable group centrally manages configuration values required by the Terraform pipelines.

It helps maintain consistency and avoids duplicating common configuration values across multiple pipeline YAML files.

Ensure that:

The required pipeline variables are configured.
Sensitive values are stored as secret variables where applicable.
All four pipelines have permission to access the variable group.
4. Pipeline Permissions

The project contains four Azure DevOps pipelines.

Each pipeline must have the appropriate permissions to access the Azure service connection and variable group.

The following permissions must be configured:

Resource	Required Configuration
Azure Service Connection	Authorize all four pipelines to use the service connection.
Variable Group	Grant all four pipelines permission to access the variable group.
Pipeline Security	Ensure pipelines have the necessary permissions to execute their respective tasks.

These permissions can be configured through the respective resource security settings in Azure DevOps.

If pipeline authorization is missing, execution may fail with service connection or variable group authorization errors.

5. Branch Policies and Validation

Branch validation is configured in Azure DevOps to maintain code quality and enforce controlled changes.

A branch policy is configured on the protected target branch to integrate the Terraform PR Validation pipeline as a required build validation.

When a pull request is created or updated, the validation pipeline runs to check the Terraform configuration.

The validation process helps ensure that:

Terraform formatting checks are completed.
Terraform initialization and validation are performed.
Terraform configuration errors are identified before merging.
Infrastructure changes go through the pull request review process.
Invalid configurations are prevented from progressing through the deployment workflow.

The configured branch policy ensures that the required validation pipeline succeeds before a pull request can be completed, subject to the remaining branch policy requirements.

Getting Started
1. Clone the Repository

Clone the project repository:

powershell
git clone <repository-url>
cd Modular_VM_Creation

2. Configure the Development Environment

Navigate to the Development environment directory:

powershell
cd environments/dev


Review and configure the following files:

variables.tf – Input variable definitions.
terraform.tfvars – Development-specific configuration values.
backend.tf – Azure Storage remote state configuration.
providers.tf – AzureRM provider configuration.

Ensure that the required configuration values are provided, including:

Azure subscription and tenant details, where required.
Resource naming and location.
VM size and operating system configuration.
SSH public key.
Permitted SSH source CIDR.
Remote state backend details.

Security note: Never commit private SSH keys, passwords, access tokens, or other sensitive credentials to the repository.

3. Initialize Terraform

From the environments/dev directory, initialize Terraform:

powershell
terraform init


This command downloads the required providers and modules and initializes the configured remote backend.

4. Format Terraform Configuration

From the repository root, execute:

powershell
terraform fmt -recursive


This ensures consistent formatting across all Terraform configuration files.

5. Validate Terraform Configuration

From the Development environment directory, execute:

powershell
terraform validate


This checks the Terraform configuration for syntax and configuration errors.

6. Review the Infrastructure Plan

Generate the Terraform execution plan:

powershell
terraform plan


Review the proposed infrastructure changes before deployment.

7. Deploy Infrastructure

Infrastructure deployment is managed through the Azure DevOps deployment pipeline.

The pipeline executes the Terraform deployment workflow using the configured Azure service connection and remote state backend.

Review the Terraform plan and ensure the deployment is approved before applying changes.

Remote State Management

The project uses an Azure Storage Account as the Terraform remote state backend.

Remote state management provides centralized state storage and helps prevent conflicts during infrastructure operations.

The backend configuration includes:

Azure Resource Group.
Azure Storage Account.
Blob Container.
Environment-specific state key.
Azure AD authentication.
OIDC-based authentication.

The Development environment maintains its own Terraform state file.

The service principal associated with the Azure DevOps service connection must have the appropriate permissions to access the storage account and Terraform state blob.

In particular, the Storage Blob Data Contributor role is required for Azure AD-based blob access.

Remote state management also makes infrastructure operations easier through Azure DevOps pipelines.

Azure DevOps CI/CD Pipelines

The project contains four Azure DevOps pipelines to automate infrastructure validation, deployment, testing, and cleanup.

Pipeline	File	Responsibility
Terraform PR Validation	terraform-pr-validation.yml	Performs Terraform formatting, initialization, validation, and plan checks during pull requests.
Terraform Deployment	terraform-deployment.yml	Handles Terraform planning and controlled infrastructure deployment.
Terraform Smoke Test	terraform-smoke-test.yml	Performs post-deployment verification checks.
Terraform Cleanup	terraform-cleanup.yml	Handles controlled destruction of provisioned infrastructure.
Pipeline Workflow
text
              Developer Changes
                      │
                      ▼
                Feature Branch
                      │
                      ▼
               Pull Request
                      │
                      ▼
          Branch Policy Validation
                      │
                      ▼
          Terraform PR Validation
                      │
                      ▼
             Code Review / Merge
                      │
                      ▼
           Terraform Deployment
                      │
                      ▼
               Azure Resources
                      │
                      ▼
            Terraform Smoke Test
                      │
                      ▼
            Infrastructure Cleanup
                (When Required)

Pipeline Execution Requirements

Before running the pipelines, ensure that:

The Azure service connection is configured and authorized.
The Azure DevOps variable group is created and configured.
All four pipelines have access to the service connection.
All four pipelines have access to the variable group.
The application registration's service principal has the required Azure RBAC permissions.
Branch validation is configured on the appropriate target branch.

Deployment and cleanup operations should be protected using appropriate branch conditions, permissions, and approval mechanisms.

Terraform Module Reusability

The modules/linux-vm/ directory contains reusable Terraform definitions for provisioning Linux Virtual Machines.

The environments/dev/ directory contains the configuration specific to the Development environment.

This separation provides the following benefits:

Reusable infrastructure definitions.
Cleaner environment-specific configuration.
Easier maintenance and troubleshooting.
Reduced code duplication.
Flexibility to introduce additional environments in the future.

Currently, only the Development environment is implemented.

The structure can be extended in the future to support additional environments such as Testing and Production without duplicating the Linux VM module.

Security Considerations

Security is an important part of the infrastructure deployment process.

The project follows these security practices:

Use Workload Identity Federation (OIDC) instead of storing long-lived Azure credentials.
Use SSH key-based authentication for Linux VM access.
Restrict SSH access to trusted source IP addresses.
Never commit private keys, passwords, or sensitive credentials.
Store Terraform state remotely in Azure Storage.
Assign appropriate Azure RBAC permissions to the service principal.
Use Storage Blob Data Contributor for remote state blob access.
Restrict service connection and variable group access to authorized pipelines.
Protect deployment and cleanup pipelines with appropriate approvals.
Review Terraform execution plans before applying or destroying infrastructure.
Enforce branch validation through Azure DevOps branch policies.
Future Enhancements

The following improvements can be considered in future iterations:

Introduce additional environment configurations such as Test and Production.
Develop reusable networking modules.
Implement automated Terraform testing.
Integrate Azure Monitor and diagnostic settings.
Introduce policy-as-code validation.
Improve deployment notifications and reporting.
Enhance pipeline approval and governance mechanisms.
Contributing

Contributions and improvements are welcome.

Before submitting changes, ensure that:

Terraform files are formatted using terraform fmt -recursive.
Terraform configuration passes terraform validate.
Terraform plan output has been reviewed.
Changes are committed through a feature branch.
A pull request is submitted for review.
Required branch validation checks pass before merging.
Conclusion

This project demonstrates how Terraform modules and Azure DevOps pipelines can be combined to provision and manage Linux Virtual Machines on Microsoft Azure.

By separating reusable infrastructure modules from environment-specific configurations and implementing secure authentication, remote state management, Azure RBAC, and automated pipeline validation, the project provides a maintainable foundation for Infrastructure as Code.

The current implementation focuses on the Development environment, with a structure designed to support future expansion.