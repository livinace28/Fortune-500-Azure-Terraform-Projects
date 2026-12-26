
# Modular Azure Cosmos DB Creation using Terraform

## Overview

This project provisions Azure Cosmos DB infrastructure using reusable Terraform modules and Azure DevOps CI/CD pipelines.

The implementation follows a modular Infrastructure as Code (IaC) approach, separating environment-specific configuration from reusable infrastructure resources.

The project demonstrates:

- Terraform modularization and reusable infrastructure components.
- Azure Resource Group and Cosmos DB provisioning.
- Azure Cosmos DB for NoSQL.
- Serverless capacity configuration.
- NoSQL database and container creation.
- Partition key configuration.
- Terraform remote state management.
- Azure authentication using OpenID Connect (OIDC).
- Controlled infrastructure deployment through Azure DevOps.
- Terraform plan artifact generation and approval-based deployment.
- Manual NoSQL document insertion, querying and retrieval through Azure Portal Data Explorer.

The project provisions an Azure Cosmos DB account using the native NoSQL API, along with a NoSQL database and container.

The scope is intentionally limited to Cosmos DB infrastructure creation and basic NoSQL data operations. No application, API Management, integration layer, virtual network, or managed identity is provisioned.

---

## Project Scope

The objective is to create a simple, modular Terraform implementation for Azure Cosmos DB and validate that the deployed NoSQL database is functional.

### Infrastructure Provisioned

| Resource | Name |
|---|---|
| Resource Group | `rg-cosmosdb-dev` |
| Cosmos DB Account | `cosmos-ecom-dev-xxx26` |
| NoSQL Database | `EcommerceDB` |
| NoSQL Container | `Products` |

### Functional Validation

After deployment, the following operations are performed through Azure Portal Data Explorer:

1. Verify the Cosmos DB account.
2. Verify the NoSQL database.
3. Verify the NoSQL container.
4. Verify the partition key configuration.
5. Insert JSON product documents.
6. Retrieve all inserted documents.
7. Execute filtered SQL queries.
8. Retrieve an individual product using its document ID.

---

## Architecture

The Terraform implementation creates the following Azure resources:

```text
Azure Subscription
       |
       |
Resource Group
rg-cosmosdb-dev
       |
       |
Azure Cosmos DB Account
cosmos-ecom-dev-yjb26
       |
       |
NoSQL Database
EcommerceDB
       |
       |
NoSQL Container
Products
       |
       |
JSON Documents
       |
       |
Azure Portal Data Explorer
       |
       |
SQL Queries and Document Retrieval
```

### Cosmos DB Configuration

| Configuration | Value |
|---|---|
| Azure Region | `centralindia` |
| API | Azure Cosmos DB for NoSQL |
| Account Kind | `GlobalDocumentDB` |
| Offer Type | `Standard` |
| Capacity Mode | Serverless |
| Consistency Level | `Session` |
| Automatic Failover | Disabled |
| Public Network Access | Enabled |
| Database Name | `EcommerceDB` |
| Container Name | `Products` |
| Partition Key Path | `/category` |
| Partition Key Version | `2` |
| Number of Regions | 1 |
| Multi-region Writes | Disabled |

The Cosmos DB account is configured as a single-region serverless account.

Serverless capacity mode avoids configuring provisioned throughput for this learning project.

The NoSQL container uses `/category` as its partition key path. Documents stored in the container include the `category` property to satisfy the partition key configuration.

### Design Decisions

The following decisions keep the project focused:

- Use the native Cosmos DB NoSQL API.
- Use serverless capacity mode.
- Use a single Azure region.
- Use Session consistency.
- Use `/category` as the container partition key.
- Enable public network access for straightforward learning and Data Explorer access.
- Avoid unnecessary application and integration components.
- Use Terraform modules for Resource Group and Cosmos DB provisioning.

The project does not provision:

- Azure API Management.
- Azure Functions or App Services.
- C# applications.
- Virtual Networks or private endpoints.
- Managed Identities.
- Application integration components.
- Multi-region Cosmos DB configurations.

---

## Technology Stack

- Microsoft Azure
- Azure Cosmos DB for NoSQL
- Terraform 1.17.2
- AzureRM Terraform Provider 4.x
- Azure DevOps
- Azure DevOps YAML Pipelines
- OpenID Connect (OIDC)
- Azure Blob Storage for Terraform remote state
- Azure CLI
- Git
- JSON
- Cosmos DB SQL Query Language

