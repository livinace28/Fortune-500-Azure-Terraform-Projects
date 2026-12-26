# Azure AKS Creation – Modular Terraform & C# To-Do Application

## 1. Project Overview

This project provisions Azure Kubernetes Service (AKS) infrastructure using modular Terraform and deploys a containerized ASP.NET Core C# To-Do application to the cluster.

The application exposes RESTful APIs to create, retrieve, update, and delete To-Do items. Azure Table Storage provides persistent application data storage.

The solution demonstrates an end-to-end cloud-native application deployment on Microsoft Azure, covering infrastructure as code, containerization, Kubernetes orchestration, identity federation, secure Azure service access, and CI/CD automation.

Infrastructure provisioning and application deployment are managed through separate Azure DevOps pipelines with independent triggers, approvals, and cleanup procedures.

The application uses Microsoft Entra Workload Identity to authenticate to Azure Table Storage. It does not require storage account access keys or connection strings in the application.

The project uses a deliberately simple architecture to focus on the essential Azure, Terraform, Docker, Kubernetes, identity, and DevOps concepts.

## 2. Project Objectives

- Provision Azure infrastructure using reusable Terraform modules.
- Deploy an Azure Kubernetes Service cluster.
- Configure Azure Container Registry for application images.
- Provision an Azure Storage Account and Azure Table Storage.
- Implement a C# ASP.NET Core To-Do Web API.
- Implement Create, Read, Update, and Delete (CRUD) operations.
- Persist application data in Azure Table Storage.
- Containerize the application using Docker.
- Deploy the application to AKS using Kubernetes YAML manifests.
- Expose the application through a Kubernetes LoadBalancer Service.
- Configure Microsoft Entra Workload Identity for secure application access to Azure Storage.
- Use a User-Assigned Managed Identity and Federated Identity Credential.
- Configure Azure RBAC permissions for infrastructure provisioning, Kubernetes administration, and application data access.
- Automate Terraform validation, infrastructure deployment, and cleanup using Azure DevOps.
- Maintain an independent application deployment and cleanup workflow.
- Verify the deployed application using its health endpoint, Postman, Kubernetes commands, and Azure Portal Storage Browser.

## 3. Solution Architecture

### 3.1 Infrastructure components

The Terraform configuration provisions the following Azure resources:

- Azure Resource Group
- Azure Virtual Network
- AKS subnet
- Azure Kubernetes Service
- Azure Container Registry
- Azure Storage Account
- Azure Table Storage table
- User-Assigned Managed Identity
- Federated Identity Credential
- Azure RBAC role assignments

### 3.2 Application components

- ASP.NET Core Web API
- C# To-Do application
- Azure.Data.Tables SDK
- Azure.Identity SDK
- Docker container image
- Kubernetes ServiceAccount
- Kubernetes Deployment
- Kubernetes LoadBalancer Service
- Azure Table Storage integration

### 3.3 Application request flow

The application request flow is:

```text
User / Browser / Postman
          |
          v
Azure Public LoadBalancer
          |
          v
Kubernetes Service
          |
          v
AKS Application Pod
          |
          v
ASP.NET Core To-Do API
          |
          v
Azure.Data.Tables SDK
          |
          v
Microsoft Entra Workload Identity
          |
          v
User-Assigned Managed Identity
          |
          v
Azure Table Storage
```

The application receives HTTP requests through the public LoadBalancer endpoint.

The Kubernetes Service forwards requests to the application Pod. The ASP.NET Core application processes the request and uses Azure Table Storage to persist or retrieve To-Do items.

For Azure Storage access, the application uses Microsoft Entra Workload Identity. The AKS OIDC issuer and Federated Identity Credential establish trust between the Kubernetes ServiceAccount and the User-Assigned Managed Identity.

Azure RBAC authorizes the managed identity to perform the required Table Storage data operations.

### 3.4 Separation of responsibilities

The project separates three responsibilities:

| Component | Responsibility |
|---|---|
| Terraform | Provisions and manages Azure infrastructure |
| Application deployment pipeline | Builds, publishes, and deploys the C# application |
| Application runtime identity | Authenticates the application to Azure Table Storage |

The Azure DevOps service principal is used for deployment operations. It is not the identity used by the running application to access Table Storage.

## 4. Repository Structure

The repository is organized into Terraform environments, reusable modules, application source code, Kubernetes manifests, and Azure DevOps pipeline definitions.

```text
Modular_Azure_AKS_Creation/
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
├── modules/
│   ├── resource-group/
│   ├── networking/
│   ├── aks/
│   ├── acr/
│   ├── storage-account/
│   ├── storage-table/
│   └── managed-identity/
│
├── application/
│   └── TodoApp/
│       ├── Models/
│       ├── Services/
│       ├── Program.cs
│       ├── appsettings.json
│       ├── TodoApp.csproj
│       └── Dockerfile
│
├── kubernetes/
│   ├── service-account.yaml
│   ├── deployment.yaml
│   └── service.yaml
│
├── pipelines/
│   ├── terraform-pr-validation.yml
│   ├── terraform-deployment.yml
│   ├── terraform-smoke-test.yml
│   ├── terraform-cleanup.yml
│   ├── application-deployment.yml
│   └── application-cleanup.yml
│
├── .gitignore
├── .terraform.lock.hcl
└── README.md
```

### 4.1 Directory responsibilities

| Directory | Responsibility |
|---|---|
| `environments/dev` | Root Terraform configuration for the development environment |
| `modules` | Reusable Terraform infrastructure modules |
| `application/TodoApp` | ASP.NET Core application source code and Dockerfile |
| `kubernetes` | Kubernetes ServiceAccount, Deployment, and Service manifests |
| `pipelines` | Azure DevOps YAML pipeline definitions |

The `terraform.tfvars` file contains environment-specific configuration values and is excluded from source control.

The Terraform dependency lock file is committed to the repository to retain the selected provider dependency versions.

## 5. Technology Stack

| Area | Technology |
|---|---|
| Infrastructure as Code | Terraform |
| Cloud Platform | Microsoft Azure |
| Container Orchestration | Azure Kubernetes Service |
| Container Registry | Azure Container Registry |
| Application Language | C# |
| Application Framework | ASP.NET Core Web API |
| Application Runtime | .NET 10 |
| Containerization | Docker |
| Application Data | Azure Table Storage |
| Azure Storage SDK | Azure.Data.Tables |
| Azure Authentication SDK | Azure.Identity |
| Identity | Microsoft Entra Workload Identity |
| Container Deployment | Kubernetes YAML manifests |
| CI/CD | Azure DevOps Pipelines |
| Source Control | Azure Repos Git |
| API Testing | Postman |
| Infrastructure Authentication | Microsoft Entra ID / OIDC |

## 6. Terraform Architecture

The infrastructure is implemented using reusable Terraform modules.

### 6.1 Terraform modules

| Module | Responsibility |
|---|---|
| Resource Group | Creates the project resource group |
| Networking | Creates the virtual network and AKS subnet |
| AKS | Provisions the Kubernetes cluster |
| ACR | Creates the container registry |
| Storage Account | Provisions Azure Storage |
| Storage Table | Creates the To-Do table |
| Managed Identity | Creates the User-Assigned Managed Identity, Federated Identity Credential, and Storage RBAC assignment |

