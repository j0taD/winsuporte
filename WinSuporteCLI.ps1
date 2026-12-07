<#
.SYNOPSIS
    WinSuporte - Kit Portátil de Suporte TI Windows (Modo Terminal / CLI).

    Alternativa em linha de comando compartilhando exatamente as mesmas 40 rotinas
    e configurações do painel gráfico (Modules\Core.ps1 + Actions.ps1).
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$RootPath = $PSScriptRoot

. (Join-Path $RootPath 'Modules\Core.ps1')
. (Join-Path $RootPath 'Modules\Actions.ps1')

$Config = Get-PanelConfig -RootPath $RootPath

try {
    $Host.UI.RawUI.WindowTitle     = "$($Config.PanelTitle) (Modo Terminal)"
    $Host.UI.RawUI.BackgroundColor = 'Black'
    $Host.UI.RawUI.ForegroundColor = 'Gray'
    Clear-Host
} catch { }

$LogFile = Initialize-PanelLog -RootPath $RootPath -Config $Config
Write-PanelLog -Action 'WinSuporte (CLI) aberto' -Status 'INFO' -LogFile $LogFile

$Categories = Get-SupportCategories
$Catalog    = Get-SupportActionCatalog

function Wait-KeyReturn {
    Write-Host ''
    Read-Host 'Pressione ENTER para voltar ao menu' | Out-Null
}

function Show-MenuHeader {
    $m = Get-MachineSummary -Config $Config
    Clear-Host
    Write-Host '========================================================================' -ForegroundColor Cyan
    Write-Host "   $($Config.ShortName)  |  $($Config.PanelTitle.ToUpper())  (v$($Config.Version))" -ForegroundColor White
    Write-Host '========================================================================' -ForegroundColor Cyan
    $domStr = if ($m.PartOfDomain) { "$($m.Domain) (AD)" } else { "$($m.Domain) (Workgroup)" }
    $admStr = if ($m.IsAdmin) { 'SIM' } else { 'NAO (execute como Admin!)' }
    Write-Host (" PC: {0}  |  IP: {1}  |  Dominio: {2}" -f $m.Hostname, $m.IPv4, $domStr) -ForegroundColor White
    Write-Host (" Usuario: {0}  |  AV: {1}  |  Admin: {2}" -f $m.ActiveUser, $m.AntivirusText, $admStr) -ForegroundColor DarkGray
    Write-Host ''
}

do {
    Show-MenuHeader

    foreach ($cat in $Categories) {
        Write-Host (" --- {0} ---" -f $cat.Title.ToUpper()) -ForegroundColor Cyan
        $items = @($Catalog | Where-Object { $_.Category -eq $cat.Id })
        foreach ($it in $items) {
            $numStr = '{0,2}' -f $it.Number
            Write-Host (" [{0}] {1}" -f $numStr, $it.Title) -ForegroundColor Gray
        }
        Write-Host ''
    }

    Write-Host ' [ 0] Sair' -ForegroundColor Yellow
    Write-Host ''

    $opcao = (Read-Host 'Escolha uma opcao (1-40 ou 0 para sair)').Trim()
    if ($opcao -eq '0') {
        Write-Host "Saindo do $($Config.AppName)..." -ForegroundColor Yellow
        break
    }

    $chosen = $Catalog | Where-Object { "$($_.Number)" -eq $opcao } | Select-Object -First 1
    if (-not $chosen) {
        Write-Host 'Opcao invalida! Digite um numero de 1 a 40 ou 0 para sair.' -ForegroundColor Red
        Start-Sleep -Seconds 1
        continue
    }

    if ($chosen.Confirm) {
        Write-Host ''
        Write-Host $chosen.Confirm -ForegroundColor Yellow
        $resp = (Read-Host 'Confirmar execucao? (S/N)').Trim()
        if ($resp -notmatch '^[Ss]$') {
            Write-Host 'Operacao cancelada.' -ForegroundColor Yellow
            Wait-KeyReturn
            continue
        }
    }

    Clear-Host
    Invoke-SupportAction -ActionId $chosen.Id -Config $Config -RootPath $RootPath -LogFile $LogFile
    Wait-KeyReturn

} while ($true)
