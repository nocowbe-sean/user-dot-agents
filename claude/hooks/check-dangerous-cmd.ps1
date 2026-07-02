$json = [Console]::In.ReadToEnd()
if (-not $json) { exit 0 }

try {
    $data = $json | ConvertFrom-Json
} catch {
    exit 0
}

$cmd = $data.tool_input.command
if (-not $cmd) { exit 0 }

$patterns = @(
    # Unix 危險指令
    'rm\s+-[frRF]',
    '\bsudo\b',
    '\bdd\b',
    '\bmkfs\b',
    'diskutil\s+erase',
    'chmod\s+777',
    'chmod\s+-R\s+777',
    'git\s+reset\s+--hard',
    'git\s+push\s+--force',
    'git\s+push\s+-f\b',
    'git\s+clean\s+-f',
    'git\s+branch\s+-D',
    '\bshutdown\b',
    '\breboot\b',
    ':\s*>',
    '\btruncate\b',
    # Windows 危險指令
    'format\s+[A-Za-z]:',
    '\bdel\s+/[fFqQsS]',
    'rd\s+/[sS]',
    'rmdir\s+/[sS]',
    'reg\s+(delete|add)\b',
    'Remove-Item\b.{0,200}(-Recurse|-Force)',
    'Start-Process\b.{0,200}-Verb\s+RunAs',
    '\bFormat-Volume\b',
    '\bClear-Disk\b',
    '\bdiskpart\b',
    'icacls\b.{0,200}/grant\s+Everyone:F',
    '\btakeown\s+/f\b',
    '\bStop-Computer\b',
    '\bRestart-Computer\b',
    '\bClear-Content\b',
    'Set-Content\b.{0,200}-Value\s+\$null',
    # 下載後執行 (遠端程式碼執行)
    'Invoke-Expression.*http',
    '\biex\b.*http',
    'curl\s+.*\|\s*(bash|sh|powershell|cmd)',
    'wget\s+.*\|\s*(bash|sh|powershell|cmd)',
    # 網路傳輸指令
    '\bcurl\b',
    '\bwget\b',
    '\bInvoke-WebRequest\b',
    '\biwr\b',
    '\bInvoke-RestMethod\b',
    'irm\s+http',
    '\bftp\b'
)

foreach ($pattern in $patterns) {
    if ($cmd -match $pattern) {
        $short = $cmd.Substring(0, [Math]::Min(120, $cmd.Length))
        $output = [PSCustomObject]@{
            hookSpecificOutput = [PSCustomObject]@{
                hookEventName           = "PreToolUse"
                permissionDecision      = "deny"
                permissionDecisionReason = "危險指令已被封鎖: $short"
            }
        } | ConvertTo-Json -Compress -Depth 5
        Write-Output $output
        exit 2
    }
}

exit 0
