# Modular Azure SQL Database Creation

## 1. Overview

This project provisions an Azure SQL Database environment using modular Terraform and Azure DevOps pipelines.

The infrastructure consists of an Azure Resource Group, Azure SQL Logical Server, Azure SQL Database, and a SQL Server firewall rule.

Terraform modules provide reusable infrastructure components, while Azure DevOps automates infrastructure validation, deployment planning, approval-based deployment, and resource cleanup.

Azure Data Studio can be used to connect to the database and execute SQL operations, including table creation, data insertion, data retrieval, data modification, and data deletion.

### Objectives

- Provision an Azure SQL Logical Server.
- Create an Azure SQL Database using the Basic DTU service tier.
- Configure SQL Server firewall access.
- Restrict database connectivity to a specified client public IPv4 address.
- Manage infrastructure through reusable Terraform modules.
- Automate infrastructure operations using Azure DevOps.
- Connect to Azure SQL using Azure Data Studio.
- Perform SQL CRUD operations and database verification queries.
- Manage Terraform state using an Azure Storage Account backend.

---

## 2. Architecture

The solution uses a modular Terraform architecture with Azure DevOps-based infrastructure automation.

```text
                         Azure DevOps
                              |
                       Azure Repos / Git
                              |
                        Feature Branch
                              |
                        Pull Request
                              |
                       PR Validation
                              |
                         Main Branch
                              |
                     Deployment Pipeline
                              |
                       Terraform Plan
                              |
                      Manual Approval
                              |
                       Terraform Apply
                              |
                      Microsoft Azure
                              |
                       Resource Group
                              |
                       Azure SQL Server
                         /          \
                        /            \
               SQL Database      Firewall Rule
                   Basic          Client Public IP
                        |
                        |
                 Azure Data Studio
                        |
                    SQL Queries
                        |
                    CRUD Testing
```

### Azure Resources

| Resource | Configuration |
|---|---|
| Resource Group | `rg-azure-sql-dev` |
| Region | Central India |
| SQL Logical Server | `sql-azure-sql-dev` |
| SQL Database | `sqldb-azure-sql-dev` |
| Database Service Tier | Basic |
| Purchasing Model | DTU |
| Database Performance | 5 DTUs |
| SQL Server Version | 12.0 |
| Authentication | SQL Server Authentication |
| Firewall Rule | `allow-client-ip` |
| Firewall Access | Configured client public IPv4 address |

**Note:** Azure SQL Logical Server names must be globally unique. An alternative name can be used if the proposed name is unavailable.

---

## 3. Repository Structure

```text
Modular_Azure_SQL_Database_Creation/
│
├── .gitignore
├── README.md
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
│   │
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── sql-database/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── firewall/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── pipelines/
    ├── terraform-smoke-test.yml
    ├── terraform-pr-validation.yml
    ├── terraform-deployment.yml
    └── terraform-cleanup.yml
```

---

## 4. Terraform Modules

The infrastructure is separated into three reusable modules.

### 4.1 Resource Group Module

**Location:** `modules/resource-group/`

Creates and manages the Azure Resource Group.

Responsibilities:

- Create an Azure Resource Group.
- Configure the Azure region.
- Apply environment and project tags.
- Expose Resource Group name and location.

### 4.2 SQL Database Module

**Location:** `modules/sql-database/`

Creates the Azure SQL Logical Server and Azure SQL Database.

Responsibilities:

- Create the SQL Logical Server.
- Configure SQL administrator credentials.
- Create the Azure SQL Database.
- Configure the Basic DTU service tier.
- Expose SQL Server and database information.

Terraform resources:

- `azurerm_mssql_server`
- `azurerm_mssql_database`

The database service tier is configured using:

```hcl
resource "azurerm_mssql_database" "this" {
  name      = var.database_name
  server_id = azurerm_mssql_server.this.id

  sku_name = "Basic"

  tags = var.tags
}
```

### 4.3 Firewall Module

**Location:** `modules/firewall/`

Manages SQL Server firewall rules independently of the SQL Database module.

Responsibilities:

- Create SQL Server firewall rules.
- Allow connectivity from a configured client public IPv4 address.
- Restrict access to the specified IP address.
- Expose firewall rule details.

Terraform resource:

- `azurerm_mssql_firewall_rule`

The module receives the SQL Server resource ID from the SQL Database module.

The start and end IP addresses are configured with the same value to restrict access to one client public IPv4 address.

The broad Azure-services firewall exception is not enabled.

---

## 5. Terraform Configuration

### 5.1 Terraform and Provider Versions

