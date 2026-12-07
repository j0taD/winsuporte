<#
.SYNOPSIS
    WinSuporte - Kit Portátil de Suporte TI Windows (Interface Gráfica).

    Centraliza 40 rotinas universais de diagnóstico, manutenção, rede, Active Directory,
    Entra ID, segurança, Office, impressão, hardware e relatórios técnicos — pronto para
    rodar em qualquer empresa ou cliente sem dependências externas.

    Personalizações opcionais por empresa/cliente ficam em config.json (mesma pasta).

.PARAMETER Preview
    Abre o painel apenas para visualização, sem exigir elevação de Administrador.

.PARAMETER SnapshotPath
    Renderiza o painel, salva uma captura PNG no caminho informado e fecha.
#>
[CmdletBinding()]
param(
    [switch]$Preview,
    [string]$SnapshotPath
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$RootPath = $PSScriptRoot
. (Join-Path $RootPath 'Modules\Core.ps1')
. (Join-Path $RootPath 'Modules\Actions.ps1')

$Config = Get-PanelConfig -RootPath $RootPath

# --- Elevação automática para Administrador ----------------------------------
if (-not (Test-IsAdmin) -and -not $Preview) {
    try {
        Start-Process -FilePath 'powershell.exe' -Verb RunAs `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`""
    } catch {
        [System.Windows.Forms.MessageBox]::Show(
            "A elevação para Administrador foi cancelada.`n`nExecute Iniciar.bat como Administrador para utilizar todas as rotinas do WinSuporte.",
            $Config.PanelTitle, 'OK', 'Warning'
        ) | Out-Null
    }
    exit
}

# --- Instância única ---------------------------------------------------------
$mutex = New-Object System.Threading.Mutex($false, 'Global\WinSuporteToolkit')
if (-not $Preview -and -not $mutex.WaitOne(0)) {
    [System.Windows.Forms.MessageBox]::Show(
        'O WinSuporte já está aberto neste computador.',
        $Config.PanelTitle, 'OK', 'Information'
    ) | Out-Null
    exit
}

$LogFile = Initialize-PanelLog -RootPath $RootPath -Config $Config
Write-PanelLog -Action 'WinSuporte (GUI) aberto' -Status 'INFO' -LogFile $LogFile

# --- Paleta Dark Slate + Cyan (configurável em config.json) ------------------
$T = $Config.Theme
$Colors = @{
    Primary       = ConvertFrom-HexColor $T.Primary
    PrimaryHover  = ConvertFrom-HexColor $T.PrimaryHover
    PrimaryDark   = ConvertFrom-HexColor $T.PrimaryDark
    BgMain        = ConvertFrom-HexColor $T.BgMain
    BgSidebar     = ConvertFrom-HexColor $T.BgSidebar
    BgSurface     = ConvertFrom-HexColor $T.BgSurface
    BgCard        = ConvertFrom-HexColor $T.BgCard
    BgCardHover   = ConvertFrom-HexColor $T.BgCardHover
    BgConsole     = [System.Drawing.Color]::FromArgb(8, 12, 20)
    Border        = ConvertFrom-HexColor $T.Border
    TextPrimary   = ConvertFrom-HexColor $T.TextPrimary
    TextSecondary = ConvertFrom-HexColor $T.TextSecondary
    TextMuted     = ConvertFrom-HexColor $T.TextMuted
    Success       = ConvertFrom-HexColor $T.Success
    Warning       = ConvertFrom-HexColor $T.Warning
    Error         = ConvertFrom-HexColor $T.Error
    Info          = ConvertFrom-HexColor $T.Info
    Danger        = [System.Drawing.Color]::FromArgb(185, 28, 28)
    DangerHover   = [System.Drawing.Color]::FromArgb(220, 38, 38)
}

$FontTitle    = New-Object System.Drawing.Font('Segoe UI Semibold', 14)
$FontSection  = New-Object System.Drawing.Font('Segoe UI Semibold', 11.5)
$FontBase     = New-Object System.Drawing.Font('Segoe UI', 9.25)
$FontBold     = New-Object System.Drawing.Font('Segoe UI Semibold', 9.25)
$FontSmall    = New-Object System.Drawing.Font('Segoe UI', 8.25)
$FontBadge    = New-Object System.Drawing.Font('Segoe UI Semibold', 7.5)
$FontConsole  = New-Object System.Drawing.Font('Consolas', 9)

# --- Estado compartilhado entre UI e Worker ----------------------------------
$Sync = [hashtable]::Synchronized(@{
    Queue           = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
    Running         = $false
    CancelRequested = $false
    CurrentAction   = ''
    LastStatus      = 'Pronto'
})

$script:WorkerPS          = $null
$script:WorkerHandle      = $null
$script:SelectedCatId     = 'sistema'
$script:Categories        = Get-SupportCategories
$script:Catalog           = Get-SupportActionCatalog
$script:CatButtons        = @{}
$script:SearchText        = ''
$script:SearchPlaceholder = 'Buscar rotina (ex: DNS, Office, AD)...'

# =============================================================================
#  CONSTRUÇÃO DA JANELA PRINCIPAL
# =============================================================================
$form = New-Object System.Windows.Forms.Form
$form.Text            = if ($Preview) { "$($Config.PanelTitle)  [VISUALIZAÇÃO]" } else { $Config.PanelTitle }
$form.ClientSize      = New-Object System.Drawing.Size(1140, 740)
$form.MinimumSize     = New-Object System.Drawing.Size(1020, 660)
$form.StartPosition   = 'CenterScreen'
$form.BackColor       = $Colors.BgMain
$form.ForeColor       = $Colors.TextPrimary
$form.Font            = $FontBase

# --- 1. Cabeçalho ------------------------------------------------------------
$header = New-Object System.Windows.Forms.Panel
$header.Dock      = 'Top'
$header.Height    = 78
$header.BackColor = $Colors.BgSidebar

$headerAccent = New-Object System.Windows.Forms.Panel
$headerAccent.Dock      = 'Bottom'
$headerAccent.Height    = 2
$headerAccent.BackColor = $Colors.Primary
$header.Controls.Add($headerAccent)

# Emblema WS (ou assets\logo.png opcional)
$logoBox = New-Object System.Windows.Forms.Panel
$logoBox.SetBounds(18, 15, 56, 44)
$logoBox.BackColor = $Colors.Primary
$logoPath = Join-Path $RootPath 'assets\logo.png'
if (Test-Path -LiteralPath $logoPath) {
    $pic = New-Object System.Windows.Forms.PictureBox
    $pic.Dock = 'Fill'
    $pic.SizeMode = 'Zoom'
    $pic.BackColor = $Colors.BgSidebar
    $pic.Image = [System.Drawing.Image]::FromFile($logoPath)
    $logoBox.BackColor = $Colors.BgSidebar
    $logoBox.Controls.Add($pic)
} else {
    $logoBox.Add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = 'Center'
        $sf.LineAlignment = 'Center'
        $fLogo = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Bold)
        $rect = New-Object System.Drawing.RectangleF(0, 0, $sender.Width, $sender.Height)
        $g.DrawString($Config.ShortName, $fLogo, [System.Drawing.Brushes]::White, $rect, $sf)
        $fLogo.Dispose()
        $sf.Dispose()
    })
}