### 6.2 Root module

The root Terraform configuration is maintained in:

```text
environments/dev/
```

The root module:

- Configures the Terraform backend.
- Configures the AzureRM provider.
- Declares environment-specific input variables.
- Calls the reusable infrastructure modules.
- Connects module outputs to dependent modules.
- Exposes important infrastructure outputs.

The module structure separates resource implementation from environment-specific configuration.

### 6.3 Terraform configuration workflow

The development environment follows this workflow:

1. Update the Terraform configuration or module.
2. Review the environment-specific variables.
3. Run the Terraform smoke-test pipeline.
4. Create a feature branch and commit the changes.
5. Push the feature branch to Azure Repos.
6. Create a pull request targeting `main`.
7. Allow the PR validation policy to validate the changes.
8. Review and merge the pull request.
9. Review the Terraform deployment plan.
10. Approve the Apply stage to provision or update infrastructure.

Terraform operations are performed through the established Azure DevOps workflow rather than relying on a local infrastructure deployment.

## 7. Terraform Remote State

Terraform uses an Azure Storage Account backend to store remote state.

The backend is separate from the infrastructure created by this project. It is maintained independently so that Terraform can access the project state before and after the project's infrastructure is created or destroyed.

### 7.1 Backend configuration

| Setting | Value |
|---|---|
| Resource Group | `rg-terraform-state-dev` |
| Storage Account | `xxxstorageaccount` |
| Container | `tfstate` |
| State key | `aks-creation-dev.tfstate` |
| Authentication | OIDC and Azure AD authentication |

### 7.2 Backend characteristics

- The state is stored remotely in Azure Blob Storage.
- The state key is dedicated to this project.
- Azure DevOps authenticates through the configured service connection and federated OIDC authentication.
- Azure AD authentication is used for access to the backend.
- The backend is not managed or destroyed by the project's Terraform cleanup operation.

The separate backend allows the project state to remain available for future Terraform operations.

### 7.3 State protection

Terraform state can contain sensitive infrastructure information. Access to the backend must therefore be restricted to authorized identities.

The backend Storage Account should be protected through appropriate Azure RBAC permissions and storage security controls.

## 8. Azure Infrastructure Configuration

The project provisions the following Azure resources.

### 8.1 Resource inventory

| Resource | Name |
|---|---|
| Resource Group | `rg-aks-todo-dev` |
| Virtual Network | `vnet-aks-todo-dev` |
| Subnet | `snet-aks-dev` |
| AKS Cluster | `aks-todo-dev` |
| Container Registry | `xxxacrunq111` |
| Storage Account | `xxxaksstracc111` |
| Storage Table | `TodoItems` |
| User-Assigned Managed Identity | `id-aks-todo-dev` |

### 8.2 Resource configuration

The project uses the following design:

- The Resource Group contains the application infrastructure.
- The Virtual Network and subnet provide the AKS network configuration.
- AKS hosts the To-Do application container.
- ACR stores the application Docker image.
- Azure Storage provides persistent application data storage.
- Azure Table Storage stores individual To-Do entities.
- A User-Assigned Managed Identity provides application authentication.
- A Federated Identity Credential establishes trust between the AKS ServiceAccount and the managed identity.

### 8.3 AKS configuration

The AKS cluster is configured with:

- Azure CNI Overlay networking.
- OIDC issuer enabled.
- Workload Identity enabled.
- A small system node pool suitable for the learning project.
- Azure RBAC integration for Kubernetes authorization.

The deployed cluster uses:

| Setting | Deployed value |
|---|---|
| Cluster | `aks-todo-dev` |
| Kubernetes version | `1.36` |
| Node VM size | `Standard_D2s_v4` |
| Node pool | System node pool |
| Node count | 1 |

The node VM size is selected based on the available VM family quota and regional SKU availability for the subscription.

The cluster configuration is intended for a learning environment and is not a production sizing recommendation.

### 8.4 Azure Container Registry

The project uses:

| Setting | Value |
|---|---|
| Registry | `xxxacrunq111` |
| Login server | `xxxacrunq111.azurecr.io` |
| SKU | Basic |

The application deployment pipeline builds the Docker image and pushes it to this registry.

AKS retrieves the application image from ACR when creating the application Pod.

### 8.5 Azure Storage

The project uses:

| Setting | Value |
|---|---|
| Storage Account | `xxxaksstracc111` |
| Performance | Standard |
| Replication | Locally Redundant Storage (LRS) |
| Table | `TodoItems` |

The application stores To-Do records in the `TodoItems` table.

## 9. C# To-Do Application

The application is an ASP.NET Core Web API developed in C#.

It provides REST API endpoints for managing To-Do items and persists the data in Azure Table Storage.

### 9.1 Application functionality

The application supports:

- Creating a To-Do item.
- Retrieving all To-Do items.
- Retrieving a To-Do item by its identifier.
- Updating an existing To-Do item.
- Deleting an existing To-Do item.
- Checking application health.

### 9.2 To-Do entity

The application uses an entity compatible with Azure Table Storage.

The entity includes the following application fields:

| Field | Description |
|---|---|
| `PartitionKey` | Groups related entities in the table |
| `RowKey` | Uniquely identifies an entity within its partition |
| `title` | To-Do item title |
| `description` | To-Do item description |
| `isCompleted` | Indicates whether the task is completed |
| `createdAt` | Original creation timestamp |
| `Timestamp` | Azure Table Storage entity timestamp |
| `ETag` | Entity version identifier used by Table Storage |

The application uses the partition key:

```text
Todo
```

The RowKey is generated for each To-Do item and is used by the API to identify the record for retrieval, update, and deletion.

### 9.3 API endpoints

| HTTP Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Application health check |
| GET | `/api/todos` | Retrieve all To-Do items |
| GET | `/api/todos/{id}` | Retrieve a To-Do item by ID |
| POST | `/api/todos` | Create a To-Do item |
| PUT | `/api/todos/{id}` | Update a To-Do item |
| DELETE | `/api/todos/{id}` | Delete a To-Do item |

The `{id}` parameter refers to the To-Do entity's RowKey.

### 9.4 Application configuration

The application uses the Storage Account name to construct the Azure Table Storage endpoint.

The Table Storage endpoint follows this format:

```text
https://<storage-account-name>.table.core.windows.net
```

For this project:

```text
https://xxxaksstracc111.table.core.windows.net
```

The application uses the Azure Identity library and `DefaultAzureCredential` to obtain credentials.

The application does not store a Storage Account access key or connection string.

The Storage Account name is supplied through the application configuration and Kubernetes environment variable.

### 9.5 Application dependencies

The application uses:

- `Azure.Data.Tables` for Azure Table Storage operations.
- `Azure.Identity` for Microsoft Entra authentication.

The `TableServiceClient` is configured using the Storage Account endpoint and `DefaultAzureCredential`.

The application uses its configured runtime identity when deployed to AKS.

## 10. Docker Containerization

The application is packaged into a Docker image using a multi-stage Dockerfile.

### 10.1 Build stage

The build stage uses the .NET SDK image to:

1. Restore the application dependencies.
2. Compile the application.
3. Publish the application into a deployment-ready directory.

### 10.2 Runtime stage

