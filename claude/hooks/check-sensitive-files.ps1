$json = [Console]::In.ReadToEnd()
if (-not $json) { exit 0 }

try {
    $data = $json | ConvertFrom-Json
} catch {
    exit 0
}

$filePath = $data.tool_input.file_path
if (-not $filePath) { exit 0 }

$normalizedPath = $filePath.Replace('/', '\').ToLower()
$homeDir = $env:USERPROFILE.ToLower()

$sensitivePatterns = @(
    '\\\.env$',
    '\\\.env\.',
    '\\\.ssh\\',
    '\\\.aws\\',
    'id_rsa',
    'id_ed25519',
    '\.pem$',
    '\.key$',
    '\.p12$',
    '\.pfx$',
    'credentials',
    'secrets\.',
    'password',
    'passwd'
)

$claudeSettingsPatterns = @(
    [regex]::Escape($homeDir + '\.claude\settings.json'),
    [regex]::Escape($homeDir + '\.claude\settings.local.json')
)

$matched = $false
$reason = ""

foreach ($pattern in $sensitivePatterns) {
    if ($normalizedPath -match $pattern) {
        $matched = $true
        $reason = "偵測到敏感檔案寫入: $filePath"
        break
    }
}

if (-not $matched) {
    foreach ($pattern in $claudeSettingsPatterns) {
        if ($normalizedPath -match $pattern) {
            $matched = $true
            $reason = "嘗試修改 Claude 設定檔: $filePath"
            break
        }
    }
}

if ($matched) {
    $output = [PSCustomObject]@{
        hookSpecificOutput = [PSCustomObject]@{
            hookEventName           = "PreToolUse"
            permissionDecision      = "ask"
            permissionDecisionReason = $reason
        }
    } | ConvertTo-Json -Compress -Depth 5
    Write-Output $output
    exit 2
}

exit 0