---

## Repository Structure

```text
Modular_Azure_CosmosDB_Creation/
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
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── cosmosdb/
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

**Note:** `terraform.tfvars` is a local configuration file and is excluded from Git. It is shown in the repository structure for learning purposes only.

The `.terraform.lock.hcl` file is committed to Git to maintain consistent provider dependency selections across local and pipeline executions.

---

## Terraform Module Design

### Root Module

Directory: `environments/dev`

The root module contains the development environment configuration.

Responsibilities:

- Configure the AzureRM provider.
- Configure the remote Terraform backend.
- Define environment-specific variables and defaults.
- Call the reusable Resource Group module.
- Call the reusable Cosmos DB module.
- Expose infrastructure outputs.

The root module connects the child modules and passes the required configuration values.

### Child Modules

The project contains two reusable Terraform modules.

#### 1. Resource Group Module

Directory: `modules/resource-group`

Provisions:

- Azure Resource Group.

Inputs:

- Resource Group name.
- Azure region.
- Resource tags.

Outputs:

- Resource Group name.
- Resource Group location.
- Resource Group ID.

#### 2. Cosmos DB Module

Directory: `modules/cosmosdb`

Provisions:

- Azure Cosmos DB account.
- NoSQL database.
- NoSQL container.

Inputs:

- Cosmos DB account name.
- Resource Group name.
- Azure region.
- Database name.
- Container name.
- Partition key path.
- Resource tags.

Outputs:

- Cosmos DB account name.
- Cosmos DB account ID.
- Cosmos DB endpoint.
- NoSQL database name.
- NoSQL container name.
- NoSQL container ID.

### Module Dependency

The root module creates the Resource Group first and passes its name and location to the Cosmos DB module.

The Cosmos DB database and container are created using dependencies on the Cosmos DB account.

This maintains a clear resource dependency sequence without introducing unnecessary Terraform complexity.

---

## Terraform Configuration

### Environment Variables

The development environment defines the following default values in `environments/dev/variables.tf`:

| Variable | Default Value |
|---|---|
| `location` | `centralindia` |
| `resource_group_name` | `rg-cosmosdb-dev` |
| `cosmosdb_account_name` | `cosmos-ecom-dev-xxx26` |
| `database_name` | `EcommerceDB` |
| `container_name` | `Products` |
| `partition_key_path` | `/category` |

The `subscription_id` variable is supplied through the Azure DevOps variable group.

All other infrastructure configuration values use defaults defined in Terraform `variables.tf`.

A local `terraform.tfvars` file can be used for personal learning and local configuration, but it is excluded from Git.

### Terraform Outputs

The root module exposes:

- Resource Group name.
- Resource Group ID.
- Cosmos DB account name.
- Cosmos DB account endpoint.
- NoSQL database name.
- NoSQL container name.

These outputs provide useful deployment information and can also be used for subsequent infrastructure verification.

---

## Remote State Management

Terraform state is stored remotely in Azure Blob Storage.

| Setting | Value |
|---|---|
| Resource Group | `rg-terraform-state-dev` |
| Storage Account | `xxxstorageaccount` |
| Container | `tfstate` |
| State File | `modular-cosmosdb-dev.tfstate` |
| Backend Authentication | OIDC |
| Azure AD Storage Authentication | Enabled |

The Cosmos DB project uses its own independent state file.

This keeps its Terraform state separate from other infrastructure projects, even when they share the same storage account and container.

The remote backend is pre-created and reused by the project.

The project does not create or destroy the shared Terraform state infrastructure.

### Backend Configuration

The backend uses:

```hcl
use_oidc         = true
use_azuread_auth = true
```

This allows Terraform to authenticate to the remote backend using Azure AD authentication and OIDC.

---

## Azure DevOps Configuration

The project uses the following Azure DevOps resources.

| Configuration | Name |
|---|---|
| Service Connection | `sc-terraform-azure-dev` |
| Variable Group | `vg-azure-cosmosdb-dev` |
| Deployment Environment | `terraform-cosmosdb-dev` |
| Cleanup Environment | `terraform-cosmosdb-cleanup` |
| Primary Branch | `main` |
| Feature Branch | `feature/azure-cosmosdb` |
| Terraform Version | `1.17.2` |

The service connection is configured for Azure authentication using OIDC.

The variable group provides the Azure subscription ID to the pipelines.

Other infrastructure configuration values are maintained as defaults in Terraform `variables.tf`.

The local `terraform.tfvars` file is excluded from Git.

The pipelines use the same Terraform version and the committed provider lock file to maintain consistency.

---

## CI/CD Pipeline Design

Four Azure DevOps YAML pipelines are implemented.

Each pipeline has a separate responsibility.

The intended execution order is:

```text
Feature Branch
      |
      |