The runtime stage uses the smaller ASP.NET Core runtime image.

It copies the published application from the build stage and runs the application using the .NET runtime.

### 10.3 Dockerfile

The project uses the following multi-stage Dockerfile:

```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

COPY TodoApp.csproj ./

RUN dotnet restore TodoApp.csproj

COPY . ./

RUN dotnet publish TodoApp.csproj \
    -c Release \
    -o /app/publish \
    /p:UseAppHost=false


FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime

WORKDIR /app

COPY --from=build /app/publish ./

ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_HTTP_PORTS=8080

EXPOSE 8080

ENTRYPOINT ["dotnet", "TodoApp.dll"]
```

### 10.4 Container port

The application listens on:

```text
8080
```

The Kubernetes Deployment exposes container port `8080`.

The Kubernetes LoadBalancer Service exposes port `80` externally and forwards traffic to container port `8080`.

### 10.5 Image publishing

The application deployment pipeline:

- Builds the Docker image.
- Authenticates to ACR using the Azure DevOps service connection.
- Pushes the image to `xxxacrunq111.azurecr.io`.
- Deploys the image to AKS using the Kubernetes Deployment manifest.

The application image is stored separately from the Terraform infrastructure state.

## 11. Kubernetes Deployment

The application is deployed to AKS using Kubernetes YAML manifests.

The deployment consists of:

1. ServiceAccount
2. Deployment
3. Service

All application resources are deployed into the `default` namespace.

### 11.1 Kubernetes ServiceAccount

The ServiceAccount is named:

```text
todo-app-sa
```

It is associated with the User-Assigned Managed Identity through the Workload Identity client ID annotation.

The manifest contains a placeholder for the managed identity client ID:

```yaml
apiVersion: v1
kind: ServiceAccount

metadata:
  name: todo-app-sa
  namespace: default

  annotations:
    azure.workload.identity/client-id: "REPLACE_WITH_MANAGED_IDENTITY_CLIENT_ID"
```

The placeholder is intentional.

The application deployment pipeline retrieves the deployed managed identity client ID and substitutes the placeholder before applying the manifest.

The ServiceAccount name and namespace must match the subject configured in the Federated Identity Credential.

### 11.2 Kubernetes Deployment

The Deployment is named:

```text
todo-app
```

It runs the ASP.NET Core application container.

The Deployment configuration includes:

- Application image from ACR.
- One application replica.
- Container port `8080`.
- Storage Account environment variable.
- Workload Identity ServiceAccount.
- Workload Identity pod label.
- CPU and memory requests.
- CPU and memory limits.
- Readiness probe.
- Liveness probe.

The Deployment uses:

```yaml
serviceAccountName: todo-app-sa
```

The Pod template includes the Workload Identity label:

```yaml
labels:
  app: todo-app
  azure.workload.identity/use: "true"
```

The Storage Account name is supplied through the environment variable:

```yaml
env:
  - name: StorageAccountName
    value: "xxxaksstracc111"
```

The application uses this configuration to construct the Table Storage endpoint.

The readiness and liveness probes use:

```text
/health
```

on port `8080`.

### 11.3 Kubernetes Service

The Kubernetes Service is named:

```text
todo-app-service
```

Its type is:

```yaml
type: LoadBalancer
```

The Service selects the application Pods using the label:

```yaml
app: todo-app
```

It exposes:

| Setting | Value |
|---|---|
| Service type | LoadBalancer |
| External port | 80 |
| Target port | 8080 |
| Protocol | TCP |

Azure provisions a public LoadBalancer endpoint for the Service.

### 11.4 Application endpoint

The deployed application is accessed through the public IP assigned to the LoadBalancer.

The public IP observed during the application verification was:

```text
4.224.131.83
```

The application health endpoint was verified using:

```text
http://4.224.131.83/health
```

The public IP is a deployment-specific value and should be retrieved from the Kubernetes Service rather than assumed to remain unchanged.

## 12. Microsoft Entra Workload Identity

The application uses Microsoft Entra Workload Identity to access Azure Table Storage securely.

The application does not use the Azure DevOps service principal to access Table Storage.

Instead, the application authenticates through a dedicated User-Assigned Managed Identity.

### 12.1 Identity configuration

The configuration consists of:

1. AKS OIDC issuer.
2. User-Assigned Managed Identity.
3. Federated Identity Credential.
4. Kubernetes ServiceAccount.
5. Azure Storage RBAC role assignment.
6. Workload Identity-enabled application Pod.

### 12.2 User-Assigned Managed Identity

The managed identity is:

```text
id-aks-todo-dev
```

Its client ID is:

```text
1261585b-cd87-4177-8c32-ecea6f0f46c2
```

Its principal ID is:

```text
1ed12405-20b8-482f-8c09-884754d04932
```

The client ID is used in the Kubernetes ServiceAccount annotation.

The principal ID is used when assigning the Azure Storage data-plane role.

### 12.3 Federated Identity Credential

The Federated Identity Credential establishes trust between the AKS OIDC issuer and the User-Assigned Managed Identity.

The federated credential is named:

```text
fic-todo-app
```

Its subject is:

```text
system:serviceaccount:default:todo-app-sa
```

The subject must exactly match the Kubernetes ServiceAccount namespace and name.

The issuer is the OIDC issuer URL of the AKS cluster.

The audience is configured for Microsoft Entra token exchange.

### 12.4 Storage RBAC assignment

The User-Assigned Managed Identity has the following role:

| Role | Scope |
|---|---|
| Storage Table Data Contributor | Storage Account `yjbaksstracc111` |

This role permits the application to perform the required Table Storage data operations.

### 12.5 Application authentication flow

The runtime authentication flow is:

1. The application Pod runs using the `todo-app-sa` ServiceAccount.
2. The Pod is labelled for Azure Workload Identity.
3. The Workload Identity webhook provides the required projected token configuration.
4. The application uses `DefaultAzureCredential`.
5. The Azure Identity library obtains the projected federated token.
6. Microsoft Entra validates the token against the Federated Identity Credential.
7. The User-Assigned Managed Identity is used to obtain an Azure Storage access token.
8. Azure Storage evaluates the managed identity's RBAC permissions.
9. The application performs the requested Table Storage operation.

### 12.6 Security characteristics

- No Storage Account access key is embedded in the application.
- No Storage Account connection string is embedded in the application.
- The application uses a dedicated User-Assigned Managed Identity.
- The identity is federated with a specific Kubernetes ServiceAccount.
- Storage access is authorized through Azure RBAC.

The Azure Portal Storage Browser can use a separate authentication method for the person viewing the table. That Portal authentication setting does not change the authentication method used by the application running in AKS.

## 13. Azure DevOps Architecture

The project uses six Azure DevOps YAML pipelines.

Infrastructure management and application management have separate operational lifecycles.

### 13.1 Infrastructure lifecycle

Infrastructure changes follow the established feature-branch and pull-request workflow.

The infrastructure lifecycle includes:

- Terraform smoke testing.
- Pull request validation.
- Main branch merge.
- Terraform deployment.
- Plan review.
- Apply approval.
- Infrastructure cleanup when required.

### 13.2 Application lifecycle

Application deployment is independently initiated whenever a new application deployment is required.