$brandLine = if ($Config.CustomEnvironment.CompanyName) {
    "$($Config.CustomEnvironment.CompanyName)  •  v$($Config.Version)"
} else {
    "$($Config.Subtitle)  •  v$($Config.Version)"
}

$lblAppTitle = New-Object System.Windows.Forms.Label
$lblAppTitle.Text      = $Config.AppName.ToUpper()
$lblAppTitle.Font      = $FontTitle
$lblAppTitle.ForeColor = $Colors.TextPrimary
$lblAppTitle.SetBounds(86, 14, 340, 26)

$lblAppSub = New-Object System.Windows.Forms.Label
$lblAppSub.Text      = $brandLine
$lblAppSub.Font      = $FontSmall
$lblAppSub.ForeColor = $Colors.TextSecondary
$lblAppSub.SetBounds(88, 42, 360, 18)

# Painel de telemetria da máquina à direita
$telemetryPanel = New-Object System.Windows.Forms.Panel
$telemetryPanel.Dock      = 'Right'
$telemetryPanel.Width     = 570
$telemetryPanel.BackColor = $Colors.BgSidebar

$lblInfoLine1 = New-Object System.Windows.Forms.Label
$lblInfoLine1.Font      = $FontBold
$lblInfoLine1.ForeColor = $Colors.TextPrimary
$lblInfoLine1.TextAlign = 'MiddleRight'
$lblInfoLine1.SetBounds(6, 14, 464, 22)

$lblInfoLine2 = New-Object System.Windows.Forms.Label
$lblInfoLine2.Font      = $FontSmall
$lblInfoLine2.ForeColor = $Colors.TextSecondary
$lblInfoLine2.TextAlign = 'MiddleRight'
$lblInfoLine2.SetBounds(6, 40, 464, 20)

$btnRefreshInfo = New-Object System.Windows.Forms.Button
$btnRefreshInfo.Text      = 'Atualizar'
$btnRefreshInfo.Font      = $FontSmall
$btnRefreshInfo.FlatStyle = 'Flat'
$btnRefreshInfo.BackColor = $Colors.BgCard
$btnRefreshInfo.ForeColor = $Colors.TextPrimary
$btnRefreshInfo.FlatAppearance.BorderColor = $Colors.Border
$btnRefreshInfo.FlatAppearance.MouseOverBackColor = $Colors.BgCardHover
$btnRefreshInfo.Cursor    = [System.Windows.Forms.Cursors]::Hand
$btnRefreshInfo.SetBounds(478, 22, 78, 30)

$telemetryPanel.Controls.AddRange(@($lblInfoLine1, $lblInfoLine2, $btnRefreshInfo))
$header.Controls.AddRange(@($logoBox, $lblAppTitle, $lblAppSub, $telemetryPanel))

# --- 2. Rodapé ---------------------------------------------------------------
$footer = New-Object System.Windows.Forms.Panel
$footer.Dock      = 'Bottom'
$footer.Height    = 28
$footer.BackColor = $Colors.BgSidebar

$footerBorder = New-Object System.Windows.Forms.Panel
$footerBorder.Dock      = 'Top'
$footerBorder.Height    = 1
$footerBorder.BackColor = $Colors.Border
$footer.Controls.Add($footerBorder)