| Component | Version |
|---|---|
| Required Terraform version | `>= 1.5.0` |
| AzureRM provider constraint | `~> 4.0` |
| Locked AzureRM provider version | `4.81.0` |
| Azure DevOps Terraform version | `1.17.2` |

The `.terraform.lock.hcl` file is maintained in source control to ensure consistent provider versions.

### 5.2 Provider Configuration

The AzureRM provider uses the subscription ID supplied through Terraform variables.

```hcl
provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}
```

### 5.3 Remote Backend

Terraform state is stored in an existing Azure Storage Account.

| Setting | Value |
|---|---|
| Resource Group | `rg-terraform-state-dev` |
| Storage Account | `xxxstorageaccount` |
| Container | `tfstate` |
| State File | `modular-azure-sql-database-creation-dev.tfstate` |
| Authentication | OIDC |
| Storage Authentication | Azure AD |

Backend configuration:

```hcl
backend "azurerm" {
  resource_group_name  = "rg-terraform-state-dev"
  storage_account_name = "xxxstorageaccount"
  container_name       = "tfstate"
  key                  = "modular-azure-sql-database-creation-dev.tfstate"

  use_oidc         = true
  use_azuread_auth = true
}
```

The backend infrastructure is managed separately from the application infrastructure.

The Terraform cleanup pipeline must preserve the shared backend Resource Group, Storage Account, and container.

---

## 6. Terraform Variables

The root Terraform configuration uses the following variables.

| Variable | Description |
|---|---|
| `subscription_id` | Azure subscription ID |
| `location` | Azure deployment region |
| `environment` | Deployment environment |
| `project_name` | Project identifier |
| `sql_admin_username` | SQL Server administrator username |
| `sql_admin_password` | SQL Server administrator password |
| `sql_client_ip` | Public IPv4 address allowed by the firewall |

### Variable Management

The environment-specific defaults are defined in `variables.tf`.

The Azure subscription ID is supplied through the Azure DevOps variable group.

A local `terraform.tfvars` file can override defaults when required.

Example:

```hcl
subscription_id    = "YOUR_SUBSCRIPTION_ID"
location           = "centralindia"
environment        = "dev"
project_name       = "modular-azure-sql"

sql_admin_username = "YOUR_ADMIN_USERNAME"
sql_admin_password = "YOUR_STRONG_PASSWORD"

sql_client_ip      = "YOUR_PUBLIC_IPV4_ADDRESS"
```

The actual `terraform.tfvars` file must not be committed to source control.

### Sensitive Variables

The SQL administrator password is marked as sensitive in Terraform.

The `sensitive` attribute redacts the value from normal Terraform CLI output but does not encrypt it in Terraform state.

Security considerations:

- Exclude `terraform.tfvars` from Git.
- Protect the remote Terraform state.
- Do not expose credentials in pipeline logs.
- Avoid storing actual passwords in source-controlled variable defaults.
- Use a dedicated secret-management solution for production deployments.

---

## 7. Azure DevOps Configuration

Azure DevOps pipelines automate Terraform infrastructure operations.

### Azure DevOps Components

| Component | Configuration |
|---|---|
| Service Connection | `sc-terraform-azure-dev` |
| Variable Group | `vg-azure-sql-dev` |
| Authentication | Workload Identity Federation / OIDC |
| Terraform Version | `1.17.2` |
| Deployment Environment | `terraform-azure-sql-dev` |
| Cleanup Environment | `terraform-azure-sql-cleanup` |

The `vg-azure-sql-dev` variable group contains the Azure subscription ID.

The remaining Terraform variables use defaults defined in `variables.tf`, unless overridden.

### OIDC Authentication

The Azure DevOps pipelines use workload identity federation to authenticate to Azure.

Example environment configuration:

```bash
export ARM_USE_OIDC=true
export ARM_USE_AZUREAD=true
export ARM_USE_CLI=false
export ARM_CLIENT_ID="$servicePrincipalId"
export ARM_TENANT_ID="$tenantId"
export ARM_SUBSCRIPTION_ID="$(subscription_id)"
export ARM_OIDC_TOKEN="$idToken"
export ARM_OIDC_AZURE_SERVICE_CONNECTION_ID="$AZURESUBSCRIPTION_SERVICE_CONNECTION_ID"
```

This authentication approach avoids storing a client secret for Azure service connection authentication.

---

## 8. Azure DevOps Pipelines

The project contains four pipelines.

### 8.1 Terraform Smoke Test

**File:** `pipelines/terraform-smoke-test.yml`

Purpose:

- Validate the Azure DevOps service connection.
- Authenticate to Azure using OIDC.
- Verify Azure subscription access.
- Install the required Terraform version.
- Initialize Terraform.
- Validate Terraform configuration.

The smoke test does not create or modify Azure infrastructure.

### 8.2 Terraform PR Validation

**File:** `pipelines/terraform-pr-validation.yml`

Purpose:

- Validate Terraform formatting.
- Initialize Terraform.
- Validate Terraform configuration.
- Execute Terraform planning checks.
- Identify configuration errors before merging changes.

This pipeline is used for Pull Request validation.

### 8.3 Terraform Deployment

**File:** `pipelines/terraform-deployment.yml`

Purpose:

- Execute infrastructure deployment from the main branch.
- Initialize Terraform using the remote backend.
- Generate a Terraform execution plan.
- Publish the Terraform plan artifact.
- Review proposed infrastructure changes.
- Require approval before deployment.
- Apply the approved saved Terraform plan.

The deployment environment is:

`terraform-azure-sql-dev`

The saved plan ensures that the reviewed Terraform execution plan is the one applied.

### 8.4 Terraform Cleanup

**File:** `pipelines/terraform-cleanup.yml`

Purpose:

- Generate a Terraform destroy plan.
- Require explicit cleanup confirmation.
- Publish the destroy plan artifact.
- Require approval before destruction.
- Apply the approved destroy plan.

The cleanup pipeline requires:

```text
confirmDestroy=true
```

The pipeline uses the separate environment:

`terraform-azure-sql-cleanup`

Only infrastructure managed by this Terraform project should be destroyed.

The shared Terraform backend must remain untouched.

---

## 9. Infrastructure Deployment

The infrastructure deployment process follows this workflow:

1. Create a feature branch.
2. Implement Terraform configuration changes.
3. Run the infrastructure smoke test.
4. Push changes to Azure Repos.
5. Create a Pull Request.
6. Execute PR validation.
7. Review and merge the Pull Request into `main`.
8. Run the Terraform deployment pipeline.
9. Review the Terraform execution plan.
10. Approve the deployment.
11. Apply the saved Terraform plan.
12. Verify the infrastructure in Azure Portal.

### Expected Terraform Plan

For an initial deployment, the expected infrastructure consists of four resources:

| Resource | Terraform Resource |
|---|---|
| Resource Group | `azurerm_resource_group` |
| SQL Logical Server | `azurerm_mssql_server` |
| SQL Database | `azurerm_mssql_database` |
| SQL Firewall Rule | `azurerm_mssql_firewall_rule` |

Expected initial plan:

```text
Plan: 4 to add, 0 to change, 0 to destroy.
```

The exact plan can vary if the configuration or existing Terraform state changes.

---

## 10. Azure Resource Verification

The following configuration can be verified in Azure Portal.

### 10.1 Resource Group

Resource Group:

`rg-azure-sql-dev`

Verify:

- Resource Group name.
- Azure region.
- Project and environment tags.
- Presence of the expected SQL resources.

### 10.2 SQL Logical Server

SQL Server:

`sql-azure-sql-dev`

Verify:

- SQL Server name.
- Region.
- SQL Server version.
- Administrator configuration.
- Public network access.
- Networking and firewall settings.

### 10.3 SQL Database

Database:

`sqldb-azure-sql-dev`

Verify:

- Database name.
- Database status.
- Service tier: Basic.
- Purchasing model: DTU.
- Performance level: 5 DTUs.

### 10.4 SQL Server Firewall

Firewall rule:

`allow-client-ip`

Verify:

- Firewall rule name.
- Starting IP address.
- Ending IP address.
- Both IP addresses match the configured client public IPv4 address.

The broad **Allow Azure services and resources to access this server** setting should remain disabled when only client-specific public IP access is required.

---

## 11. Azure Data Studio Connectivity

Azure Data Studio can be used to connect to the Azure SQL Database and execute SQL queries.

### Connection Configuration

| Setting | Value |
|---|---|
| Server | SQL Server FQDN |
| Authentication | SQL Login |
| User name | SQL administrator username |
| Password | SQL administrator password |
| Database | `sqldb-azure-sql-dev` |
| Encryption | Mandatory |

Example server FQDN:

```text
sql-azure-sql-dev.database.windows.net
```

The actual FQDN can be retrieved from the Terraform output `sql_server_fqdn`.

### Connection Troubleshooting

If the connection fails, verify:

1. The SQL Logical Server and database are available.
2. The SQL administrator credentials are correct.
3. Public network access is enabled.
4. The client public IPv4 address matches the firewall rule.
5. The database name is correct.
6. Encryption is enabled in the client connection configuration.