The application deployment pipeline is manually triggered.

It is not automatically triggered by:

- Terraform PR validation.
- Terraform infrastructure deployment.
- A pull request merge to `main`.

Application cleanup is also independently and manually triggered.

### 13.3 Pipeline separation

| Area | Infrastructure pipelines | Application pipelines |
|---|---|---|
| Primary responsibility | Azure resource provisioning | Application image and Kubernetes deployment |
| Deployment technology | Terraform | Docker and Kubernetes |
| Deployment trigger | Main branch merge | Manual |
| Cleanup | Terraform destroy | Kubernetes resource removal |
| Application data | Infrastructure dependency | Runtime data operations |

The infrastructure pipelines do not build or deploy the application.

The application pipelines do not provision or destroy Terraform-managed Azure infrastructure.

## 14. Azure DevOps Pipelines

The project contains six YAML pipelines.

| Pipeline | Trigger | Responsibility |
|---|---|---|
| `terraform-pr-validation.yml` | Main branch PR policy | Terraform formatting, initialization, validation, and plan checks |
| `terraform-deployment.yml` | Merge to `main` | Terraform Plan and approved infrastructure Apply |
| `terraform-smoke-test.yml` | Manual | Pre-PR Azure authentication, subscription verification, Terraform initialization, and validation |
| `terraform-cleanup.yml` | Manual with explicit confirmation | Terraform infrastructure destruction |
| `application-deployment.yml` | Manual only | Build application image, push to ACR, and deploy application to AKS |
| `application-cleanup.yml` | Manual only | Remove application Kubernetes resources without destroying Azure infrastructure |

### 14.1 Terraform PR Validation

Pipeline:

```text
terraform-pr-validation.yml
```

The PR validation pipeline validates Terraform changes submitted through a pull request targeting `main`.

It performs:

1. Terraform formatting checks.
2. Terraform initialization.
3. Terraform validation.
4. Terraform plan checks.

The pipeline is connected to the `main` branch PR policy.

It does not deploy infrastructure.

It does not deploy the application.

### 14.2 Terraform Deployment

Pipeline:

```text
terraform-deployment.yml
```

The infrastructure deployment pipeline is triggered when changes are merged into `main`.

It contains two stages.

**Plan stage**

- Authenticates to Azure.
- Initializes Terraform.
- Validates the Terraform configuration.
- Generates a Terraform plan.
- Publishes the plan artifact.

**Apply stage**

- Uses the saved Terraform plan.
- Waits for the configured deployment environment approval.
- Applies the reviewed plan.
- Provisions or updates the Azure infrastructure.

The pipeline uses the Azure DevOps environment:

```text
terraform-aks-creation-dev
```

The application deployment pipeline is not triggered by this infrastructure deployment.

### 14.3 Terraform Smoke Test

Pipeline:

```text
terraform-smoke-test.yml
```

The Terraform smoke-test pipeline is manually triggered before creating a pull request.

It verifies:

1. Azure authentication.
2. Subscription selection and verification.
3. Terraform OIDC configuration.
4. Remote backend initialization.
5. Terraform configuration validation.

This is a pre-PR configuration smoke test.

It does not require the project's Azure infrastructure to exist.

It is not a post-deployment application health check or resource availability test.

### 14.4 Terraform Cleanup

Pipeline:

```text
terraform-cleanup.yml
```

The Terraform cleanup pipeline is manually triggered with explicit destruction confirmation.

It:

1. Authenticates to Azure.
2. Initializes Terraform using the project's remote backend.
3. Generates a destroy plan.
4. Publishes the destroy plan.
5. Waits for the configured cleanup environment approval.
6. Applies the reviewed destroy plan.

The cleanup uses:

```text
terraform-aks-creation-cleanup
```

It destroys resources managed by this project's Terraform state.

The separate Terraform backend is retained.

Application cleanup and Terraform cleanup are independent operations.

### 14.5 Application Deployment

Pipeline:

```text
application-deployment.yml
```

The application deployment pipeline is manually triggered whenever an application deployment is required.

It is configured without automatic CI or PR triggers:

```yaml
trigger: none
pr: none
```

Its responsibilities are:

1. Authenticate to Azure through the configured Azure DevOps service connection.
2. Build the C# application Docker image.
3. Push the image to Azure Container Registry.
4. Retrieve the AKS cluster credentials.
5. Configure Kubernetes authentication using the required tooling.
6. Retrieve the deployed User-Assigned Managed Identity client ID.
7. Retrieve the ACR login server.
8. Substitute the managed identity client ID and ACR login server in the Kubernetes manifests.
9. Apply the Kubernetes ServiceAccount manifest.
10. Apply the Kubernetes Deployment manifest.
11. Apply the Kubernetes Service manifest.
12. Verify the application Deployment rollout.
13. Check the application health endpoint.

The pipeline uses the Azure DevOps environment:

```text
aks-todo-app-deployment
```

The pipeline uses the Azure DevOps service principal for deployment operations.

The running application uses the separate User-Assigned Managed Identity through Workload Identity to access Azure Table Storage.

The pipeline does not provision or destroy Terraform-managed Azure infrastructure.

### 14.6 Application Cleanup

Pipeline:

```text
application-cleanup.yml
```

The application cleanup pipeline is manually triggered whenever the application needs to be removed from AKS.

It is independent of Terraform cleanup.

Its responsibilities are:

1. Authenticate to Azure.
2. Retrieve AKS credentials.
3. Configure Kubernetes authentication.
4. Remove the To-Do application Kubernetes resources.
5. Verify that the application Deployment, Service, and ServiceAccount have been removed.

The pipeline uses:

```text
aks-todo-app-cleanup
```

It removes the following application resources:

```text
Deployment:   todo-app
Service:      todo-app-service
ServiceAccount: todo-app-sa
```

It does not destroy:

- AKS cluster.
- Azure Container Registry.
- Storage Account.
- Azure Table Storage data.
- Resource Group.
- Virtual Network.
- Other Terraform-managed infrastructure.

The ACR image and Azure Storage data are intentionally preserved by application cleanup.

## 15. Azure DevOps Environments

The project uses separate Azure DevOps environments for infrastructure deployment, infrastructure cleanup, application deployment, and application cleanup.

| Environment | Purpose |
|---|---|
| `terraform-aks-creation-dev` | Infrastructure deployment approval |
| `terraform-aks-creation-cleanup` | Infrastructure destruction approval |
| `aks-todo-app-deployment` | Application deployment approval |
| `aks-todo-app-cleanup` | Application cleanup approval |

Approvals and checks are configured independently for the relevant protected deployment environments.

The environment selected by a pipeline controls the approval boundary for that operation.

The manually triggered application deployment and cleanup pipelines remain independent of infrastructure pipeline triggers.

## 16. Deployment Workflows

### 16.1 Infrastructure deployment workflow

The infrastructure workflow follows the feature-branch and pull-request process.

1. Develop Terraform changes on a feature branch.
2. Run the Terraform smoke-test pipeline manually.
3. Confirm that Azure authentication and Terraform validation succeed.
4. Push the feature branch to Azure Repos.
5. Create a pull request targeting `main`.
6. Allow the main branch PR policy to trigger Terraform PR validation.
7. Review the validation results.
8. Obtain the required PR approval.
9. Merge the pull request into `main`.
10. The merge triggers the Terraform deployment pipeline.
11. Review the generated Terraform plan.
12. Approve the Apply stage.
13. Terraform provisions or updates the Azure infrastructure.