$lblFooterLeft = New-Object System.Windows.Forms.Label
$lblFooterLeft.Dock      = 'Left'
$lblFooterLeft.Width     = 760
$lblFooterLeft.Font      = $FontSmall
$lblFooterLeft.ForeColor = $Colors.TextMuted
$lblFooterLeft.TextAlign = 'MiddleLeft'
$lblFooterLeft.Padding   = New-Object System.Windows.Forms.Padding(14, 0, 0, 0)
$lblFooterLeft.Text      = "Log ativo: $LogFile"

$lblFooterRight = New-Object System.Windows.Forms.Label
$lblFooterRight.Dock      = 'Right'
$lblFooterRight.Width     = 340
$lblFooterRight.Font      = $FontSmall
$lblFooterRight.ForeColor = $Colors.TextMuted
$lblFooterRight.TextAlign = 'MiddleRight'
$lblFooterRight.Padding   = New-Object System.Windows.Forms.Padding(0, 0, 14, 0)
$lblFooterRight.Text      = if (Test-IsAdmin) { "Privilégio: Administrador  |  $($Config.AppName)" } else { "Privilégio: Visualização  |  $($Config.AppName)" }

$footer.Controls.AddRange(@($lblFooterLeft, $lblFooterRight))

# --- 3. Sidebar Esquerda -----------------------------------------------------
$sidebar = New-Object System.Windows.Forms.Panel
$sidebar.Dock      = 'Left'
$sidebar.Width     = 236
$sidebar.BackColor = $Colors.BgSidebar

$sideBorder = New-Object System.Windows.Forms.Panel
$sideBorder.Dock      = 'Right'
$sideBorder.Width     = 1
$sideBorder.BackColor = $Colors.Border
$sidebar.Controls.Add($sideBorder)

# Campo de busca
$searchWrap = New-Object System.Windows.Forms.Panel
$searchWrap.SetBounds(12, 12, 211, 30)
$searchWrap.BackColor = $Colors.BgSurface
$searchWrap.Add_Paint({
    param($sender, $e)
    $pen = New-Object System.Drawing.Pen($Colors.Border, 1)
    $e.Graphics.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
    $pen.Dispose()
})

$txtSearch = New-Object System.Windows.Forms.TextBox
$txtSearch.BorderStyle = 'None'
$txtSearch.BackColor   = $Colors.BgSurface
$txtSearch.ForeColor   = $Colors.TextMuted
$txtSearch.Font        = $FontSmall
$txtSearch.Text        = $script:SearchPlaceholder
$txtSearch.SetBounds(8, 7, 195, 18)
$searchWrap.Controls.Add($txtSearch)
$sidebar.Controls.Add($searchWrap)

$lblNavHdr = New-Object System.Windows.Forms.Label
$lblNavHdr.Text      = 'CATEGORIAS'
$lblNavHdr.Font      = $FontBadge
$lblNavHdr.ForeColor = $Colors.TextMuted
$lblNavHdr.SetBounds(14, 52, 200, 16)
$sidebar.Controls.Add($lblNavHdr)

$navFlow = New-Object System.Windows.Forms.FlowLayoutPanel
$navFlow.FlowDirection = 'TopDown'
$navFlow.WrapContents  = $false
$navFlow.AutoScroll    = $true
$navFlow.BackColor     = $Colors.BgSidebar
$navFlow.Anchor        = 'Top, Bottom, Left'
$navFlow.SetBounds(8, 72, 220, 380)
$sidebar.Controls.Add($navFlow)

# Seção de Atalhos Rápidos TI
$quickPanel = New-Object System.Windows.Forms.Panel
$quickPanel.Dock      = 'Bottom'
$quickPanel.Height    = 176
$quickPanel.BackColor = $Colors.BgSidebar

$quickTopLine = New-Object System.Windows.Forms.Panel
$quickTopLine.Dock      = 'Top'
$quickTopLine.Height    = 1
$quickTopLine.BackColor = $Colors.Border
$quickPanel.Controls.Add($quickTopLine)

$lblQuick = New-Object System.Windows.Forms.Label
$lblQuick.Text      = 'ATALHOS RÁPIDOS TI'
$lblQuick.Font      = $FontBadge
$lblQuick.ForeColor = $Colors.TextMuted
$lblQuick.SetBounds(14, 10, 200, 16)
$quickPanel.Controls.Add($lblQuick)

function New-QuickButton {
    param([string]$Text, [int]$X, [int]$Y, [int]$W, [scriptblock]$OnClick, [switch]$Danger)
    $b = New-Object System.Windows.Forms.Button
    $b.Text      = $Text
    $b.Font      = $FontSmall
    $b.FlatStyle = 'Flat'
    $b.BackColor = if ($Danger) { $Colors.Danger } else { $Colors.BgCard }
    $b.ForeColor = $Colors.TextPrimary
    $b.FlatAppearance.BorderColor = if ($Danger) { $Colors.DangerHover } else { $Colors.Border }
    $b.FlatAppearance.MouseOverBackColor = if ($Danger) { $Colors.DangerHover } else { $Colors.BgCardHover }
    $b.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $b.SetBounds($X, $Y, $W, 28)
    $b.Add_Click($OnClick)
    $quickPanel.Controls.Add($b)
    return $b
}