1. Smoke Test
      |
      |
2. PR Validation
      |
      |
Pull Request
      |
      |
Merge into main
      |
      |
3. Deployment
      |
      |
Plan Artifact
      |
      |
Approval
      |
      |
Terraform Apply
      |
      |
4. Cleanup (when required)
```

### 1. Smoke Test

File:

`pipelines/terraform-smoke-test.yml`

Purpose:

Verify that the Terraform project can authenticate to Azure, access its remote backend, and validate the Terraform configuration before proceeding with PR validation.

Responsibilities:

1. Authenticate using the Azure DevOps service connection.
2. Verify the active Azure subscription.
3. Configure Terraform OIDC authentication.
4. Install the configured Terraform version.
5. Initialize the Terraform remote backend.
6. Validate the Terraform configuration.

The Smoke Test does not deploy infrastructure.

It also does not require resources to exist in Azure.

It does not retrieve Terraform outputs or execute Azure resource existence checks.

**Important:** This pipeline is designed to run before PR Validation and before infrastructure deployment.

A successful Smoke Test confirms that the Terraform configuration and its Azure authentication/backend prerequisites are ready for the next stage.

### 2. PR Validation

File:

`pipelines/terraform-pr-validation.yml`

Purpose:

Validate Terraform changes and generate a Terraform execution plan before merging changes into the primary branch.

Responsibilities:

- Check Terraform formatting.
- Initialize Terraform using the committed provider lock file.
- Validate Terraform configuration.
- Generate a Terraform execution plan.
- Support pull-request validation through Azure DevOps branch policies.

The PR Validation pipeline does not apply infrastructure changes.

It is used to identify configuration errors and review planned infrastructure changes before merging the feature branch.

### 3. Deployment

File:

`pipelines/terraform-deployment.yml`

Purpose:

Deploy the reviewed Terraform infrastructure changes through Azure DevOps.

Responsibilities:

1. Run on the primary branch.
2. Initialize Terraform with the remote backend.
3. Validate the Terraform configuration.
4. Generate a Terraform plan.
5. Validate the planned infrastructure changes.
6. Check for unexpected resource deletions or replacements.
7. Publish the Terraform plan as a pipeline artifact.
8. Require approval through the `terraform-cosmosdb-dev` environment.
9. Download the published plan artifact.
10. Apply the exact approved Terraform plan.

The deployment pipeline separates plan generation and infrastructure application.

The Apply stage uses the plan artifact generated during the Plan stage instead of generating a new plan.

This ensures that the infrastructure changes reviewed during the approval process are the changes applied by Terraform.

Deployment is restricted to the `main` branch.

### 4. Cleanup

File:

`pipelines/terraform-cleanup.yml`

Purpose:

Remove the Cosmos DB project infrastructure when it is no longer required.

Responsibilities:

- Require explicit `confirmDestroy` parameter confirmation.
- Generate and publish a Terraform destroy plan.
- Verify the source commit and Terraform version.
- Require approval through the `terraform-cosmosdb-cleanup` environment.
- Download and execute the approved destroy plan.
- Remove only the resources managed by the Cosmos DB project's Terraform state.

Cleanup is restricted to the `main` branch.

The shared Terraform remote state infrastructure must never be destroyed by this project cleanup pipeline.

The `confirmDestroy` parameter provides an additional safeguard against accidental infrastructure deletion.

---

## Pipeline Execution and Validation Results

The following validations were performed during the project implementation.

### 1. Local Terraform Validation

Terraform was installed locally using version `1.17.2`.

The following commands were executed:

```powershell
terraform version

terraform fmt -recursive

cd environments/dev

terraform init

terraform validate

cd ../..