The Terraform smoke test is run before the PR. It is not a post-deployment resource test.

### 16.2 Application deployment workflow

Application deployment is performed independently of the infrastructure workflow.

1. Ensure the required Terraform-managed infrastructure is available.
2. Confirm that AKS is running and the required Azure resources exist.
3. Manually trigger `application-deployment.yml`.
4. The pipeline builds the C# application image.
5. The pipeline pushes the image to ACR.
6. The pipeline retrieves the AKS credentials.
7. The pipeline substitutes the deployment-time configuration values.
8. The pipeline applies the Kubernetes manifests.
9. The pipeline verifies the Deployment rollout.
10. Verify the public application health endpoint.
11. Test the REST API using Postman.
12. Verify persisted data in Azure Table Storage.

Application deployment is not triggered by an infrastructure merge or Terraform deployment.

### 16.3 Application cleanup workflow

1. Manually trigger `application-cleanup.yml`.
2. Complete the required cleanup approval.
3. Authenticate to the AKS cluster.
4. Remove the application Deployment.
5. Remove the application Service.
6. Remove the application ServiceAccount.
7. Verify that the application resources are absent.

The AKS cluster, ACR, Storage Account, and stored data remain available.

### 16.4 Infrastructure cleanup workflow

1. Manually trigger `terraform-cleanup.yml`.
2. Set the explicit destruction confirmation parameter.
3. Review the Terraform destroy plan.
4. Approve the cleanup stage.
5. Terraform destroys the resources tracked in the project state.
6. The separate Terraform backend remains available.

Terraform cleanup is the infrastructure destruction operation. Application cleanup is not a replacement for Terraform cleanup.

### 16.5 Lifecycle relationship

The application depends on the infrastructure, but its deployment lifecycle is independent.

```text
INFRASTRUCTURE LIFECYCLE
------------------------

Feature Branch
      |
      v
Terraform Smoke Test
      |
      v
Pull Request
      |
      v
PR Validation
      |
      v
PR Approval and Merge
      |
      v
Terraform Deployment
      |
      v
Plan Review and Apply Approval
      |
      v
Azure Infrastructure


APPLICATION LIFECYCLE
---------------------

Manual Trigger
      |
      v
Build C# Application
      |
      v
Push Image to ACR
      |
      v
Retrieve AKS Credentials
      |
      v
Apply Kubernetes Manifests
      |
      v
Verify Deployment and Health
      |
      v
Test CRUD APIs
```

The application lifecycle can be repeated whenever a new application deployment is required, provided the infrastructure is available.

## 17. Application Testing

Application testing is performed against the deployed AKS application.

The testing approach covers:

- Kubernetes workload availability.
- Public LoadBalancer connectivity.
- Application health.
- REST API functionality.
- Azure Table Storage persistence.
- Create, Read, Update, and Delete operations.

### 17.1 Verify the Kubernetes Deployment

After application deployment, connect to the AKS cluster.

The following commands can be used from PowerShell:

```powershell
kubectl get deployments -n default
```

Expected Deployment:

```text
NAME       READY   UP-TO-DATE   AVAILABLE
todo-app   1/1     1            1
```

Check the application Pod:

```powershell
kubectl get pods -n default -o wide
```

The application Pod should show:

```text
READY   STATUS
1/1     Running
```

Check the Kubernetes Service:

```powershell
kubectl get services -n default
```

The application Service should show:

```text
NAME               TYPE           CLUSTER-IP     EXTERNAL-IP
todo-app-service   LoadBalancer   <cluster-ip>   <public-ip>
```

The external IP is the public endpoint used to access the application.

### 17.2 Verify the application rollout

Run:

```powershell
kubectl rollout status deployment/todo-app -n default --timeout=180s
```

The expected result is:

```text
deployment "todo-app" successfully rolled out
```

This verifies that Kubernetes has successfully rolled out the application Deployment.

### 17.3 Verify the health endpoint

The application exposes a health endpoint:

```text
/health
```

Use the public IP assigned to the LoadBalancer.

Example:

```text
http://4.224.131.83/health
```

The deployed health endpoint returned:

```text
Healthy
```

This confirms that the ASP.NET Core application is responding through the public AKS endpoint.

The public IP may change if the Service or infrastructure is recreated. Retrieve the current address using:

```powershell
kubectl get service todo-app-service -n default
```

### 17.4 Postman API testing

Postman is used to test the REST API endpoints exposed by the application.

The application is publicly exposed through the Kubernetes LoadBalancer Service.

For this learning deployment, the API endpoints do not require a Postman login or API authorization header.

Configure Postman as follows:

| Setting | Value |
|---|---|
| Authorization | No Auth |
| Base URL | `http://<public-ip>` |
| Content-Type | `application/json` for JSON request bodies |

The deployed public IP used during testing was:

```text
4.224.131.83
```

The base URL was therefore:

```text
http://4.224.131.83
```

No Postman account login is required to send requests to this public endpoint.

This does not mean that the application uses anonymous access to Azure Storage. The application's access to Azure Table Storage is separately authenticated using Workload Identity.

#### 17.4.1 Create a To-Do item – POST

In Postman, configure:

| Setting | Value |
|---|---|
| Method | POST |
| URL | `http://4.224.131.83/api/todos` |
| Authorization | No Auth |
| Header | `Content-Type: application/json` |
| Body | raw → JSON |

Request body:

```json
{
  "title": "Complete Raghav Project 8",
  "description": "Verify AKS and Azure Table Storage integration",
  "isCompleted": false
}
```

Click **Send**.

The API successfully created the To-Do item.

The created record was assigned:

```text
PartitionKey = Todo
RowKey       = 686119bb-1ab4-4f70-972d-f8e00339153c
```

The application generated the entity identifier and creation timestamp.

#### 17.4.2 Retrieve To-Do items – GET

To retrieve all To-Do items, use:

| Setting | Value |
|---|---|
| Method | GET |
| URL | `http://4.224.131.83/api/todos` |
| Authorization | No Auth |
| Body | None |

Click **Send**.

The API returned the stored To-Do item.

The returned entity included:

```json
[
  {
    "partitionKey": "Todo",
    "rowKey": "686119bb-1ab4-4f70-972d-f8e00339153c",
    "title": "Complete Project 8",
    "description": "Verify AKS and Azure Table Storage integration",
    "isCompleted": false,
    "createdAt": "2026-12-26T12:35:41.8438314Z"
  }
]
```

The actual response may also include Table Storage metadata such as `timestamp` and `eTag`.

#### 17.4.3 Update a To-Do item – PUT

To update the existing To-Do item, use its RowKey in the URL.

| Setting | Value |
|---|---|
| Method | PUT |
| URL | `http://4.224.131.83/api/todos/686119bb-1ab4-4f70-972d-f8e00339153c` |
| Authorization | No Auth |
| Header | `Content-Type: application/json` |
| Body | raw → JSON |

Request body:

```json
{
  "title": "Complete Project 8 - CRUD Verified",
  "description": "Successfully tested AKS, Workload Identity and Azure Table Storage integration",
  "isCompleted": true
}
```

