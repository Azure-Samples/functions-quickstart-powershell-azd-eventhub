<!--
---
name: Azure Functions PowerShell Event Hubs Trigger using Azure Developer CLI
description: This repository contains an Azure Functions Event Hubs trigger quickstart written in PowerShell and deployed to Azure Functions Flex Consumption using the Azure Developer CLI (azd). The sample uses Event Hub trigger and output bindings to process and route messages between Event Hubs.
page_type: sample
products:
- azure-functions
- azure-event-hubs
- azure
- entra-id
urlFragment: functions-quickstart-powershell-azd-eventhub
languages:
- powershell
- bicep
- azdeveloper
---
-->

# Azure Functions Event Hubs - PowerShell

This project demonstrates an Azure Functions application written in PowerShell that processes messages from Azure Event Hubs. It includes an Event Hub trigger function that reads messages from an input Event Hub, processes them, and sends the processed messages to an output Event Hub.

## Features

- **Event Hub Trigger**: Automatically processes messages from an input Event Hub
- **Event Hub Output Binding**: Sends processed messages to an output Event Hub
- **PowerShell**: Azure Functions with PowerShell 7.4 runtime
- **Infrastructure as Code**: Complete Bicep templates for Azure resources
- **Azure Developer CLI**: Streamlined deployment with `azd`

## Architecture

```
Input Event Hub → Azure Function → Output Event Hub
                      ↓
              Application Insights
```

## Prerequisites

- [PowerShell 7.4 or later](https://docs.microsoft.com/powershell/scripting/install/installing-powershell)
- [Azure Functions Core Tools v4](https://docs.microsoft.com/azure/azure-functions/functions-run-local)
- [Azure Developer CLI (azd)](https://aka.ms/azd-install)
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- An Azure subscription

## Project Structure

```
.
├── EventHubsTrigger/
│   ├── function.json             # Event Hub trigger binding configuration
│   └── run.ps1                   # Event Hub trigger function code
├── TimerTrigger/
│   ├── function.json             # Timer trigger binding configuration
│   └── run.ps1                   # Timer trigger to generate test messages
├── infra/                        # Bicep infrastructure files
│   ├── main.bicep                # Main deployment template
│   ├── app/
│   │   ├── api.bicep             # Function App configuration
│   │   ├── eventhubs.bicep       # Event Hub resources
│   │   ├── rbac.bicep            # Role assignments
│   │   ├── vnet.bicep            # Virtual network
│   │   ├── eventhubs-PrivateEndpoint.bicep
│   │   └── storage-PrivateEndpoint.bicep
│   ├── abbreviations.json        # Resource naming conventions
│   ├── main.parameters.json      # Deployment parameters
│   └── scripts/
│       ├── postprovision.ps1
│       └── postprovision.sh
├── host.json
├── profile.ps1
├── requirements.psd1
└── azure.yaml                    # Azure Developer CLI configuration
```

## Function Logic

### EventHubsTrigger

The `EventHubsTrigger` function:
1. Receives messages from the input Event Hub (batch processing)
2. Parses and processes each message
3. Adds metadata (ID, timestamp)
4. Sends processed messages to the output Event Hub
5. Logs processing information to Application Insights

### TimerTrigger

The `TimerTrigger` function:
1. Runs every minute on a timer schedule
2. Generates 3-5 random test messages
3. Sends them to the input Event Hub to trigger the EventHubsTrigger

## Local Development

### 1. Configure Local Settings

Create or update `local.settings.json`:

```json
{
  "IsEncrypted": false,
  "Values": {
    "AzureWebJobsStorage": "UseDevelopmentStorage=true",
    "FUNCTIONS_WORKER_RUNTIME": "powershell",
    "EventHubConnection__fullyQualifiedNamespace": "<your-eventhub-namespace>.servicebus.windows.net",
    "INPUT_EVENTHUB_NAME": "input-events",
    "OUTPUT_EVENTHUB_NAME": "output-events"
  }
}
```

### 2. Run Locally

```bash
func start
```

## Deploy to Azure

### Using Azure Developer CLI (Recommended)

1. **Login to Azure**:
   ```bash
   azd auth login
   ```

2. **Initialize the environment**:
   ```bash
   azd env new
   ```
   Enter an environment name (e.g., "dev").

3. **Provision and deploy**:
   ```bash
   azd up
   ```

This command will:
- Create all Azure resources (Event Hubs, Function App, Storage, Application Insights)
- Deploy your function code
- Configure all connections and settings

### Manual Deployment

1. **Create Azure resources**:
   ```bash
   az group create --name rg-eventhubs-powershell --location eastus
   az deployment group create --resource-group rg-eventhubs-powershell --template-file infra/main.bicep
   ```

2. **Deploy function code**:
   ```bash
   func azure functionapp publish <function-app-name>
   ```

## Testing

### Send Test Messages

Use Azure CLI to send test messages to the input Event Hub:

```bash
az eventhubs eventhub message send \
  --namespace-name <your-namespace> \
  --eventhub-name input-events \
  --messages '[{"id": "1", "message": "Hello from CLI"}]'
```

### Monitor Function Execution

1. **View logs in the portal**:
   - Navigate to your Function App in Azure Portal
   - Go to "Monitor" → "Logs"

2. **View in Application Insights**:
   ```bash
   az monitor app-insights query \
     --app <app-insights-name> \
     --analytics-query "traces | where message contains 'Event hub function' | order by timestamp desc | take 20"
   ```

3. **Check output Event Hub**:
   - Verify processed messages in the output Event Hub using Azure Portal or Event Hub Explorer

## Configuration

### Environment Variables

| Variable | Description |
|----------|-------------|
| `EventHubConnection__fullyQualifiedNamespace` | Event Hub namespace (uses managed identity) |
| `INPUT_EVENTHUB_NAME` | Name of the input Event Hub |
| `OUTPUT_EVENTHUB_NAME` | Name of the output Event Hub |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | Application Insights connection string |

### Managed Identity

The Function App uses managed identity to connect to Event Hubs. The infrastructure automatically assigns the "Event Hubs Data Owner" role to both your user account and the Function App's managed identity.

## Troubleshooting

### Function not triggering
- Verify the Event Hub connection string and names
- Check Application Insights for errors
- Ensure the managed identity has the correct role assignments

### Messages not appearing in output Event Hub
- Verify the output Event Hub name in app settings
- Check function logs for processing errors