[void](New-QuickButton -Text 'CMD Admin'   -X 12  -Y 32  -W 102 -OnClick { Start-Process 'cmd.exe' })
[void](New-QuickButton -Text 'PowerShell'  -X 120 -Y 32  -W 102 -OnClick { Start-Process 'powershell.exe' })
[void](New-QuickButton -Text 'Eventos'     -X 12  -Y 66  -W 102 -OnClick { Start-Process 'eventvwr.msc' })
[void](New-QuickButton -Text 'Serviços'    -X 120 -Y 66  -W 102 -OnClick { Start-Process 'services.msc' })
[void](New-QuickButton -Text 'Task Mgr'    -X 12  -Y 100 -W 102 -OnClick { Start-Process 'taskmgr.exe' })
[void](New-QuickButton -Text 'Pasta Logs'  -X 120 -Y 100 -W 102 -OnClick { Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$(Split-Path $LogFile -Parent)`"" })
[void](New-QuickButton -Text 'Reiniciar Computador' -X 12 -Y 136 -W 210 -Danger -OnClick {
    if ($Preview) {
        [System.Windows.Forms.MessageBox]::Show('Modo visualização: reinício desabilitado.', $Config.PanelTitle, 'OK', 'Information') | Out-Null
        return
    }
    $r = [System.Windows.Forms.MessageBox]::Show('Deseja reiniciar este computador agora?', $Config.PanelTitle, 'YesNo', 'Question')
    if ($r -eq 'Yes') {
        Write-PanelLog -Action 'Reinício do computador solicitado pelo painel' -Status 'AVISO' -LogFile $LogFile
        Restart-Computer -Force
    }
})

$sidebar.Controls.Add($quickPanel)

# --- 4. Área Principal Direita (Cards + Console) -----------------------------
$mainArea = New-Object System.Windows.Forms.Panel
$mainArea.Dock      = 'Fill'
$mainArea.BackColor = $Colors.BgMain

$consoleContainer = New-Object System.Windows.Forms.Panel
$consoleContainer.Dock      = 'Bottom'
$consoleContainer.Height    = 255
$consoleContainer.BackColor = $Colors.BgConsole

$consoleTopBorder = New-Object System.Windows.Forms.Panel
$consoleTopBorder.Dock      = 'Top'
$consoleTopBorder.Height    = 1
$consoleTopBorder.BackColor = $Colors.Border
$consoleContainer.Controls.Add($consoleTopBorder)

$consoleBar = New-Object System.Windows.Forms.Panel
$consoleBar.Dock      = 'Top'
$consoleBar.Height    = 36
$consoleBar.BackColor = $Colors.BgSurface

$lblRunDot = New-Object System.Windows.Forms.Label
$lblRunDot.Text      = [char]0x25CF
$lblRunDot.Font      = New-Object System.Drawing.Font('Segoe UI', 10)
$lblRunDot.ForeColor = $Colors.Success
$lblRunDot.SetBounds(12, 8, 18, 20)

$lblRunStatus = New-Object System.Windows.Forms.Label
$lblRunStatus.Text      = 'Pronto para executar rotinas'
$lblRunStatus.Font      = $FontBold
$lblRunStatus.ForeColor = $Colors.TextPrimary
$lblRunStatus.SetBounds(32, 8, 360, 20)

$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Style   = 'Marquee'
$progressBar.MarqueeAnimationSpeed = 28
$progressBar.Visible = $false
$progressBar.SetBounds(400, 12, 130, 12)

$consoleBtnsPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$consoleBtnsPanel.Dock          = 'Right'
$consoleBtnsPanel.Width         = 330
$consoleBtnsPanel.FlowDirection = 'RightToLeft'
$consoleBtnsPanel.Padding       = New-Object System.Windows.Forms.Padding(0, 4, 10, 0)
$consoleBtnsPanel.BackColor     = $Colors.BgSurface

function New-ConsoleButton {
    param([string]$Text, [int]$W, [switch]$Danger)
    $b = New-Object System.Windows.Forms.Button
    $b.Text      = $Text
    $b.Font      = $FontSmall
    $b.FlatStyle = 'Flat'
    $b.Size      = New-Object System.Drawing.Size($W, 26)
    $b.BackColor = if ($Danger) { $Colors.Danger } else { $Colors.BgCard }
    $b.ForeColor = $Colors.TextPrimary
    $b.FlatAppearance.BorderColor = if ($Danger) { $Colors.DangerHover } else { $Colors.Border }
    $b.FlatAppearance.MouseOverBackColor = if ($Danger) { $Colors.DangerHover } else { $Colors.BgCardHover }
    $b.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $b.Margin    = New-Object System.Windows.Forms.Padding(6, 0, 0, 0)
    $consoleBtnsPanel.Controls.Add($b)
    return $b
}

$btnClearConsole = New-ConsoleButton -Text 'Limpar'       -W 68
$btnCopyConsole  = New-ConsoleButton -Text 'Copiar Saída' -W 96
$btnCancelAction = New-ConsoleButton -Text 'Cancelar'     -W 82 -Danger
$btnCancelAction.Enabled = $false

$consoleBar.Controls.AddRange(@($lblRunDot, $lblRunStatus, $progressBar, $consoleBtnsPanel))

$rtbConsole = New-Object System.Windows.Forms.RichTextBox
$rtbConsole.Dock        = 'Fill'
$rtbConsole.ReadOnly    = $true
$rtbConsole.BorderStyle = 'None'
$rtbConsole.BackColor   = $Colors.BgConsole
$rtbConsole.ForeColor   = $Colors.TextPrimary
$rtbConsole.Font        = $FontConsole
$rtbConsole.WordWrap    = $true
$rtbConsole.ScrollBars  = 'Vertical'

$consoleWrap = New-Object System.Windows.Forms.Panel
$consoleWrap.Dock      = 'Fill'
$consoleWrap.Padding   = New-Object System.Windows.Forms.Padding(12, 8, 12, 8)
$consoleWrap.BackColor = $Colors.BgConsole
$consoleWrap.Controls.Add($rtbConsole)

$consoleContainer.Controls.Add($consoleWrap)
$consoleContainer.Controls.Add($consoleBar)

$catHeader = New-Object System.Windows.Forms.Panel
$catHeader.Dock      = 'Top'
$catHeader.Height    = 58
$catHeader.BackColor = $Colors.BgMain
$catHeader.Padding   = New-Object System.Windows.Forms.Padding(18, 10, 18, 4)

$lblCatTitle = New-Object System.Windows.Forms.Label
$lblCatTitle.Font      = $FontSection
$lblCatTitle.ForeColor = $Colors.TextPrimary
$lblCatTitle.SetBounds(18, 10, 620, 22)

$lblCatSub = New-Object System.Windows.Forms.Label
$lblCatSub.Font      = $FontSmall
$lblCatSub.ForeColor = $Colors.TextSecondary
$lblCatSub.SetBounds(18, 34, 720, 18)

$lblCatCount = New-Object System.Windows.Forms.Label
$lblCatCount.Font      = $FontBadge
$lblCatCount.ForeColor = $Colors.TextSecondary
$lblCatCount.TextAlign = 'MiddleRight'
$lblCatCount.Dock      = 'Right'
$lblCatCount.Width     = 110

$catHeader.Controls.AddRange(@($lblCatTitle, $lblCatSub, $lblCatCount))

$cardsFlow = New-Object System.Windows.Forms.FlowLayoutPanel
$cardsFlow.Dock          = 'Fill'
$cardsFlow.AutoScroll    = $true
$cardsFlow.WrapContents  = $true
$cardsFlow.FlowDirection = 'LeftToRight'
$cardsFlow.BackColor     = $Colors.BgMain
$cardsFlow.Padding       = New-Object System.Windows.Forms.Padding(14, 4, 14, 10)

$mainArea.Controls.Add($cardsFlow)
$mainArea.Controls.Add($catHeader)
$mainArea.Controls.Add($consoleContainer)

$form.Controls.Add($mainArea)
$form.Controls.Add($sidebar)
$form.Controls.Add($header)
$form.Controls.Add($footer)

# =============================================================================
#  FUNÇÕES DE INTERFACE E WORKER
# =============================================================================
function Append-ConsoleLine {
    param([string]$Text, [string]$Level = 'TEXT')
    $color = switch ($Level) {
        'TITLE' { $Colors.PrimaryHover }
        'INFO'  { $Colors.Info }
        'OK'    { $Colors.Success }
        'AVISO' { $Colors.Warning }
        'ERRO'  { $Colors.Error }
        'CMD'   { $Colors.TextMuted }
        'MUTED' { $Colors.TextSecondary }
        default { $Colors.TextPrimary }
    }
    $rtbConsole.SelectionStart  = $rtbConsole.TextLength
    $rtbConsole.SelectionLength = 0
    $rtbConsole.SelectionColor  = $color
    $rtbConsole.AppendText($Text + "`r`n")
    $rtbConsole.SelectionColor  = $Colors.TextPrimary
    $rtbConsole.ScrollToCaret()
}

function Refresh-MachineHeader {
    $m = Get-MachineSummary -Config $Config
    $domLabel = if ($m.PartOfDomain) { "$($m.Domain) (AD)" } else { "$($m.Domain) (Workgroup)" }
    $lblInfoLine1.Text = "PC: $($m.Hostname)   |   IP: $($m.IPv4)   |   Domínio: $domLabel"
    $lblInfoLine2.Text = "$($m.OSCaption)   |   Uptime: $($m.Uptime)   |   AV: $($m.AntivirusText)   |   Usuário: $($m.ActiveUser)"
}

function Start-ActionWorker {
    param([pscustomobject]$ActionMeta)

    if ($Sync.Running) {
        [System.Windows.Forms.MessageBox]::Show(
            "Já existe uma rotina em execução ($($Sync.CurrentAction)). Aguarde concluir ou clique em Cancelar.",
            $Config.PanelTitle, 'OK', 'Information'
        ) | Out-Null
        return
    }

    if ($Preview) {
        Append-ConsoleLine ("[VISUALIZAÇÃO] Ação clicada: #$($ActionMeta.Number) $($ActionMeta.Title) ($($ActionMeta.Id))") 'AVISO'
        return
    }

    if ($ActionMeta.Confirm) {
        $ans = [System.Windows.Forms.MessageBox]::Show(
            $ActionMeta.Confirm,
            "$($Config.AppName) - $($ActionMeta.Title)",
            'YesNo',
            'Question'
        )
        if ($ans -ne 'Yes') {
            Append-ConsoleLine ("Operação cancelada pelo técnico: $($ActionMeta.Title)") 'MUTED'
            return
        }
    }

    $Sync.Running            = $true
    $Sync.CancelRequested    = $false
    $Sync.CurrentAction      = $ActionMeta.Title
    $Sync.LastStatus         = 'Executando'

    $lblRunDot.ForeColor     = $Colors.Warning
    $lblRunStatus.Text       = "Executando: $($ActionMeta.Title)..."
    $progressBar.Visible     = $true
    $btnCancelAction.Enabled = $true

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('Sync',     $Sync)
    $rs.SessionStateProxy.SetVariable('Config',   $Config)
    $rs.SessionStateProxy.SetVariable('RootPath', $RootPath)
    $rs.SessionStateProxy.SetVariable('LogFile',  $LogFile)
    $rs.SessionStateProxy.SetVariable('ActionId', $ActionMeta.Id)

    $workerScript = @'
$ErrorActionPreference = 'Stop'
try {
    . (Join-Path $RootPath 'Modules\Core.ps1')
    . (Join-Path $RootPath 'Modules\Actions.ps1')

    $cb = {
        param([string]$Msg, [string]$Lvl)
        $Sync.Queue.Enqueue([pscustomobject]@{ Message = $Msg; Level = $Lvl })
    }
    Set-PanelOutputContext -Callback $cb -LogFile $LogFile -SyncState $Sync
    Invoke-SupportAction -ActionId $ActionId -Config $Config -RootPath $RootPath -LogFile $LogFile
    $Sync.LastStatus = if ($Sync.CancelRequested) { 'Cancelado' } else { 'Concluído' }
} catch {
    $Sync.Queue.Enqueue([pscustomobject]@{ Message = "Erro inesperado no worker: $($_.Exception.Message)"; Level = 'ERRO' })
    $Sync.LastStatus = 'Erro'
} finally {
    $Sync.Running = $false
}
'@

    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript($workerScript)

    $script:WorkerPS     = $ps
    $script:WorkerHandle = $ps.BeginInvoke()
}

function Get-TagBadgeColor {
    param([string]$Tag)
    switch ($Tag) {
        'Essencial'       { return $Colors.PrimaryDark }
        'AD'              { return [System.Drawing.Color]::FromArgb(30, 64, 175) }
        'Cloud'           { return [System.Drawing.Color]::FromArgb(14, 116, 144) }
        'Segurança'       { return [System.Drawing.Color]::FromArgb(22, 101, 52) }
        'Longo'           { return [System.Drawing.Color]::FromArgb(154, 52, 18) }
        'Requer Reinício' { return [System.Drawing.Color]::FromArgb(154, 52, 18) }
        'Reparo'          { return [System.Drawing.Color]::FromArgb(133, 77, 14) }
        default           { return [System.Drawing.Color]::FromArgb(51, 65, 85) }
    }
}

function Update-SidebarHighlight {
    foreach ($catId in $script:CatButtons.Keys) {
        $entry  = $script:CatButtons[$catId]
        $active = ($catId -eq $script:SelectedCatId) -and (-not $script:SearchText)
        $entry.Panel.BackColor     = if ($active) { $Colors.BgCard } else { $Colors.BgSidebar }
        $entry.Indicator.BackColor = if ($active) { $Colors.Primary } else { $Colors.BgSidebar }
        $entry.Label.ForeColor     = if ($active) { $Colors.TextPrimary } else { $Colors.TextSecondary }
        $entry.Label.Font          = if ($active) { $FontBold } else { $FontBase }
    }
}

function Render-ActionCards {
    $cardsFlow.SuspendLayout()
    $cardsFlow.Controls.Clear()

    $query = $script:SearchText.Trim()
    if ($query) {
        $items = @($script:Catalog | Where-Object {
            $_.Title -like "*$query*" -or
            $_.Description -like "*$query*" -or
            $_.Tag -like "*$query*" -or
            "$($_.Number)" -eq $query
        })
        $lblCatTitle.Text = "Resultados da busca: `"$query`""
        $lblCatSub.Text   = "Filtrando em todas as categorias do $($Config.AppName)"
    } else {
        $cat = $script:Categories | Where-Object { $_.Id -eq $script:SelectedCatId } | Select-Object -First 1
        $items = @($script:Catalog | Where-Object { $_.Category -eq $script:SelectedCatId })
        $lblCatTitle.Text = $cat.Title
        $lblCatSub.Text   = $cat.Subtitle
    }

    $lblCatCount.Text = if ($items.Count -eq 1) { '1 rotina' } else { "$($items.Count) rotinas" }

    $availWidth = [math]::Max($cardsFlow.ClientSize.Width - 46, 760)
    $cardWidth  = [math]::Floor(($availWidth - 16) / 2)
    if ($cardWidth -lt 340) { $cardWidth = 340 }

    if ($items.Count -eq 0) {
        $lblEmpty = New-Object System.Windows.Forms.Label
        $lblEmpty.Text      = 'Nenhuma rotina encontrada para este filtro.'
        $lblEmpty.Font      = $FontBase
        $lblEmpty.ForeColor = $Colors.TextMuted
        $lblEmpty.Size      = New-Object System.Drawing.Size(420, 30)
        $lblEmpty.Margin    = New-Object System.Windows.Forms.Padding(8, 12, 0, 0)
        $cardsFlow.Controls.Add($lblEmpty)
        $cardsFlow.ResumeLayout()
        return
    }

    foreach ($act in $items) {
        $card = New-Object System.Windows.Forms.Panel
        $card.Size      = New-Object System.Drawing.Size($cardWidth, 82)
        $card.Margin    = New-Object System.Windows.Forms.Padding(0, 0, 12, 10)
        $card.BackColor = $Colors.BgSurface
        $card.Cursor    = [System.Windows.Forms.Cursors]::Hand
        $card.Tag       = $act

        $accent = New-Object System.Windows.Forms.Panel
        $accent.Name      = 'AccentBar'
        $accent.Dock      = 'Left'
        $accent.Width     = 3
        $accent.BackColor = if ($act.Tag -eq 'Essencial') { $Colors.Primary } else { $Colors.Border }
        $accent.Tag       = $act

        $lblNumTitle = New-Object System.Windows.Forms.Label
        $lblNumTitle.Text      = ("[{0:00}] {1}" -f $act.Number, $act.Title)
        $lblNumTitle.Font      = $FontBold
        $lblNumTitle.ForeColor = $Colors.TextPrimary
        $lblNumTitle.BackColor = [System.Drawing.Color]::Transparent
        $lblNumTitle.SetBounds(14, 10, $cardWidth - 118, 20)
        $lblNumTitle.Cursor    = [System.Windows.Forms.Cursors]::Hand
        $lblNumTitle.Tag       = $act

        $lblTag = New-Object System.Windows.Forms.Label
        $lblTag.Text      = $act.Tag
        $lblTag.Font      = $FontBadge
        $lblTag.ForeColor = $Colors.TextPrimary
        $lblTag.BackColor = Get-TagBadgeColor -Tag $act.Tag
        $lblTag.TextAlign = 'MiddleCenter'
        $lblTag.SetBounds($cardWidth - 98, 10, 86, 19)
        $lblTag.Cursor    = [System.Windows.Forms.Cursors]::Hand
        $lblTag.Tag       = $act

        $lblDesc = New-Object System.Windows.Forms.Label
        $lblDesc.Text      = $act.Description
        $lblDesc.Font      = $FontSmall
        $lblDesc.ForeColor = $Colors.TextSecondary
        $lblDesc.BackColor = [System.Drawing.Color]::Transparent
        $lblDesc.SetBounds(14, 34, $cardWidth - 26, 40)
        $lblDesc.Cursor    = [System.Windows.Forms.Cursors]::Hand
        $lblDesc.Tag       = $act

        $card.Add_Paint({
            param($sender, $e)
            $pen = New-Object System.Drawing.Pen($Colors.Border, 1)
            $e.Graphics.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
            $pen.Dispose()
        })

        $hoverEnter = {
            param($sender, $e)
            $p = if ($sender -is [System.Windows.Forms.Panel] -and $sender.Controls.Count -gt 0) { $sender } else { $sender.Parent }
            if ($p) {
                $p.BackColor = $Colors.BgCardHover
                $bar = $p.Controls['AccentBar']
                if ($bar) { $bar.BackColor = $Colors.Primary }
            }
        }
        $hoverLeave = {
            param($sender, $e)
            $p = if ($sender -is [System.Windows.Forms.Panel] -and $sender.Controls.Count -gt 0) { $sender } else { $sender.Parent }
            if ($p -and -not $p.ClientRectangle.Contains($p.PointToClient([System.Windows.Forms.Cursor]::Position))) {
                $p.BackColor = $Colors.BgSurface
                $meta = $p.Tag
                $bar  = $p.Controls['AccentBar']
                if ($bar) {
                    $bar.BackColor = if ($meta -and $meta.Tag -eq 'Essencial') { $Colors.Primary } else { $Colors.Border }
                }
            }
        }
        $clickAction = {
            param($sender, $e)
            if ($sender.Tag) { Start-ActionWorker -ActionMeta $sender.Tag }
        }

        $card.Controls.Add($accent)
        $card.Controls.AddRange(@($lblNumTitle, $lblTag, $lblDesc))

        foreach ($ctrl in @($card, $accent, $lblNumTitle, $lblTag, $lblDesc)) {
            $ctrl.Add_MouseEnter($hoverEnter)
            $ctrl.Add_MouseLeave($hoverLeave)
            $ctrl.Add_Click($clickAction)
        }

        $cardsFlow.Controls.Add($card)
    }

    $cardsFlow.ResumeLayout()
}