Click **Send**.

The update succeeded.

A subsequent GET request returned the updated entity:

```json
{
  "partitionKey": "Todo",
  "rowKey": "686119bb-1ab4-4f70-972d-f8e00339153c",
  "title": "Complete Project 8 - CRUD Verified",
  "description": "Successfully tested AKS, Workload Identity and Azure Table Storage integration",
  "isCompleted": true,
  "createdAt": "2026-12-26T12:35:41.8438314Z",
  "timestamp": "2026-12-26T12:41:21.5089167+00:00"
}
```

The RowKey remained unchanged, confirming that the existing entity was updated.

The `createdAt` value remained unchanged, while the Table Storage `timestamp` was updated.

#### 17.4.4 Delete a To-Do item – DELETE

To delete the existing item, use its RowKey.

| Setting | Value |
|---|---|
| Method | DELETE |
| URL | `http://4.224.131.83/api/todos/686119bb-1ab4-4f70-972d-f8e00339153c` |
| Authorization | No Auth |
| Body | None |

Click **Send**.

The item was successfully deleted.

To verify deletion, send another GET request:

```text
GET http://4.224.131.83/api/todos
```

The deleted item was no longer returned by the API.

The API returned an empty collection because no remaining To-Do items were present.

### 17.5 Azure Portal – Storage Browser verification

Azure Portal provides a way to inspect the actual records stored in Azure Table Storage.

Navigate to:

```text
Azure Portal
    |
    v
Storage accounts
    |
    v
yjbaksstracc111
    |
    v
Data storage
    |
    v
Tables
    |
    v
TodoItems
```

Open the `TodoItems` table.

The Storage Browser displays the stored entities and their properties.

The created entity was visible with the following values:

| Property | Value |
|---|---|
| PartitionKey | `Todo` |
| RowKey | `686119bb-1ab4-4f70-972d-f8e00339153c` |
| Title | `Complete Project 8` |
| Description | `Verify AKS and Azure Table Storage integration` |
| IsCompleted | `false` |
| CreatedAt | `2026-12-26T12:35:41.8438314Z` |

After the PUT operation, the same entity showed the updated title, description, and completion status.

After the DELETE operation, the item was no longer returned by the application API.

### 17.6 Important distinction: Portal authentication versus application authentication

Azure Portal Storage Browser may display an authentication method such as:

```text
Authentication method: Access key
```

The Portal can also be switched to:

```text
Microsoft Entra user account
```

This setting controls how the person using Azure Portal accesses the Storage Browser.

It is separate from the authentication mechanism used by the application running in AKS.

The application uses:

```text
Microsoft Entra Workload Identity
        |
        v
User-Assigned Managed Identity
        |
        v
Storage Table Data Contributor
        |
        v
Azure Table Storage
```

The successful application POST, GET, PUT, and DELETE operations demonstrate that the application can access and modify the stored data.

The Federated Identity Credential, Kubernetes ServiceAccount configuration, and managed identity's Storage Table Data Contributor assignment establish the corresponding identity and authorization configuration.

### 17.7 CRUD test results

The deployed application successfully completed all four CRUD operations.

| Operation | HTTP Method | Result | Verification |
|---|---|---|---|
| Create | POST | Passed | New entity created in Azure Table Storage |
| Read | GET | Passed | Existing entity retrieved through the API |
| Update | PUT | Passed | Existing entity updated without changing its RowKey |
| Delete | DELETE | Passed | Entity removed and no longer returned by GET |

### 17.8 Application verification summary

The following application-level checks were completed:

- Kubernetes Deployment became available.
- Application Pod reached the Running state.
- Kubernetes LoadBalancer Service received a public IP.
- Application rollout completed successfully.
- Public `/health` endpoint returned `Healthy`.
- POST created a To-Do item.
- GET retrieved the stored item.
- PUT updated the existing item.
- DELETE removed the item.
- Azure Table Storage contained the created entity during verification.
- Application CRUD operations successfully interacted with Azure Table Storage using the configured Workload Identity.

## 18. Infrastructure Outputs

Terraform exposes useful outputs to support infrastructure verification and application deployment.

The outputs include:

- Resource Group name.
- AKS cluster name.
- AKS cluster FQDN.
- ACR login server.
- Storage Account name.
- Storage Table name.
- User-Assigned Managed Identity client ID.

### 18.1 Application deployment dependencies

The application deployment pipeline uses infrastructure information such as:

| Value | Purpose |
|---|---|
| Resource Group name | Identifies the resource group containing AKS |
| AKS cluster name | Retrieves AKS credentials |
| ACR login server | Identifies the application image registry |
| Managed Identity client ID | Configures the Kubernetes ServiceAccount |
| Storage Account name | Configures the application's Table Storage endpoint |

The deployment pipeline retrieves the required values from the deployed Azure resources and uses them to configure the Kubernetes manifests.

The Terraform outputs keep infrastructure configuration separate from application deployment logic.

## 19. Security Considerations and Azure RBAC

The project uses separate Azure identities for infrastructure provisioning, administration, and application runtime access.

These identities have different responsibilities and should not be treated as interchangeable.

### 19.1 Azure DevOps Service Principal

The Azure DevOps service principal used by the project pipelines has eight Azure role assignments.

The assignments provide permissions for Terraform infrastructure provisioning, role assignment management, container image publishing, AKS access, and application deployment.

| # | Azure Role | Scope | Purpose |
|---|---|---|---|
| 1 | Contributor | Subscription | Create, update, and manage Azure resources |
| 2 | Role Based Access Control Administrator | Subscription | Manage Azure role assignments |
| 3 | AcrPush | Subscription | Push application container images to Azure Container Registry |
| 4 | Container Registry Tasks Contributor | Subscription | Manage Azure Container Registry tasks |
| 5 | Azure Kubernetes Service Cluster User Role | Subscription | Retrieve AKS cluster user credentials |
| 6 | Azure Kubernetes Service RBAC Writer | Subscription | Manage permitted Kubernetes resources through Azure RBAC |
| 7 | Storage Blob Data Contributor | Terraform backend Storage Account | Access Terraform remote state data |
| 8 | Azure Kubernetes Service RBAC Cluster Admin | Subscription | Full Kubernetes cluster administration through Azure RBAC for AKS clusters covered by the subscription assignment |

The Azure Kubernetes Service RBAC Cluster Admin role is assigned to the Azure DevOps service principal at the **subscription scope**.

The subscription-level assignment provides the role's permissions for AKS clusters covered by that assignment.

It supports the cluster-level operations required by the application deployment pipeline, including the Kubernetes operations performed during deployment.

### 19.2 User Account Permissions

The Azure user account used to administer the project has three Azure role assignments.

| # | Azure Role | Scope | Purpose |
|---|---|---|---|
| 1 | Owner | Subscription | Full management access to subscription resources, including delegation of access |
| 2 | User Access Administrator | Subscription | Manage Azure role assignments |
| 3 | Azure Kubernetes Service RBAC Cluster Admin | Subscription | Full Kubernetes cluster administration through Azure RBAC for AKS clusters covered by the subscription assignment |

These permissions support infrastructure administration, access management, and Kubernetes cluster administration.

