param($Timer, $TriggerMetadata)

Write-Host "⏰ Timer trigger function started"

# Generate 3-5 test messages
$messageCount = Get-Random -Minimum 3 -Maximum 6
$messages = @()

for ($i = 0; $i -lt $messageCount; $i++) {
    $message = @{
        id        = "msg-$([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds())-$i"
        message   = "Auto-generated test message $($i + 1) at $((Get-Date).ToUniversalTime().ToString('o'))"
        timestamp = (Get-Date).ToUniversalTime().ToString('o')
    }
    $messages += $message
    Write-Host "📝 Generated message: $($message.id)"
}

# Send messages to input Event Hub
Push-OutputBinding -Name OutputEvents -Value ($messages | ConvertTo-Json -Compress)
Write-Host "✅ Sent $($messages.Count) message(s) to input Event Hub"