If the client's public IP changes, update `sql_client_ip` and run the Terraform deployment pipeline to update the firewall rule.

---

## 12. Database Functional Testing

The following exercises demonstrate SQL CRUD operations using Azure Data Studio.

All queries should be executed against:

` sqldb-azure-sql-dev `

### 12.1 CREATE – Create a Products Table

Create a sample table:

```sql
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    StockQuantity INT
);
```

Column descriptions:

| Column | Data Type | Description |
|---|---|---|
| ProductID | INT | Automatically generated primary key |
| ProductName | VARCHAR(100) | Product name |
| Category | VARCHAR(50) | Product category |
| Price | DECIMAL(10,2) | Product price |
| StockQuantity | INT | Available stock quantity |

Expected result: The `Products` table is created successfully.

### 12.2 INSERT – Insert Sample Products

Insert five sample products:

```sql
INSERT INTO Products (ProductName, Category, Price, StockQuantity)
VALUES
    ('Laptop', 'Electronics', 65000.00, 10),
    ('Wireless Mouse', 'Accessories', 799.00, 50),
    ('Mechanical Keyboard', 'Accessories', 2499.00, 25),
    ('Monitor', 'Electronics', 12000.00, 15),
    ('Office Chair', 'Furniture', 8500.00, 8);
```

Expected result: Five rows inserted.

Initial sample data:

| ProductID | ProductName | Category | Price | StockQuantity |
|---|---|---|---:|---:|
| 1 | Laptop | Electronics | 65000.00 | 10 |
| 2 | Wireless Mouse | Accessories | 799.00 | 50 |
| 3 | Mechanical Keyboard | Accessories | 2499.00 | 25 |
| 4 | Monitor | Electronics | 12000.00 | 15 |
| 5 | Office Chair | Furniture | 8500.00 | 8 |

### 12.3 SELECT – Retrieve All Records

```sql
SELECT * FROM Products;
```

Expected result: All five product records are returned.

### 12.4 SELECT – Filter Records

Retrieve products belonging to the Electronics category:

```sql
SELECT ProductName, Price
FROM Products
WHERE Category = 'Electronics';
```

Expected result:

| ProductName | Price |
|---|---:|
| Laptop | 65000.00 |
| Monitor | 12000.00 |

This query demonstrates filtering using the `WHERE` clause.

### 12.5 UPDATE – Modify an Existing Record

Update the Wireless Mouse price and stock quantity:

```sql
UPDATE Products
SET
    Price = 899.00,
    StockQuantity = 45
WHERE ProductName = 'Wireless Mouse';
```

Expected result: One row is updated.

Verify the updated record:

```sql
SELECT *
FROM Products
WHERE ProductName = 'Wireless Mouse';
```

Expected values:

| ProductName | Price | StockQuantity |
|---|---:|---:|
| Wireless Mouse | 899.00 | 45 |

This query demonstrates updating existing database records.

### 12.6 DELETE – Remove an Existing Record

Delete the Office Chair product:

```sql
DELETE FROM Products
WHERE ProductName = 'Office Chair';
```

Expected result: One row is deleted.

Verify the remaining records:

```sql
SELECT *
FROM Products;
```

Expected result: Four product records remain.

### 12.7 CRUD Testing Summary

| Operation | SQL Command | Expected Result |
|---|---|---|
| Create | `CREATE TABLE` | Products table created |
| Insert | `INSERT INTO` | Five records inserted |
| Read | `SELECT` | Records retrieved |
| Filter | `SELECT ... WHERE` | Electronics products retrieved |
| Update | `UPDATE` | Wireless Mouse modified |
| Delete | `DELETE` | Office Chair removed |

---

## 13. Additional Database Verification

### 13.1 Verify Total Product Count

```sql
SELECT COUNT(*) AS TotalProducts
FROM Products;
```

Expected result:

| TotalProducts |
|---:|
| 4 |

### 13.2 Calculate Total Inventory Value

```sql
SELECT
    SUM(Price * StockQuantity) AS TotalInventoryValue
FROM Products;
```

The query calculates total inventory value by multiplying each product's price by its stock quantity and summing the results.

Expected result after the preceding CRUD operations:

| TotalInventoryValue |
|---:|
| 932930.00 |

### 13.3 Verify Product Count by Category

```sql
SELECT
    Category,
    COUNT(*) AS ProductCount
FROM Products
GROUP BY Category;
```

Expected result:

| Category | ProductCount |
|---|---:|
| Accessories | 2 |
| Electronics | 2 |

