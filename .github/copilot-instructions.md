# Azure Functions PowerShell - Event Hubs Project

This is a PowerShell Azure Functions project with Event Hubs trigger and output binding.

## Project Structure
- `EventHubsTrigger/` and `TimerTrigger/` - Azure Functions code (each function in its own folder with `function.json` and `run.ps1`)
- `infra/` - Bicep infrastructure files

## Development Guidelines
- Use PowerShell 7.4 for all function code
- Follow Azure Functions PowerShell programming model with function.json bindings
- Use Bicep for infrastructure as code