foreach ($cat in $script:Categories) {
    $row = New-Object System.Windows.Forms.Panel
    $row.Size      = New-Object System.Drawing.Size(214, 38)
    $row.Margin    = New-Object System.Windows.Forms.Padding(0, 0, 0, 3)
    $row.BackColor = $Colors.BgSidebar
    $row.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $row.Tag       = $cat.Id

    $ind = New-Object System.Windows.Forms.Panel
    $ind.Dock      = 'Left'
    $ind.Width     = 4
    $ind.BackColor = $Colors.BgSidebar
    $ind.Tag       = $cat.Id

    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text      = $cat.Title
    $lbl.Font      = $FontBase
    $lbl.ForeColor = $Colors.TextSecondary
    $lbl.TextAlign = 'MiddleLeft'
    $lbl.Dock      = 'Fill'
    $lbl.Padding   = New-Object System.Windows.Forms.Padding(12, 0, 6, 0)
    $lbl.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $lbl.Tag       = $cat.Id

    $onCatClick = {
        param($sender, $e)
        $script:SelectedCatId = $sender.Tag
        if ($script:SearchText) {
            $script:SearchText = ''
            $txtSearch.Text = $script:SearchPlaceholder
            $txtSearch.ForeColor = $Colors.TextMuted
        }
        Update-SidebarHighlight
        Render-ActionCards
    }
    $row.Add_Click($onCatClick)
    $lbl.Add_Click($onCatClick)
    $ind.Add_Click($onCatClick)

    $row.Controls.Add($lbl)
    $row.Controls.Add($ind)
    $navFlow.Controls.Add($row)

    $script:CatButtons[$cat.Id] = @{ Panel = $row; Indicator = $ind; Label = $lbl }
}

