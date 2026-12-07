<#
.SYNOPSIS
    Funções base compartilhadas pelo WinSuporte (Kit Portátil de Suporte TI Windows).
    Compatível com Windows PowerShell 5.1 e PowerShell 7+.
#>

$script:PanelOutputCallback = $null
$script:PanelLogFile        = $null
$script:PanelSyncState      = $null

function Get-PanelConfig {
    param(
        [Parameter(Mandatory)]
        [string]$RootPath
    )
    $cfgPath = Join-Path $RootPath 'config.json'
    if (-not (Test-Path -LiteralPath $cfgPath)) {
        throw "Arquivo de configuração não encontrado: $cfgPath"
    }
    return (Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Test-IsAdmin {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($id)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        return $false
    }
}

function Resolve-WritableDirectory {
    param(
        [Parameter(Mandatory)]
        [string]$PreferredPath,
        [Parameter(Mandatory)]
        [string]$FallbackPath
    )
    foreach ($candidate in @($PreferredPath, $FallbackPath)) {
        if (-not $candidate) { continue }
        try {
            if (-not (Test-Path -LiteralPath $candidate)) {
                New-Item -ItemType Directory -Path $candidate -Force -ErrorAction Stop | Out-Null
            }
            $probe = Join-Path $candidate ('.write_test_{0}.tmp' -f ([Guid]::NewGuid().ToString('N')))
            [IO.File]::WriteAllText($probe, 'ok')
            Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
            return $candidate
        } catch {
            continue
        }
    }
    return $env:TEMP
}

function Initialize-PanelLog {
    param(
        [Parameter(Mandatory)]
        [string]$RootPath,
        [Parameter(Mandatory)]
        $Config
    )
    $preferred = Join-Path $RootPath 'Logs'
    $fallback  = if ($Config.FallbackLogDir) { $Config.FallbackLogDir } else { 'C:\ProgramData\WinSuporte\Logs' }
    $logDir    = Resolve-WritableDirectory -PreferredPath $preferred -FallbackPath $fallback
    $logFile   = Join-Path $logDir "$($env:COMPUTERNAME).log"
    $script:PanelLogFile = $logFile
    return $logFile
}

function Resolve-ReportDirectory {
    param(
        [Parameter(Mandatory)]
        [string]$RootPath,
        [Parameter(Mandatory)]
        $Config
    )
    $preferred = Join-Path $RootPath 'Relatorios'
    $fallback  = if ($Config.FallbackReportDir) { $Config.FallbackReportDir } else { 'C:\ProgramData\WinSuporte\Relatorios' }
    return (Resolve-WritableDirectory -PreferredPath $preferred -FallbackPath $fallback)
}

function Write-PanelLog {
    param(
        [Parameter(Mandatory)]
        [string]$Action,
        [ValidateSet('INFO', 'OK', 'AVISO', 'ALERTA', 'ERRO')]
        [string]$Status = 'OK',
        [string]$LogFile = $script:PanelLogFile
    )
    if (-not $LogFile) { return }
    try {
        $stamp = Get-Date -Format 'dd/MM/yyyy HH:mm:ss'
        $line  = "[$stamp] [$Status] PC: $($env:COMPUTERNAME) | Usuario: $($env:USERDOMAIN)\$($env:USERNAME) | $Action"
        Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch { }
}

function Set-PanelOutputContext {
    param(
        [scriptblock]$Callback,
        [string]$LogFile,
        $SyncState
    )
    $script:PanelOutputCallback = $Callback
    if ($LogFile) { $script:PanelLogFile = $LogFile }
    $script:PanelSyncState = $SyncState
}

function Write-PanelOutput {
    param(
        [AllowEmptyString()]
        [string]$Message = '',
        [ValidateSet('TEXT', 'TITLE', 'INFO', 'OK', 'AVISO', 'ERRO', 'CMD', 'MUTED')]
        [string]$Level = 'TEXT'
    )
    if ($script:PanelOutputCallback) {
        & $script:PanelOutputCallback $Message $Level
        return
    }

    $color = switch ($Level) {
        'TITLE' { 'Cyan' }
        'INFO'  { 'Cyan' }
        'OK'    { 'Green' }
        'AVISO' { 'Yellow' }
        'ERRO'  { 'Red' }
        'CMD'   { 'DarkGray' }
        'MUTED' { 'DarkGray' }
        default { 'Gray' }
    }
    Write-Host $Message -ForegroundColor $color
}

function ConvertFrom-HexColor {
    param([string]$Hex)
    if (-not $Hex) { return [System.Drawing.Color]::White }
    $clean = $Hex.Trim().TrimStart('#')
    if ($clean.Length -eq 6) {
        $r = [Convert]::ToInt32($clean.Substring(0, 2), 16)
        $g = [Convert]::ToInt32($clean.Substring(2, 2), 16)
        $b = [Convert]::ToInt32($clean.Substring(4, 2), 16)
        return [System.Drawing.Color]::FromArgb($r, $g, $b)
    }
    return [System.Drawing.Color]::White
}

function Format-ByteSize {
    param([double]$Bytes)
    if ($Bytes -ge 1TB) { return ('{0:N2} TB' -f ($Bytes / 1TB)) }
    if ($Bytes -ge 1GB) { return ('{0:N2} GB' -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ('{0:N1} MB' -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ('{0:N1} KB' -f ($Bytes / 1KB)) }
    return ('{0:N0} B' -f $Bytes)
}

function Get-ActiveUserContext {
    <#
    .SYNOPSIS
        Descobre o usuário real logado na sessão interativa (mesmo quando elevado como Admin).
    #>
    $sessionUser = $null
    try {
        $sessionUser = (Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName
    } catch { }

    if (-not $sessionUser) {
        try {
            $exp = Get-Process -Name explorer -IncludeUserName -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($exp) { $sessionUser = $exp.UserName }
        } catch { }
    }

    $profilePath = $null
    $shortName   = $env:USERNAME
    if ($sessionUser) {
        $shortName = $sessionUser.Split('\')[-1]
        try {
            $escaped = [regex]::Escape($shortName)
            $profilePath = Get-CimInstance -ClassName Win32_UserProfile -ErrorAction SilentlyContinue |
                Where-Object { $_.LocalPath -match "\\$escaped(\.|$)" } |
                Select-Object -First 1 -ExpandProperty LocalPath
        } catch { }
    }

    if (-not $profilePath -or -not (Test-Path -LiteralPath $profilePath)) {
        $profilePath = $env:USERPROFILE
    }

    return [pscustomobject]@{
        FullUserName = if ($sessionUser) { $sessionUser } else { "$($env:USERDOMAIN)\$($env:USERNAME)" }
        ShortName    = $shortName
        ProfilePath  = $profilePath
        IsDifferent  = ($profilePath -ne $env:USERPROFILE)
    }
}

function Test-TcpPort {
    param(
        [Parameter(Mandatory)]
        [string]$ComputerName,
        [Parameter(Mandatory)]
        [int]$Port,
        [int]$TimeoutMs = 2500
    )
    $client = $null
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar    = $client.BeginConnect($ComputerName, $Port, $null, $null)
        $ok     = $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        if ($ok -and $client.Connected) {
            $client.EndConnect($iar)
            return $true
        }
        return $false
    } catch {
        return $false
    } finally {
        if ($client) { try { $client.Close() } catch { } }
    }
}

function Get-AntivirusProducts {
    <#
    .SYNOPSIS
        Consulta todos os antivírus/EDR registrados no Windows Security Center.
    #>
    $results = @()
    try {
        $avList = @(Get-CimInstance -Namespace 'root\SecurityCenter2' -ClassName 'AntiVirusProduct' -ErrorAction SilentlyContinue)
        foreach ($av in $avList) {
            $hex = '{0:X6}' -f ([int]$av.productState)
            $enabledByte = $hex.Substring(2, 2)
            $defsByte    = $hex.Substring(4, 2)
            $isEnabled   = ($enabledByte -in '10', '11')
            $isUpdated   = ($defsByte -eq '00')
            $results += [pscustomobject]@{
                Name      = $av.displayName
                Enabled   = $isEnabled
                Updated   = $isUpdated
                StateHex  = "0x$hex"
            }
        }
    } catch { }
    return $results
}

function Get-MachineSummary {
    param($Config)

    $hostname   = $env:COMPUTERNAME
    $domain     = $env:USERDOMAIN
    $partDomain = $false
    $osCaption  = 'Windows'
    $uptimeText = '-'
    $ipv4       = 'Sem IP'
    $avText     = 'Não detectado'
    $avOk       = $false

    try {
        $cs = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
        if ($cs) {
            $partDomain = [bool]$cs.PartOfDomain
            $domain     = $cs.Domain
        }
    } catch { }

    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue
        if ($os) {
            $osCaption = ($os.Caption -replace '^Microsoft\s+', '').Trim()
            $up = (Get-Date) - $os.LastBootUpTime
            $uptimeText = '{0}d {1:00}h {2:00}m' -f [int]$up.TotalDays, $up.Hours, $up.Minutes
        }
    } catch { }

    try {
        $ip = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object {
                $_.IPAddress -notlike '127.*' -and
                $_.IPAddress -notlike '169.254.*' -and
                $_.InterfaceAlias -notlike '*Loopback*' -and
                $_.InterfaceAlias -notlike '*vEthernet*'
            } |
            Sort-Object -Property InterfaceMetric |
            Select-Object -First 1 -ExpandProperty IPAddress
        if ($ip) { $ipv4 = $ip }
    } catch { }

    $avs = @(Get-AntivirusProducts)
    if ($avs.Count -gt 0) {
        $active = $avs | Where-Object { $_.Enabled } | Select-Object -First 1
        if ($active) {
            $avOk   = $true
            $avText = "$($active.Name) (Ativo)"
        } else {
            $avText = "$($avs[0].Name) (Inativo)"
        }
    }

    $userCtx = Get-ActiveUserContext

    return [pscustomobject]@{
        Hostname       = $hostname
        ActiveUser     = $userCtx.FullUserName
        CurrentProcess = "$($env:USERDOMAIN)\$($env:USERNAME)"
        Domain         = $domain
        PartOfDomain   = $partDomain
        IPv4           = $ipv4
        OSCaption      = $osCaption
        Uptime         = $uptimeText
        AntivirusText  = $avText
        AntivirusOk    = $avOk
        IsAdmin        = (Test-IsAdmin)
    }
}

function Invoke-NativeCommand {
    <#
    .SYNOPSIS
        Executa um comando nativo do Windows com streaming de saída em tempo real,
        decodificação OEM correta (pt-BR) e suporte a cancelamento pelo painel.
    #>
    param(
        [Parameter(Mandatory)]
        [string]$FilePath,
        [string]$Arguments = '',
        [string]$WorkingDirectory = ''
    )

    Write-PanelOutput ("> $FilePath $Arguments").Trim() 'CMD'

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = $FilePath
    $psi.Arguments              = $Arguments
    $psi.UseShellExecute        = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    $psi.CreateNoWindow         = $true
    if ($WorkingDirectory -and (Test-Path -LiteralPath $WorkingDirectory)) {
        $psi.WorkingDirectory = $WorkingDirectory
    }

    try {
        $oemCodePage = [Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage
        $oemEnc = [System.Text.Encoding]::GetEncoding($oemCodePage)
        $psi.StandardOutputEncoding = $oemEnc
        $psi.StandardErrorEncoding  = $oemEnc
    } catch { }

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi

    [void]$proc.Start()

    $outTask = $proc.StandardOutput.ReadLineAsync()
    $errTask = $proc.StandardError.ReadLineAsync()

    while ($true) {
        $hadData = $false

        if ($outTask -and $outTask.IsCompleted) {
            if ($outTask.IsFaulted -or $outTask.IsCanceled) {
                $outTask = $null
            } else {
                $val = $outTask.Result
                if ($null -ne $val) {
                    $clean = $val -replace "`0", ''
                    if ($clean.Trim().Length -gt 0) { Write-PanelOutput $clean 'TEXT' }
                    $outTask = $proc.StandardOutput.ReadLineAsync()
                    $hadData = $true
                } else {
                    $outTask = $null
                }
            }
        }

        if ($errTask -and $errTask.IsCompleted) {
            if ($errTask.IsFaulted -or $errTask.IsCanceled) {
                $errTask = $null
            } else {
                $val = $errTask.Result
                if ($null -ne $val) {
                    $clean = $val -replace "`0", ''
                    if ($clean.Trim().Length -gt 0) { Write-PanelOutput $clean 'AVISO' }
                    $errTask = $proc.StandardError.ReadLineAsync()
                    $hadData = $true
                } else {
                    $errTask = $null
                }
            }
        }

        if ($script:PanelSyncState -and $script:PanelSyncState.CancelRequested) {
            try {
                if (-not $proc.HasExited) {
                    $proc.Kill()
                }
            } catch { }
            Write-PanelOutput 'Execução cancelada pelo técnico.' 'AVISO'
            try { $proc.Dispose() } catch { }
            return -1
        }

        if (-not $outTask -and -not $errTask -and $proc.HasExited) {
            break
        }

        if (-not $hadData) {
            Start-Sleep -Milliseconds 60
        }
    }

    $proc.WaitForExit()
    $code = $proc.ExitCode
    $proc.Dispose()
    return $code
}