terraform fmt -check -recursive
```

Results:

| Validation | Result |
|---|---|
| Terraform version verification | Passed |
| Terraform formatting | Passed |
| Remote backend initialization | Passed |
| Module initialization | Passed |
| AzureRM provider installation | Passed |
| Terraform validation | Passed |
| Final formatting check | Passed |

The AzureRM provider version selected through the committed lock file was `4.81.0`.

The lock file was also prepared for both Windows and Linux platforms to support local Windows execution and Azure DevOps Linux agents.

### 2. Smoke Test Pipeline

The Smoke Test pipeline was executed successfully on the feature branch.

Validation results:

| Validation | Result |
|---|---|
| Azure service connection authentication | Passed |
| Azure subscription verification | Passed |
| Terraform OIDC configuration | Passed |
| Terraform installation | Passed |
| Remote backend initialization | Passed |
| Terraform validation | Passed |

The pipeline completed successfully without requiring deployed Azure infrastructure.

### 3. PR Validation Pipeline

The PR Validation pipeline was executed successfully.

Validation results:

| Validation | Result |
|---|---|
| Terraform formatting check | Passed |
| Terraform initialization | Passed |
| Terraform validation | Passed |
| Terraform plan generation | Passed |

The PR validation completed successfully, allowing the project changes to proceed through the pull-request workflow.

### 4. Deployment Pipeline

The Deployment pipeline generated and validated the Terraform plan successfully.

The plan identified four resources to be created.

| Resource | Terraform Action |
|---|---|
| Resource Group | Create |
| Cosmos DB Account | Create |
| NoSQL Database | Create |
| NoSQL Container | Create |

Plan summary:

```text
Plan: 4 to add, 0 to change, 0 to destroy.
```

The planned infrastructure included:

- Resource Group: `rg-cosmosdb-dev`
- Cosmos DB Account: `cosmos-ecom-dev-xxx26`
- Azure Region: `centralindia`
- NoSQL Database: `EcommerceDB`
- NoSQL Container: `Products`
- Partition Key Path: `/category`

The plan reported no unexpected resource deletions or replacements.

### 5. Terraform Plan Artifact Publication

The deployment pipeline successfully published the Terraform plan artifact.

Artifact details:

| Setting | Result |
|---|---|
| Artifact Name | `terraform-plan` |
| Build ID | `147` |
| Files Processed | 4 |
| Artifact Upload | Successful |

The artifact was associated with the deployment build.

The deployment Apply stage used the published plan artifact after the required approval.

### 6. Terraform Deployment Result

The infrastructure deployment completed successfully through Azure DevOps.

The following resources were created in Azure:

1. Azure Resource Group.
2. Azure Cosmos DB account.
3. Cosmos DB NoSQL database.
4. Cosmos DB NoSQL container.

No local Terraform infrastructure apply was performed.

Infrastructure creation was managed through the Azure DevOps Deployment pipeline.

---

## Azure Cosmos DB Functional Testing

After successful infrastructure deployment, Cosmos DB functionality was verified manually through Azure Portal Data Explorer.

This testing validates actual NoSQL data operations rather than only confirming that Terraform successfully created the infrastructure.

### 1. Open the Cosmos DB Account

1. Sign in to Azure Portal.
2. Open Resource Groups.
3. Select `rg-cosmosdb-dev`.
4. Open the Cosmos DB account `cosmos-ecom-dev-yjb26`.
5. Select Data Explorer from the left navigation menu.

### 2. Verify the Database and Container

In Data Explorer, expand the following hierarchy:

```text
cosmos-ecom-dev-xxx26
    |
    └── EcommerceDB
          |
          └── Products
                |
                └── Items
