Modular Azure Event Hubs Analytics Creation
Overview

This project provisions an event-driven telemetry analytics solution on Microsoft Azure using reusable Terraform modules.

The solution collects machine telemetry through Azure Event Hubs, processes incoming events using Azure Stream Analytics, and stores aggregated analytics results in Azure Blob Storage.

The infrastructure is provisioned through Azure DevOps pipelines using Terraform and OpenID Connect (OIDC) authentication.

The implementation follows a modular infrastructure-as-code approach, supporting separate development, test, and production environments.

Architecture
text
Local Python Telemetry Producer
              |
              v
      Azure Event Hubs
              |
              v
   Azure Stream Analytics
       (1-minute window)
              |
              v
       Azure Blob Storage
       (JSON output files)

Azure Resources
Azure Resource Group
Azure Event Hubs Namespace
Azure Event Hub
Event Hubs Consumer Group
Azure Storage Account
Azure Blob Container
Azure Stream Analytics Job
System-assigned Managed Identity
Azure RBAC Role Assignments
Stream Analytics Event Hubs Input
Stream Analytics Blob Storage Output
Terraform Module Structure
text

Modular_Azure_Event_Hubs_Analytics_Creation/
│
├── environments/
│   ├── dev/
│   │   ├── backend.tf
│   │   ├── providers.tf
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── outputs.tf
│   │
│   ├── test/
│   └── prod/
│
├── modules/
│   ├── resource-group/
│   ├── event-hub/
│   ├── storage/
│   └── stream-analytics/
│
├── python-producer/
│   └── producer.py
│
├── pipelines/
│   ├── terraform-pr-validation.yml
│   ├── terraform-smoke-test.yml
│   ├── terraform-deployment.yml
│   └── terraform-cleanup.yml
│
├── .gitignore
└── README.md

Module Responsibilities
Module	Responsibility
resource-group	Creates the Azure Resource Group
event-hub	Creates the Event Hubs Namespace, Event Hub and Consumer Group
storage	Creates the Storage Account and private Blob Container
stream-analytics	Creates the Stream Analytics Job, managed identity, RBAC assignments, Event Hubs input and Blob Storage output
Azure Resource Configuration
Resource	Configuration
Resource Group	rg-eventhub-analytics-dev
Location	Central India
Event Hubs Namespace	evh-ns-telemetry-dev
Event Hub	eh-machine-telemetry
Consumer Group	cg-analytics
Event Hubs SKU	Standard
Throughput Units	1
Event Hub Partitions	2
Storage Account	xxxxehanalytics111
Blob Container	analytics-output
Stream Analytics Job	asa-telemetry-dev
Streaming Units	1
Data Processing

The local Python producer generates machine telemetry containing:

Device ID
Temperature
Humidity
Timestamp

Events are sent to Azure Event Hubs.

Azure Stream Analytics processes the incoming telemetry using a one-minute tumbling window and calculates:

Window end timestamp
Device ID
Average temperature
Event count

The aggregated results are written to Azure Blob Storage in JSON Lines format.

Stream Analytics Query
sql
SELECT
    System.Timestamp() AS WindowEnd,
    deviceId,
    AVG(temperature) AS averageTemperature,
    COUNT(*) AS eventCount
INTO [blob-output]
FROM [eventhub-input]
GROUP BY
    deviceId,
    TumblingWindow(minute, 1)

Security and Authentication

The solution uses Azure DevOps service connections and OpenID Connect (OIDC) authentication to securely authenticate Terraform deployments against Azure.

Azure DevOps Authentication
Azure DevOps authenticates to Azure using OIDC.
An Azure Resource Manager service connection must be configured in the Azure DevOps project.
The service connection must use workload identity federation (OIDC).
The service connection must be authorized for all four Terraform pipelines.
The associated Microsoft Entra ID application registration must have the required Azure RBAC permissions.
Application Registration Permissions

The application registration used by the Azure DevOps service connection requires the following Azure permissions:

Scope	Required Role	Purpose
Azure Subscription	Contributor	Allows Terraform to provision and manage Azure resources within the subscription
Terraform State Storage Account	Storage Blob Data Contributor	Allows Terraform to access and manage the remote state blob

Important: The Contributor role must be assigned at the subscription scope. Storage Blob Data Contributor must be assigned at the scope of the existing Storage Account used for Terraform remote state.

The application registration must also have its federated credential configured to trust the appropriate Azure DevOps service connection identity.

Stream Analytics Managed Identity

The Stream Analytics Job uses a system-assigned managed identity.

The following permissions are assigned:

Azure Event Hubs Data Receiver: Allows the Stream Analytics Job to consume telemetry events from Event Hubs.
Storage Blob Data Contributor: Allows the Stream Analytics Job to write aggregated output files to Blob Storage.
Additional Security Configuration
The Blob Container is private.
Storage Account enforces HTTPS-only traffic.
Minimum TLS version is 1.2.
Public nested-item access is disabled.
Terraform state is maintained in Azure Blob Storage.
Authentication uses OIDC instead of long-lived client secrets.
Azure DevOps Configuration and Prerequisites

The project uses Azure DevOps for Terraform automation, validation, deployment, and cleanup.

Before executing the pipelines, the following Azure DevOps configurations must be completed.

1. Azure DevOps Service Connection

An Azure Resource Manager service connection must be created and configured in Azure DevOps.

Configuration requirements:

Authentication method: Workload Identity Federation (OIDC).
Identity: Microsoft Entra ID application registration.
Subscription: Target Azure subscription.
Tenant: Corresponding Microsoft Entra ID tenant.
Service connection: Must be authorized for all four pipelines.

The service connection is used by Terraform to authenticate against Azure during infrastructure provisioning and destruction.

2. Variable Group

A shared Azure DevOps Variable Group has been created to maintain common pipeline configuration values.

The Variable Group contains the configuration required by the Terraform pipelines, such as environment-specific settings and Azure deployment parameters.

The Variable Group must be authorized for all four pipelines.

Required permissions:

Enable the appropriate pipeline permissions for the Variable Group.
Grant access to the PR Validation pipeline.
Grant access to the Smoke Test pipeline.
Grant access to the Deployment pipeline.
Grant access to the Cleanup pipeline.

Ensure that each pipeline can read the required variables during execution.

3. Pipeline Permissions

There are four Azure DevOps pipelines configured for this project.

Both the Azure Resource Manager service connection and the shared Variable Group must have the necessary pipeline permissions.

Pipeline	Service Connection Access	Variable Group Access
PR Validation	Required	Required
Smoke Test	Required	Required
Deployment	Required	Required
Cleanup	Required	Required

Pipeline permissions must be explicitly configured to prevent authorization failures during execution.

4. Branch Validation

Branch validation is configured to enforce Terraform validation before changes are merged into the target branch.

The PR Validation pipeline is integrated with the branch validation process.

This ensures that changes are checked before they are merged, helping maintain Terraform configuration quality and prevent invalid infrastructure changes from reaching deployment workflows.

The branch validation process supports:

Terraform formatting checks.
Terraform initialization.
Terraform configuration validation.
Pull request validation before merging.
5. Azure RBAC Prerequisites

The Microsoft Entra ID application registration associated with the Azure DevOps service connection must have the following role assignments:

Identity	Scope	Role
Application Registration	Azure Subscription	Contributor
Application Registration	Existing Terraform State Storage Account	Storage Blob Data Contributor
Stream Analytics Managed Identity	Event Hub	Azure Event Hubs Data Receiver
Stream Analytics Managed Identity	Output Storage Account / Container	Storage Blob Data Contributor

These role assignments are required for Terraform infrastructure management, remote state access, and Stream Analytics data processing.

Terraform Configuration
Component	Version / Configuration
Terraform	1.17.2
AzureRM Provider	4.81.0
Provider Version Constraint	~> 4.0
Authentication	OIDC
Backend	Azure Blob Storage

The modular implementation uses a separate Terraform state key:

text
modular-event-hubs-analytics-dev.tfstate


The remote backend is maintained in a pre-existing Azure Storage Account.

The application registration requires Storage Blob Data Contributor permissions on this Storage Account to read and update the Terraform state.

Azure DevOps Pipelines

The project contains four Azure DevOps pipelines responsible for Terraform validation, testing, deployment, and infrastructure cleanup.

1. PR Validation Pipeline

File: terraform-pr-validation.yml

Responsibilities:

Executes Terraform formatting checks.
Initializes Terraform.
Validates Terraform configuration.
Performs validation during pull request workflows.
Supports branch validation before merging changes.
2. Smoke Test Pipeline

File: terraform-smoke-test.yml

Responsibilities:

Initializes Terraform.
Executes Terraform formatting checks.
Validates Terraform configuration.
Identifies configuration issues before deployment.
3. Deployment Pipeline

File: terraform-deployment.yml

Responsibilities:

Initializes the Terraform backend.
Generates a Terraform execution plan.
Reviews the proposed infrastructure changes.
Deploys Azure resources after approval.

The deployment pipeline uses the configured Azure DevOps service connection and shared Variable Group.

An approval gate is configured before infrastructure deployment.

4. Cleanup Pipeline

File: terraform-cleanup.yml

Responsibilities:

Initializes the Terraform backend.
Generates a Terraform destruction plan.
Reviews the resources proposed for deletion.
Removes the provisioned Azure infrastructure after approval.

The cleanup pipeline uses the same service connection and shared Variable Group.

An approval gate is configured before infrastructure destruction.

Deployment Workflow

The overall deployment process follows these steps:

Push Terraform configuration changes to the repository.
Create a pull request.
Execute the PR Validation pipeline through branch validation.
Resolve any formatting or validation issues.
Merge the validated changes into the target branch.
Run the Smoke Test pipeline.
Run the Deployment pipeline.
Review the generated Terraform plan.
Approve deployment through the configured Azure DevOps environment.
Verify the provisioned resources in the Azure Portal.
Testing and Verification

The solution can be verified through the following checks:

Confirm that the Event Hubs Namespace and Event Hub are provisioned.
Run the local Python telemetry producer.
Verify incoming events in Event Hubs.
Confirm that Stream Analytics input and output connections succeed.
Start the Stream Analytics Job.
Verify that telemetry is aggregated into one-minute windows.
Confirm that JSON output files are generated in the Blob Container.
Verify that the Stream Analytics managed identity has the required RBAC permissions.
Confirm that the Terraform state is stored in the remote Azure Blob Storage backend.
Verify that all four Azure DevOps pipelines can access the configured service connection and Variable Group.
Confirm that branch validation executes successfully for pull requests.
Cleanup

Use the Terraform Cleanup pipeline to remove the provisioned Azure resources.

The cleanup process follows these steps:

Execute the Cleanup pipeline.
Initialize the Terraform backend.
Generate the Terraform destruction plan.
Review the resources proposed for deletion.
Approve the cleanup through the configured Azure DevOps environment.
Verify that the provisioned infrastructure has been removed.

Important: The Terraform state Storage Account is pre-existing infrastructure and is not managed or deleted by this project.

The remote state Storage Account must remain available to support Terraform state management and subsequent infrastructure operations.

Summary

This project demonstrates a modular, reusable, and automated approach to provisioning an Azure Event Hubs analytics solution using Terraform.

The implementation incorporates:

Modular Terraform infrastructure.
Azure Event Hubs for telemetry ingestion.
Azure Stream Analytics for real-time event processing.
Azure Blob Storage for analytics output.
System-assigned managed identities and Azure RBAC.
Azure DevOps OIDC authentication.
Shared Variable Group configuration.
Azure DevOps service connection authorization.
Four dedicated Terraform pipelines.
Branch validation for pull request workflows.
Approval-controlled infrastructure deployment and cleanup.
Remote Terraform state management using Azure Blob Storage.

The solution provides a structured foundation for deploying and managing event-driven analytics infrastructure across multiple Azure environments.