### 19.3 Application Managed Identity Permissions

The application uses a separate User-Assigned Managed Identity:

```text
id-aks-todo-dev
```

Its permissions are independent of the Azure DevOps service principal and the user's Azure account.

| Azure Role | Scope | Purpose |
|---|---|---|
| Storage Table Data Contributor | Storage Account `xxxaksstracc111` | Read, create, update, and delete application records in Azure Table Storage |

The managed identity authenticates through Microsoft Entra Workload Identity using the Federated Identity Credential associated with the Kubernetes ServiceAccount.

The application does not need the Azure DevOps service principal's credentials or the user's Azure credentials.

### 19.4 Azure DevOps Service Connection

The Azure DevOps service connection is used by the YAML pipelines to authenticate to Azure.

The service connection is configured to use the project service principal and the appropriate federated authentication setup.

Its permissions are determined by the Azure RBAC assignments of the service principal.

The service connection is separate from:

- Azure DevOps environment approvals.
- Variable group permissions.
- The application's User-Assigned Managed Identity.
- The AKS Workload Identity configuration.

### 19.5 Security Practices

- Terraform remote state is stored separately in Azure Storage.
- Azure DevOps uses federated OIDC authentication.
- Application access to Azure Storage uses Workload Identity.
- Storage Account keys and connection strings are not embedded in application code.
- The application uses a dedicated User-Assigned Managed Identity.
- The Federated Identity Credential is associated with the specific Kubernetes ServiceAccount.
- The application identity has Storage Table Data Contributor access at the Storage Account scope.
- ACR administrative access is disabled.
- AKS uses Azure RBAC for Kubernetes authorization.
- Kubernetes ServiceAccount identity is explicitly associated with the Federated Identity Credential.
- Sensitive local Terraform variable files are excluded from Git.
- Terraform state and plan files are excluded from Git.
- Infrastructure and application cleanup operations are independently controlled.

### 19.6 RBAC design consideration

The Azure Kubernetes Service RBAC Cluster Admin role provides broad administrative access.

It is used here to support the learning project's deployment workflow and required cluster-level operations.

For production environments, prefer least-privilege access, narrowly scoped role assignments, and namespace-scoped Kubernetes permissions wherever practical.

The subscription-level RBAC assignments in this project are intentional and should be reviewed before reusing the design in a production subscription.

## 20. Cost Management

The project uses cost-conscious infrastructure choices suitable for a learning environment.

### 20.1 Cost-conscious configuration

- Small AKS node pool.
- Basic Azure Container Registry SKU.
- Locally Redundant Storage.
- Minimal application replica count.
- Limited application resource requests and limits.
- Explicit infrastructure cleanup workflow.

### 20.2 AKS cost considerations

AKS worker nodes are Azure virtual machines and incur compute costs while running.

Additional costs may arise from:

- Managed Kubernetes control plane configuration, depending on the selected tier.
- Managed disks.
- Public IP and LoadBalancer resources.
- Network data transfer.
- Azure Container Registry storage.
- Azure Storage transactions and capacity.

### 20.3 Cleanup considerations

Application cleanup and infrastructure cleanup have different effects on cost.

Application cleanup removes the Kubernetes application resources but leaves the AKS cluster and supporting Azure resources available.

Therefore, application cleanup alone does not stop the infrastructure costs.

To remove the project infrastructure when it is no longer required, execute the Terraform cleanup pipeline after reviewing and approving the destroy plan.

The separate Terraform backend must remain available.

## 21. Troubleshooting and Operational Guidance

This section describes the correct configuration and verification areas for the project.

### 21.1 Azure DevOps authentication

If a pipeline cannot authenticate to Azure, verify:

- The Azure DevOps service connection.
- The service principal configuration.
- Federated OIDC authentication.
- Subscription selection.
- Required Azure RBAC role assignments.
- Service connection authorization for the pipeline.

### 21.2 Terraform backend access

If Terraform initialization fails, verify:

- Backend Resource Group.
- Backend Storage Account.
- Blob container.
- State key.
- OIDC authentication.
- Azure AD backend authentication.
- Storage Blob Data Contributor access to the backend.

The Terraform backend must exist independently of the project infrastructure.

### 21.3 Terraform validation

If Terraform validation fails, verify:

- Terraform syntax.
- Module input and output names.
- Required variables.
- Provider configuration.
- Module source paths.
- Provider dependency lock file.

Run the Terraform smoke-test pipeline before submitting the pull request.

### 21.4 AKS access

If the pipeline cannot access the Kubernetes API, verify:

- AKS cluster state.
- AKS cluster name.
- Resource Group name.
- Azure DevOps service connection.
- AKS Azure RBAC role assignments.
- Kubernetes authentication configuration.
- Role assignment propagation.

The Azure Kubernetes Service Cluster User Role allows the retrieval of cluster user credentials. Kubernetes resource operations also require appropriate Kubernetes authorization.

### 21.5 ACR image access

If the application Pod cannot pull the container image, verify:

- The image was successfully pushed to ACR.
- The image repository name is correct.
- The image tag exists.
- The Kubernetes Deployment references the correct login server.
- AKS has the required ACR image-pull permission.

Check the Pod events:

```powershell
kubectl describe pod <pod-name> -n default
```

### 21.6 Workload Identity

If the application cannot authenticate to Azure Storage, verify:

- Workload Identity is enabled on AKS.
- The AKS OIDC issuer is available.
- The Federated Identity Credential exists.
- The issuer URL matches the AKS OIDC issuer.
- The federated subject matches the Kubernetes ServiceAccount.
- The audience is configured for Microsoft Entra token exchange.
- The ServiceAccount client ID annotation is correct.
- The Pod template contains the Workload Identity label.
- The application uses the expected `DefaultAzureCredential` configuration.

The Federated Identity Credential subject must match:

```text
system:serviceaccount:default:todo-app-sa
```

### 21.7 Azure Table Storage authorization

If the application receives a Storage authorization error, verify that the User-Assigned Managed Identity has:

```text
Storage Table Data Contributor
```

at the Storage Account scope.

The application needs a data-plane role that permits Table Storage operations.

A general Azure resource management role alone does not provide the required Table Storage data permissions.

Also verify that the Storage Account name and Table Storage endpoint are correct.

### 21.8 Kubernetes Pod status

Check the application Pods:

```powershell
kubectl get pods -n default
```

Inspect a Pod:

```powershell
kubectl describe pod <pod-name> -n default
```

View application logs:

```powershell
kubectl logs deployment/todo-app -n default
```

If the Pod is not ready, inspect:

- Image availability.
- Container startup.
- Application configuration.
- Readiness probe.
- Liveness probe.
- Workload Identity configuration.
- Storage authorization.

### 21.9 LoadBalancer endpoint

Check the Kubernetes Service:

```powershell
kubectl get service todo-app-service -n default
```

The Service should have:

```text
TYPE = LoadBalancer
```

Wait for Azure to provision the external IP.

If the external IP is not assigned, inspect the Service:

```powershell
kubectl describe service todo-app-service -n default
```

Use the assigned external IP to test:

```text
http://<public-ip>/health
```

### 21.10 Postman API testing

If a Postman request fails, verify:

- Correct public IP.
- Correct API endpoint.
- Correct HTTP method.
- Correct JSON request body.
- `Content-Type: application/json` header for JSON requests.
- No unnecessary authorization configuration.
- Application Pod is running.
- LoadBalancer Service is available.

For this learning deployment, the public API does not require Postman login or API authentication.

This public exposure is intentional for the demonstration. A production application should use appropriate API authentication, authorization, TLS, and network access controls.

### 21.11 Azure Portal Storage Browser

If a record is not visible in Azure Portal:

1. Open the correct Storage Account.
2. Open the `TodoItems` table.
3. Refresh the entity view.
4. Confirm that the correct table is selected.
5. Review the selected Storage Browser authentication method.
6. Confirm that the application API request completed successfully.

The Portal Storage Browser authentication method is independent of the application's Workload Identity.

For application identity verification, perform the data operation through the deployed API and inspect the resulting entity in Storage Browser.

### 21.12 Azure RBAC propagation

New Azure role assignments may take time to propagate.

If an operation fails immediately after a role assignment:

- Verify the principal ID.
- Verify the role name.
- Verify the assignment scope.
- Allow time for propagation.
- Retry the operation after confirming the effective permissions.

Avoid repeatedly changing working Terraform or Kubernetes configuration when the underlying issue is only role assignment propagation.

## 22. Design Decisions and Scope

This project intentionally uses a simple AKS-based application architecture.

### 22.1 Design decisions

| Area | Decision | Reason |
|---|---|---|
| Infrastructure | Modular Terraform | Reusable and maintainable infrastructure code |
| Container platform | AKS | Demonstrates managed Kubernetes |
| Container registry | ACR Basic | Cost-conscious image storage |
| Application | ASP.NET Core Web API | Simple REST API implementation |
| Application data | Azure Table Storage | Simple persistent NoSQL storage |
| Identity | Workload Identity | Secure application-to-Azure authentication |
| Application exposure | Kubernetes LoadBalancer | Direct public access for API testing |
| Deployment | Kubernetes YAML | Demonstrates native Kubernetes resources |
| CI/CD | Separate Azure DevOps pipelines | Independent infrastructure and application lifecycles |
| Testing | Postman and Azure Portal | API validation and data persistence verification |

### 22.2 Intentionally excluded components

The project does not include:

- Three-tier application architecture.
- Microservices.
- Multiple AKS node pools.
- Helm-based application deployment.
- Argo CD or GitOps.
- Service mesh.
- Advanced ingress configuration.
- Complex monitoring infrastructure.
- Production-grade API gateway architecture.

These components are outside the intended scope.

### 22.3 Scope boundary

The focus is on:

- Modular Terraform.
- Azure infrastructure provisioning.
- Terraform remote state and OIDC authentication.
- AKS provisioning.
- ACR integration.
- C# application development.
- Docker containerization.
- Kubernetes deployment.
- Public LoadBalancer exposure.
- Microsoft Entra Workload Identity.
- Azure Table Storage integration.
- Azure RBAC.
- Azure DevOps infrastructure and application pipelines.
- Application CRUD testing.
- Independent cleanup workflows.

## 23. Learning Outcomes

This project demonstrates practical implementation of the following concepts.

### 23.1 Terraform and Azure infrastructure

- Modular Terraform design.
- Terraform root modules and reusable modules.
- Azure resource provisioning.
- Terraform remote state.
- OIDC authentication.
- Azure DevOps infrastructure deployment.
- Terraform plan and apply approvals.
- Terraform cleanup workflows.

### 23.2 Azure Kubernetes Service

- AKS cluster provisioning.
- Azure CNI Overlay networking.
- AKS OIDC issuer.
- Kubernetes node pool configuration.
- Kubernetes Deployment.
- Kubernetes ServiceAccount.
- Kubernetes LoadBalancer Service.
- Pod health probes.
- Kubernetes rollout verification.
- Kubernetes RBAC integration.

### 23.3 Containers

- ASP.NET Core application containerization.
- Multi-stage Docker builds.
- .NET SDK and runtime images.
- Container image tagging.
- ACR image publishing.
- Kubernetes image deployment.

### 23.4 Microsoft Entra Workload Identity

- User-Assigned Managed Identity.
- AKS OIDC issuer.
- Federated Identity Credential.
- Kubernetes ServiceAccount federation.
- Workload Identity Pod configuration.
- `DefaultAzureCredential`.
- Azure Storage data-plane RBAC.
- Secure application-to-Azure authentication.

### 23.5 Azure Table Storage

- Azure Storage Account provisioning.
- Azure Table Storage table creation.
- Table entity structure.
- PartitionKey and RowKey.
- Entity creation.
- Entity retrieval.
- Entity update.
- Entity deletion.
- Storage persistence verification.

### 23.6 Azure DevOps

- Azure Repos Git.
- Feature-branch workflow.
- Pull request validation.
- Terraform smoke testing.
- Terraform plan artifact.
- Environment-based approvals.
- Infrastructure deployment pipeline.
- Infrastructure cleanup pipeline.
- Independent application deployment pipeline.
- Independent application cleanup pipeline.

### 23.7 Application testing

- Kubernetes workload verification.
- Public endpoint verification.
- Health endpoint testing.
- Postman API testing.
- POST, GET, PUT, and DELETE operations.
- Azure Portal Storage Browser verification.
- End-to-end application and storage integration testing.

## 24. Project Summary

The project combines modular Terraform infrastructure provisioning with a containerized C# To-Do application running on Azure Kubernetes Service.

Terraform provisions the Resource Group, networking, AKS cluster, Azure Container Registry, Azure Storage Account, Table Storage, and identity configuration.

The ASP.NET Core application is containerized using Docker, published to Azure Container Registry, and deployed to AKS using Kubernetes YAML manifests.

The application is exposed through a Kubernetes LoadBalancer Service and provides REST API endpoints for creating, retrieving, updating, and deleting To-Do items.

Azure Table Storage provides persistent application data storage.

Microsoft Entra Workload Identity provides secure application authentication through a User-Assigned Managed Identity and Federated Identity Credential. The application accesses Table Storage using Azure Identity rather than embedded storage credentials.

Azure DevOps manages the infrastructure and application through six independent YAML pipelines:

1. Terraform PR Validation.
2. Terraform Deployment.
3. Terraform Smoke Test.
4. Terraform Cleanup.
5. Application Deployment.
6. Application Cleanup.

Infrastructure deployment follows the feature-branch, pull-request, validation, merge, Terraform plan, and approval workflow.

Application deployment is manually triggered and independent of infrastructure deployment.

Application cleanup removes the Kubernetes application resources without destroying the underlying Azure infrastructure. Terraform cleanup separately destroys the infrastructure managed by the project's Terraform state.

The deployed application was verified through Kubernetes rollout checks, the public health endpoint, Postman API requests, and Azure Portal Storage Browser.

The application successfully completed all four CRUD operations:

- POST created a To-Do item.
- GET retrieved the stored item.
- PUT updated the existing item.
- DELETE removed the item.

The resulting solution demonstrates an end-to-end Azure cloud-native application workflow using modular Terraform, Azure DevOps, AKS, Docker, Kubernetes, Microsoft Entra Workload Identity, Azure Table Storage, and C# ASP.NET Core.