```

Verify that:

- The `EcommerceDB` database is available.
- The `Products` container is available.
- The Items section can be opened.

### 3. Verify the Partition Key

The container partition key was verified through the Azure Portal.

Steps:

1. Open the Cosmos DB account.
2. Navigate to Data Explorer.
3. Expand `EcommerceDB`.
4. Select the `Products` container.
5. Open the container Settings.
6. Locate the Partition key configuration.

Expected configuration:

```text
/category
```

The Terraform configuration uses:

```hcl
partition_key_paths   = [var.partition_key_path]
partition_key_version = 2
```

The default value of `partition_key_path` is `/category`.

The partition key is configured at the container level.

Every inserted document must contain the `category` property because the container uses `/category` as its partition key path.

### 4. Insert the First Product Document

In Data Explorer:

1. Expand the `Products` container.
2. Select Items.
3. Select New Item.
4. Replace the editor content with the following JSON document.
5. Select Save.

Sample document:

```json
{
  "id": "product-001",
  "name": "Wireless Mouse",
  "category": "Electronics",
  "price": 799,
  "brand": "Logitech",
  "inStock": true
}
```

Expected result:

The document is successfully saved in the `Products` container.

### 5. Insert the Second Product Document

Repeat the New Item operation with the following JSON document:

```json
{
  "id": "product-002",
  "name": "Mechanical Keyboard",
  "category": "Electronics",
  "price": 2499,
  "brand": "Keychron",
  "inStock": true
}
```

Expected result:

The second product document is successfully saved.

The container now contains two sample product documents.

### 6. Retrieve All Product Documents

Open the SQL Query editor under the `Products` container.

Execute:

```sql
SELECT * FROM c
```

Expected result:

Both inserted product documents should be returned.

| Document ID | Product Name | Category | Price |
|---|---|---|---:|
| product-001 | Wireless Mouse | Electronics | 799 |
| product-002 | Mechanical Keyboard | Electronics | 2499 |

This verifies that documents can be retrieved from the NoSQL container.

### 7. Execute a Filtered Query

Execute the following query:

```sql
SELECT *
FROM c
WHERE c.category = "Electronics"
```

Expected result:

Both product documents should be returned because both have the category `Electronics`.

This validates filtering using a document property.

### 8. Retrieve an Individual Product

Execute:

```sql
SELECT c.id, c.name, c.price, c.category
FROM c
WHERE c.id = "product-001"
```

Expected result:

```json
[
  {
    "id": "product-001",
    "name": "Wireless Mouse",
    "price": 799,
    "category": "Electronics"
  }
]
```

This verifies that an individual product can be retrieved using its document ID.

### Functional Testing Summary

The following functional checks were completed successfully:

| Test | Expected Result | Result |
|---|---|---|
| Open Cosmos DB account | Account accessible | Passed |
| Open `EcommerceDB` | Database visible | Passed |
| Open `Products` container | Container visible | Passed |
| Verify partition key | `/category` | Passed |
| Insert `product-001` | Document saved | Passed |
| Insert `product-002` | Document saved | Passed |
| Execute `SELECT * FROM c` | Both documents returned | Passed |
| Execute category filter | Matching documents returned | Passed |
| Retrieve `product-001` | Correct document returned | Passed |

All planned manual Cosmos DB functionality checks were completed successfully.

**Important distinction:**

The Terraform pipelines validate and deploy infrastructure.

The Data Explorer tests validate actual NoSQL database functionality.

The Data Explorer operations are manual project validation activities and are not part of the Terraform Smoke Test pipeline.

---

## Security and Governance

The project incorporates the following safeguards:

- OIDC-based authentication instead of storing Azure client secrets in pipeline YAML.
- Azure DevOps service connection for authenticated Azure access.
- Azure Blob Storage remote Terraform state.
- Separate state file for the modular Cosmos DB project.
- Committed Terraform provider lock file.
- Git exclusion of Terraform state files.
- Git exclusion of local variable files such as `terraform.tfvars`.
- Git exclusion of Terraform plan files and local working directories.
- Deployment restricted to the primary branch.
- Approval requirements before infrastructure application.
- Saved Terraform plan artifacts to ensure the approved plan is the one executed.
- Explicit confirmation and approval requirements for infrastructure destruction.

### Important Security Considerations

The Cosmos DB account uses public network access for this learning project.

No private endpoint or virtual network integration is configured.

The account endpoint is exposed through Terraform outputs, but the Cosmos DB account keys and other sensitive credentials must not be committed to Git or exposed in pipeline logs.

Terraform remote state must be protected because it can contain sensitive infrastructure information.

---

## Execution Workflow

The intended project delivery workflow is:

### Phase 1: Development and Validation

1. Create or use the feature branch `feature/azure-cosmosdb`.
2. Develop Terraform modules and environment configuration.
3. Run local Terraform formatting and validation.
4. Execute the Smoke Test pipeline.
5. Execute the PR Validation pipeline.

### Phase 2: Pull Request and Deployment

6. Create a pull request targeting `main`.
7. Complete the required PR checks.
8. Merge the approved changes into `main`.
9. Execute the Deployment pipeline.
10. Review the generated Terraform plan.
11. Publish the Terraform plan artifact.
12. Obtain the required environment approval.
13. Apply the exact approved Terraform plan.

### Phase 3: Functional Verification

14. Open the Cosmos DB account through Azure Portal.
15. Verify the `EcommerceDB` database.
16. Verify the `Products` container.
17. Verify the `/category` partition key.
18. Insert sample JSON product documents.
19. Execute SQL queries.
20. Verify document retrieval.

### Phase 4: Cleanup

21. When the infrastructure is no longer required, execute the Cleanup pipeline.
22. Set `confirmDestroy` to `true`.
23. Review the Terraform destroy plan.
24. Obtain the required cleanup approval.
25. Execute the approved destroy plan.

The shared Terraform backend infrastructure is retained and must not be destroyed as part of this project's cleanup.

---

## Cost Management and Cleanup

Azure Cosmos DB serverless accounts can incur charges based on actual usage.

The project uses serverless capacity mode to avoid configuring provisioned throughput.

However, serverless does not mean that the account is completely free.

Charges may apply while the account and other resources remain deployed.

For a temporary learning environment:

- Avoid leaving unused infrastructure deployed.
- Review Cosmos DB usage and billing in Azure Cost Management.
- Use the Cleanup pipeline when the project is no longer required.
- Verify that only the intended project resources are removed.
- Preserve the shared Terraform remote state backend.

Cleanup must always be performed through the protected Azure DevOps Cleanup pipeline.

No manual deletion of the shared Terraform backend is required or permitted.

---

## Learning Objectives

This project demonstrates practical experience with:

### Azure Cosmos DB

- Creating Azure Cosmos DB accounts using Terraform.
- Understanding the Azure Cosmos DB for NoSQL API.
- Creating NoSQL databases and containers.
- Configuring partition keys.
- Understanding partition key paths and versions.
- Understanding serverless capacity mode.
- Working with Cosmos DB consistency levels.
- Inserting JSON documents.
- Retrieving NoSQL documents.
- Executing SQL queries against Cosmos DB containers.

### Terraform

- Writing reusable Terraform modules.
- Separating root and child modules.
- Managing Terraform variables and outputs.
- Managing remote Terraform state.
- Managing provider versions with dependency lock files.
- Initializing and validating Terraform configurations.
- Generating and reviewing Terraform plans.
- Applying an approved Terraform plan artifact.
- Managing infrastructure through a controlled pipeline workflow.

### Azure DevOps

- Configuring Azure service connections.
- Using OIDC authentication.
- Managing Azure DevOps variable groups.
- Creating YAML pipelines.
- Separating Smoke Test, PR Validation, Deployment and Cleanup responsibilities.
- Publishing and downloading pipeline artifacts.
- Configuring approval environments.
- Implementing protected infrastructure deployment.
- Managing controlled Terraform cleanup.

### Functional Testing

- Navigating Azure Portal Data Explorer.
- Verifying database and container configuration.
- Verifying partition key settings.
- Inserting JSON documents.
- Executing SQL queries.
- Retrieving and validating individual documents.

---

## Project Completion Summary

| Area | Completion |
|---|---|
| Terraform Resource Group Module | Completed |
| Terraform Cosmos DB Module | Completed |
| Development Environment Configuration | Completed |
| Remote Terraform Backend | Configured |
| Terraform Local Validation | Passed |
| Smoke Test Pipeline | Passed |
| PR Validation Pipeline | Passed |
| Deployment Plan Generation | Passed |
| Terraform Plan Artifact Publication | Passed |
| Infrastructure Deployment | Completed |
| Cosmos DB Account Verification | Passed |
| NoSQL Database Verification | Passed |
| NoSQL Container Verification | Passed |
| Partition Key Verification | Passed |
| JSON Document Insertion | Passed |
| SQL Query and Retrieval | Passed |
| Cleanup Pipeline | Available for controlled cleanup |

---

## Conclusion

This project demonstrates a modular and controlled approach to provisioning Azure Cosmos DB infrastructure using Terraform and Azure DevOps.

The implementation provisions:

- An Azure Resource Group.
- An Azure Cosmos DB account using the native NoSQL API.
- A NoSQL database named `EcommerceDB`.
- A NoSQL container named `Products`.

The project goes beyond infrastructure provisioning by validating actual Cosmos DB functionality through Azure Portal Data Explorer.

Two sample product documents were inserted successfully, and SQL queries were executed to retrieve all documents, filter documents by category, and retrieve an individual product.

The project also demonstrates a controlled Terraform delivery workflow using OIDC authentication, remote state management, Terraform plan artifacts, approval-based deployment, and protected cleanup.

By keeping the architecture focused on Cosmos DB creation and basic NoSQL operations, the project provides practical experience with Azure's managed NoSQL database service without introducing unnecessary application or integration complexity.