This query demonstrates grouping and aggregation using `GROUP BY` and `COUNT()`.

### 13.4 Inspect Table Metadata

```sql
EXEC sp_help 'Products';
```

This command retrieves metadata about the table, including:

- Column names.
- Data types.
- Column lengths.
- Nullability.
- Identity information.
- Indexes and constraints.

### 13.5 Database Verification Summary

| Test | Purpose |
|---|---|
| `COUNT()` | Verify the number of remaining records |
| `SUM()` | Calculate total inventory value |
| `GROUP BY` | Group records by product category |
| `sp_help` | Inspect table structure and metadata |

---

## 14. Terraform Outputs

The root Terraform configuration exposes the following outputs:

| Output | Description |
|---|---|
| `resource_group_name` | Azure Resource Group name |
| `sql_server_name` | SQL Logical Server name |
| `sql_server_fqdn` | SQL Server FQDN |
| `sql_database_name` | SQL Database name |
| `sql_firewall_rule_name` | Firewall rule name |
| `sql_firewall_start_ip` | Allowed starting IP address |
| `sql_firewall_end_ip` | Allowed ending IP address |

Retrieve all outputs:

```powershell
terraform output
```

Retrieve an individual output:

```powershell
terraform output sql_server_fqdn
```

Run these commands from the Terraform environment directory after initializing the backend.

---

## 15. Security Considerations

The project uses the following security practices:

- Azure DevOps authenticates to Azure using OIDC.
- No client secret is stored in the repository for service connection authentication.
- SQL administrator credentials are not stored in the Azure DevOps variable group.
- Terraform variable files are excluded from Git.
- SQL Server firewall access is restricted to the configured client IP.
- The broad Azure-services firewall exception is disabled.
- Terraform state is stored remotely.
- Destructive infrastructure changes require approval.
- Shared Terraform backend resources are managed separately.

For production environments, consider:

- Azure Key Vault for secret management.
- Microsoft Entra authentication.
- Managed identities for workload authentication.
- Private Endpoints and Private DNS.
- Restrictive network connectivity.
- Database auditing and monitoring.
- Appropriate backup and disaster recovery policies.

These capabilities are outside the scope of this project.

---

## 16. Cost Management

The Azure SQL Database uses the Basic DTU service tier.

Basic is intended for lightweight workloads and learning exercises.

Azure SQL Database is a billable Azure service. Costs depend on the selected service tier, region, and applicable pricing.

Cost-management recommendations:

- Deploy infrastructure only when required.
- Use an appropriate database service tier.
- Avoid leaving unused resources deployed.
- Remove project infrastructure when it is no longer required.

---

## 17. Infrastructure Cleanup

The Terraform cleanup pipeline removes infrastructure managed by this project.

### Cleanup Procedure

1. Open the Terraform cleanup pipeline in Azure DevOps.
2. Select the `main` branch.
3. Set `confirmDestroy=true`.
4. Generate the Terraform destroy plan.
5. Review the resources proposed for deletion.
6. Obtain the required approval.
7. Apply the approved destroy plan.
8. Verify that the project-managed resources have been removed.

### Resources Removed

- Azure Resource Group.
- Azure SQL Logical Server.
- Azure SQL Database.
- SQL Server Firewall Rule.

Destroying the SQL Database also deletes its tables and data. Back up any required data before cleanup.

### Shared Backend Resources

The cleanup pipeline must preserve the shared Terraform backend infrastructure:

| Resource | Name |
|---|---|
| Resource Group | `rg-terraform-state-dev` |
| Storage Account | `xxxstorageaccount` |
| Container | `tfstate` |

These resources are managed separately and must not be included in this project's destruction scope.

---

## 18. Project Scope

### Included

- Azure Resource Group.
- Azure SQL Logical Server.
- Azure SQL Database.
- Basic DTU service tier.
- SQL Server Firewall Rule.
- Modular Terraform implementation.
- Terraform remote state.
- Azure DevOps infrastructure pipelines.
- OIDC-based Azure authentication.
- Azure Data Studio connectivity.
- SQL CRUD operations.
- Database aggregation and metadata queries.
- Approval-based infrastructure deployment and cleanup.

### Excluded

- Azure App Service.
- Application development or integration.
- Azure Kubernetes Service.
- Private Endpoint or Private DNS.
- Elastic Pools.
- Failover Groups.
- Azure Firewall appliances.
- Additional application infrastructure.
- Production-grade database high availability or disaster recovery.

The project focuses on Azure SQL Database provisioning, modular Terraform implementation, firewall configuration, database connectivity, SQL data manipulation, and Azure DevOps infrastructure automation.