# --- Eventos da Busca, Console e Janela --------------------------------------
$txtSearch.Add_GotFocus({
    if ($txtSearch.Text -eq $script:SearchPlaceholder) {
        $txtSearch.Text = ''
        $txtSearch.ForeColor = $Colors.TextPrimary
    }
})
$txtSearch.Add_LostFocus({
    if (-not $txtSearch.Text.Trim()) {
        $txtSearch.Text = $script:SearchPlaceholder
        $txtSearch.ForeColor = $Colors.TextMuted
    }
})
$txtSearch.Add_TextChanged({
    if ($txtSearch.Text -eq $script:SearchPlaceholder) { return }
    $script:SearchText = $txtSearch.Text
    Update-SidebarHighlight
    Render-ActionCards
})

$btnRefreshInfo.Add_Click({
    Refresh-MachineHeader
    Append-ConsoleLine 'Informações da máquina atualizadas no cabeçalho.' 'INFO'
})

$btnClearConsole.Add_Click({ $rtbConsole.Clear() })

$btnCopyConsole.Add_Click({
    if ($rtbConsole.Text.Length -gt 0) {
        try {
            [System.Windows.Forms.Clipboard]::SetText($rtbConsole.Text)
            Append-ConsoleLine 'Saída do console copiada para a área de transferência.' 'OK'
        } catch {
            Append-ConsoleLine 'Não foi possível copiar para a área de transferência.' 'AVISO'
        }
    }
})

