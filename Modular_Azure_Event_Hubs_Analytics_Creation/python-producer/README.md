
# Azure Event Hubs - Python Telemetry Producer

## Overview

A locally running Python application that generates simulated machine telemetry and publishes events to Azure Event Hubs.

This application is part of the Azure Event Hubs and Stream Analytics learning project.

## Architecture

Local Python Producer → Azure Event Hubs → Azure Stream Analytics → Azure Blob Storage

## Technologies

- Python
- Azure Event Hubs
- Azure Identity
- Microsoft Entra ID authentication

## Prerequisites

- Python 3.10 or later
- Azure CLI
- Access to the Azure Event Hubs namespace
- Azure Event Hubs Data Sender role on the namespace

## Configuration

The application connects to:

- Namespace: evh-ns-telemetry-dev
- Event Hub: eh-machine-telemetry

Authentication uses DefaultAzureCredential and the signed-in Azure CLI identity.

## Setup

### 1. Sign in to Azure

```powershell
az login
```

Verify the active account:

```powershell
az account show
```

### 2. Create a virtual environment

```powershell
python -m venv .venv
```

Activate it:

```powershell
.\.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```powershell
pip install -r requirements.txt
```

### 4. Run the producer

```powershell
python producer.py
```

The application generates machine telemetry every five seconds and sends it to Azure Event Hubs.

Press Ctrl+C to stop the producer.

## Sample Event

```json
{
  "deviceId": "machine-001",
  "temperature": 72.5,
  "humidity": 45.2,
  "timestamp": "2026-12-02T10:30:00+00:00"
}
```

## Security

- Uses Microsoft Entra ID authentication.
- Does not store Event Hubs connection strings or credentials.
- Uses the Azure CLI authenticated identity.
- Requires Azure Event Hubs Data Sender permissions.