$btnCancelAction.Add_Click({
    if ($Sync.Running) {
        $Sync.CancelRequested = $true
        $lblRunStatus.Text = "Cancelando: $($Sync.CurrentAction)..."
        $btnCancelAction.Enabled = $false
    }
})

$form.Add_Resize({
    if ($form.WindowState -ne 'Minimized' -and $form.Visible) {
        Render-ActionCards
    }
})

$form.Add_FormClosing({
    if ($Sync.Running) {
        $r = [System.Windows.Forms.MessageBox]::Show(
            "Há uma rotina em execução ($($Sync.CurrentAction)).`nDeseja cancelar e fechar o painel?",
            $Config.PanelTitle, 'YesNo', 'Warning'
        )
        if ($r -ne 'Yes') {
            $_.Cancel = $true
            return
        }
        $Sync.CancelRequested = $true
        try { if ($script:WorkerPS) { $script:WorkerPS.Stop() } } catch { }
    }
})

$uiTimer = New-Object System.Windows.Forms.Timer
$uiTimer.Interval = 120
$uiTimer.Add_Tick({
    $item = $null
    $count = 0
    while ($count -lt 40 -and $Sync.Queue.TryDequeue([ref]$item)) {
        Append-ConsoleLine -Text $item.Message -Level $item.Level
        $count++
    }

    if ($script:WorkerPS -and -not $Sync.Running) {
        try { $script:WorkerPS.EndInvoke($script:WorkerHandle) } catch { }
        try { $script:WorkerPS.Runspace.Dispose() } catch { }
        try { $script:WorkerPS.Dispose() } catch { }
        $script:WorkerPS = $null

        while ($Sync.Queue.TryDequeue([ref]$item)) {
            Append-ConsoleLine -Text $item.Message -Level $item.Level
        }

        $progressBar.Visible     = $false
        $btnCancelAction.Enabled = $false

        switch ($Sync.LastStatus) {
            'Cancelado' {
                $lblRunDot.ForeColor = $Colors.Warning
                $lblRunStatus.Text   = "Cancelado: $($Sync.CurrentAction)"
            }
            'Erro' {
                $lblRunDot.ForeColor = $Colors.Error
                $lblRunStatus.Text   = "Erro em: $($Sync.CurrentAction)"
            }
            default {
                $lblRunDot.ForeColor = $Colors.Success
                $lblRunStatus.Text   = "Concluído: $($Sync.CurrentAction)"
            }
        }
        Refresh-MachineHeader
    }
})

$form.Add_Shown({
    Refresh-MachineHeader
    Update-SidebarHighlight
    Render-ActionCards
    Append-ConsoleLine "$($Config.AppName) v$($Config.Version) pronto para uso." 'TITLE'
    Append-ConsoleLine "Log ativo: $LogFile" 'MUTED'
    Append-ConsoleLine 'Selecione uma categoria à esquerda ou use a busca para iniciar uma rotina.' 'MUTED'
    $uiTimer.Start()
})

if ($SnapshotPath) {
    $form.Show()
    [System.Windows.Forms.Application]::DoEvents()
    $bmp = New-Object System.Drawing.Bitmap($form.Width, $form.Height)
    $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
    $bmp.Save($SnapshotPath)
    $bmp.Dispose()
    $form.Close()
    return
}

[void]$form.ShowDialog()
try { $uiTimer.Stop(); $uiTimer.Dispose() } catch { }
try { $mutex.ReleaseMutex() } catch { }
