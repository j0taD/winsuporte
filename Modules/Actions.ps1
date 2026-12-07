<#
.SYNOPSIS
    Catálogo e implementação das 40 rotinas universais do WinSuporte.
    Adaptável a qualquer empresa ou estação Windows 10/11 (Domínio AD, Entra ID ou Workgroup).
#>

function Get-SupportCategories {
    return @(
        [pscustomobject]@{ Id = 'sistema';     Title = 'Sistema & Reparo';       Subtitle = 'Check-up rápido, limpeza, reparo DISM/SFC, Windows Update e disco' }
        [pscustomobject]@{ Id = 'hardware';    Title = 'Hardware & Discos';      Subtitle = 'Inventário, Serial/Service Tag, saúde SSD/HD, bateria e drivers' }
        [pscustomobject]@{ Id = 'rede';        Title = 'Rede & Internet';        Subtitle = 'Conectividade, IP, DNS, reset de rede e diagnóstico Wi-Fi' }
        [pscustomobject]@{ Id = 'seguranca';   Title = 'Domínio & Segurança';    Subtitle = 'Active Directory, GPO, Entra ID, Antivírus/EDR, Firewall e Admins' }
        [pscustomobject]@{ Id = 'office';      Title = 'Office & E-mail';        Subtitle = 'Licenciamento Office, reparo Click-to-Run, Office Tool Plus e Outlook' }
        [pscustomobject]@{ Id = 'impressao';   Title = 'Impressão';              Subtitle = 'Limpeza do Spooler, fila travada e listagem de impressoras' }
        [pscustomobject]@{ Id = 'software';    Title = 'Drivers & Apps';         Subtitle = 'Gerenciador de Dispositivos, Windows Update, Winget e inicialização' }
        [pscustomobject]@{ Id = 'ti';          Title = 'Logs & Relatórios';      Subtitle = 'Relatório para chamado, histórico local, Event Viewer e acesso remoto' }
    )
}

function Get-SupportActionCatalog {
    return @(
        # --- 1. Sistema & Reparo ---
        [pscustomobject]@{ Id = 'sys_health_quick';  Number = 1;  Category = 'sistema';   Title = 'Check-up Rápido do Windows';            Tag = 'Essencial';       Confirm = ''; Description = 'Verifica domínio/workgroup, antivírus, firewall, disco C:, RAM, uptime e conectividade.' }
        [pscustomobject]@{ Id = 'sys_temp';          Number = 2;  Category = 'sistema';   Title = 'Limpeza de Arquivos Temporários';       Tag = 'Rápido';          Confirm = ''; Description = 'Limpa TEMP do usuário ativo, Admin e C:\Windows\Temp, informando espaço liberado.' }
        [pscustomobject]@{ Id = 'sys_cleanmgr';      Number = 3;  Category = 'sistema';   Title = 'Limpeza de Disco Avançada';             Tag = 'Atalho';          Confirm = ''; Description = 'Abre o utilitário nativo de Limpeza de Disco do Windows (cleanmgr /d C:).' }
        [pscustomobject]@{ Id = 'sys_dism_sfc';      Number = 4;  Category = 'sistema';   Title = 'Reparo do Windows (DISM + SFC)';        Tag = 'Longo';           Confirm = "O reparo completo (DISM + SFC) pode levar de 10 a 30 minutos.`n`nDeseja iniciar agora?"; Description = 'Repara a imagem base (DISM RestoreHealth) e arquivos do sistema (sfc /scannow).' }
        [pscustomobject]@{ Id = 'sys_wupdate_reset'; Number = 5;  Category = 'sistema';   Title = 'Resetar e Reparar Windows Update';      Tag = 'Reparo';          Confirm = "Os serviços do Windows Update serão reiniciados e as pastas SoftwareDistribution e catroot2 serão renomeadas.`n`nDeseja continuar?"; Description = 'Para serviços, limpa cache do Windows Update e reinicia o agente de atualizações.' }
        [pscustomobject]@{ Id = 'sys_chkdsk';        Number = 6;  Category = 'sistema';   Title = 'Verificar Disco C: (chkdsk /scan)';     Tag = 'Diagnóstico';     Confirm = ''; Description = 'Verifica erros no sistema de arquivos do volume C: online sem precisar reiniciar.' }

        # --- 2. Hardware & Discos ---
        [pscustomobject]@{ Id = 'hw_inventory';      Number = 7;  Category = 'hardware';  Title = 'Inventário Completo do Sistema';        Tag = 'Essencial';       Confirm = ''; Description = 'Coleta Hostname, Domínio, Modelo, Serial/Service Tag, BIOS, CPU, RAM, Discos e Uptime.' }
        [pscustomobject]@{ Id = 'hw_disk_health';    Number = 8;  Category = 'hardware';  Title = 'Saúde dos Discos (HD / SSD / NVMe)';    Tag = 'Hardware';        Confirm = ''; Description = 'Exibe saúde física, tipo de mídia, dados SMART (temp/desgaste/erros) e espaço livre.' }
        [pscustomobject]@{ Id = 'hw_battery';        Number = 9;  Category = 'hardware';  Title = 'Relatório de Bateria (Notebooks)';      Tag = 'Hardware';        Confirm = ''; Description = 'Gera relatório oficial de saúde/ciclos da bateria via powercfg e abre no navegador.' }
        [pscustomobject]@{ Id = 'hw_pnp_errors';     Number = 10; Category = 'hardware';  Title = 'Dispositivos com Erro (Drivers)';       Tag = 'Drivers';         Confirm = ''; Description = 'Lista todos os dispositivos PnP cujo status está diferente de OK.' }
        [pscustomobject]@{ Id = 'hw_perfmon';        Number = 11; Category = 'hardware';  Title = 'Abrir Monitor de Recursos';             Tag = 'Atalho';          Confirm = ''; Description = 'Abre o Monitor de Recursos do Windows (perfmon /res) para CPU, memória, disco e rede.' }

        # --- 3. Rede & Internet ---
        [pscustomobject]@{ Id = 'net_connectivity';  Number = 12; Category = 'rede';      Title = 'Teste de Conectividade Completo';       Tag = 'Essencial';       Confirm = ''; Description = 'Testa Gateway, DNS ativo, domínio (se houver), alvos customizados e Internet.' }
        [pscustomobject]@{ Id = 'net_info';          Number = 13; Category = 'rede';      Title = 'Informações de Rede (ipconfig /all)';   Tag = 'Diagnóstico';     Confirm = ''; Description = 'Exibe resumo das interfaces ativas (IP, Gateway, DNS) e saída completa do ipconfig /all.' }
        [pscustomobject]@{ Id = 'net_flushdns';      Number = 14; Category = 'rede';      Title = 'Limpar e Registrar Cache DNS';          Tag = 'Rápido';          Confirm = ''; Description = 'Executa ipconfig /flushdns e ipconfig /registerdns.' }
        [pscustomobject]@{ Id = 'net_reset';         Number = 15; Category = 'rede';      Title = 'Reset Completo de Rede';                Tag = 'Requer Reinício'; Confirm = "O reset de rede (IP, Winsock e DNS) pode derrubar conexões ativas temporariamente e recomenda reinício.`n`nDeseja continuar?"; Description = 'Executa release/flushdns/renew, netsh winsock reset e netsh int ip reset.' }
        [pscustomobject]@{ Id = 'net_wifi_profiles'; Number = 16; Category = 'rede';      Title = 'Diagnóstico Wi-Fi e Perfis Salvos';     Tag = 'Diagnóstico';     Confirm = ''; Description = 'Exibe sinal/banda da conexão WLAN atual e perfis Wi-Fi salvos (sem expor senhas).' }
        [pscustomobject]@{ Id = 'net_ncpa';          Number = 17; Category = 'rede';      Title = 'Abrir Conexões de Rede (ncpa.cpl)';     Tag = 'Atalho';          Confirm = ''; Description = 'Abre diretamente o painel clássico de adaptadores de rede.' }

        # --- 4. Domínio & Segurança ---
        [pscustomobject]@{ Id = 'ad_status';         Number = 18; Category = 'seguranca'; Title = 'Status do Domínio AD e Canal Seguro';   Tag = 'AD';              Confirm = ''; Description = 'Auto-detecta domínio AD atual, resolve DNS do DC, testa canal seguro e roda nltest.' }
        [pscustomobject]@{ Id = 'ad_gpupdate';       Number = 19; Category = 'seguranca'; Title = 'Atualizar Políticas de Grupo (GPO)';    Tag = 'AD';              Confirm = ''; Description = 'Executa gpupdate /force para reaplicar políticas de computador e usuário.' }
        [pscustomobject]@{ Id = 'sec_av_firewall';   Number = 20; Category = 'seguranca'; Title = 'Antivírus, Firewall e BitLocker';       Tag = 'Segurança';       Confirm = ''; Description = 'Detecta antivírus/EDR (SecurityCenter2), perfis de Firewall do Windows e BitLocker.' }
        [pscustomobject]@{ Id = 'sec_local_admins';  Number = 21; Category = 'seguranca'; Title = 'Auditar Contas Locais e Admins';        Tag = 'Segurança';       Confirm = ''; Description = 'Lista usuários locais ativos e membros do grupo Administradores desta máquina.' }
        [pscustomobject]@{ Id = 'sec_entra_status';  Number = 22; Category = 'seguranca'; Title = 'Status Entra ID / Azure AD (dsregcmd)'; Tag = 'Cloud';           Confirm = ''; Description = 'Verifica ingresso no Microsoft Entra ID / Intune / Hybrid Join via dsregcmd /status.' }

        # --- 5. Office & E-mail ---
        [pscustomobject]@{ Id = 'office_license';    Number = 23; Category = 'office';    Title = 'Verificar Licença do Office';           Tag = 'Licença';         Confirm = ''; Description = 'Lista produtos Office instalados e consulta status via OSPP.VBS /dstatus.' }
        [pscustomobject]@{ Id = 'office_repair';     Number = 24; Category = 'office';    Title = 'Reparo Rápido do Office';               Tag = 'Reparo';          Confirm = "O Reparo Rápido do Office pode fechar aplicativos do pacote Office abertos.`n`nDeseja iniciar?"; Description = 'Dispara o reparo nativo Click-to-Run do Microsoft Office.' }
        [pscustomobject]@{ Id = 'office_otp';        Number = 25; Category = 'office';    Title = 'Executar / Baixar Office Tool Plus';    Tag = 'Ferramenta';      Confirm = ''; Description = 'Abre Office Tool Plus local (Ferramentas\\) ou baixa a última release oficial do GitHub.' }
        [pscustomobject]@{ Id = 'office_portal';     Number = 26; Category = 'office';    Title = 'Portal Microsoft 365 / Conta';          Tag = 'Atalho';          Confirm = ''; Description = 'Abre https://myaccount.microsoft.com/ no navegador padrão.' }
        [pscustomobject]@{ Id = 'mail_outlook_diag'; Number = 27; Category = 'office';    Title = 'Diagnóstico Outlook (PST / OST)';       Tag = 'Diagnóstico';     Confirm = ''; Description = 'Lista arquivos PST/OST do usuário real com tamanho e testa servidores de e-mail customizados.' }
        [pscustomobject]@{ Id = 'mail_outlook_safe'; Number = 28; Category = 'office';    Title = 'Abrir Outlook em Modo Seguro';          Tag = 'Atalho';          Confirm = ''; Description = 'Abre o Outlook sem suplementos (outlook.exe /safe) para isolar travamentos.' }

        # --- 6. Impressão ---
        [pscustomobject]@{ Id = 'print_clear';       Number = 29; Category = 'impressao'; Title = 'Limpar Fila de Impressão Travada';      Tag = 'Reparo';          Confirm = "Todos os trabalhos pendentes na fila de impressão deste PC serão cancelados.`n`nDeseja limpar o Spooler?"; Description = 'Para o Spooler, limpa C:\Windows\System32\spool\PRINTERS e reinicia o serviço.' }
        [pscustomobject]@{ Id = 'print_list';        Number = 30; Category = 'impressao'; Title = 'Listar Impressoras e Portas';           Tag = 'Diagnóstico';     Confirm = ''; Description = 'Exibe todas as impressoras instaladas, drivers, portas e status atual.' }
        [pscustomobject]@{ Id = 'print_panel';       Number = 31; Category = 'impressao'; Title = 'Abrir Dispositivos e Impressoras';      Tag = 'Atalho';          Confirm = ''; Description = 'Abre o painel clássico de Dispositivos e Impressoras (control printers).' }

        # --- 7. Drivers & Apps ---
        [pscustomobject]@{ Id = 'sw_devmgmt';        Number = 32; Category = 'software';  Title = 'Abrir Gerenciador de Dispositivos';     Tag = 'Atalho';          Confirm = ''; Description = 'Abre o Gerenciador de Dispositivos (devmgmt.msc).' }
        [pscustomobject]@{ Id = 'sw_wupdate';        Number = 33; Category = 'software';  Title = 'Windows Update e Drivers Opcionais';    Tag = 'Atalho';          Confirm = ''; Description = 'Abre as telas de Windows Update e Atualizações Opcionais de Drivers.' }
        [pscustomobject]@{ Id = 'sw_winget_list';    Number = 34; Category = 'software';  Title = 'Listar Atualizações de Apps (Winget)';  Tag = 'Software';        Confirm = ''; Description = 'Consulta aplicativos com atualização disponível via winget (somente leitura).' }
        [pscustomobject]@{ Id = 'sw_installed';      Number = 35; Category = 'software';  Title = 'Listar Programas Instalados';           Tag = 'Diagnóstico';     Confirm = ''; Description = 'Lista os aplicativos instalados no registro do Windows (64 e 32 bits) com versão.' }
        [pscustomobject]@{ Id = 'sw_startup';        Number = 36; Category = 'software';  Title = 'Programas na Inicialização (Boot)';     Tag = 'Diagnóstico';     Confirm = ''; Description = 'Lista itens configurados para iniciar com o Windows (Run HKLM/HKCU e pasta Startup).' }

        # --- 8. Logs & Relatórios ---
        [pscustomobject]@{ Id = 'ti_export_report';  Number = 37; Category = 'ti';        Title = 'Exportar Relatório para Chamado';       Tag = 'Essencial';       Confirm = ''; Description = 'Gera um arquivo .txt técnico completo (hardware, rede, segurança, discos e erros) para chamado.' }
        [pscustomobject]@{ Id = 'ti_view_log';       Number = 38; Category = 'ti';        Title = 'Ver Log de Ações deste PC';             Tag = 'Auditoria';       Confirm = ''; Description = 'Exibe o histórico de ações e erros registrados pelo WinSuporte nesta máquina.' }
        [pscustomobject]@{ Id = 'ti_event_errors';   Number = 39; Category = 'ti';        Title = 'Últimos Erros Críticos (Event Viewer)'; Tag = 'Diagnóstico';     Confirm = ''; Description = 'Exibe os últimos 15 eventos Crítico/Erro dos logs System e Application no console.' }
        [pscustomobject]@{ Id = 'ti_remote_info';    Number = 40; Category = 'ti';        Title = 'Diagnóstico de Acesso Remoto';          Tag = 'Remoto';          Confirm = ''; Description = 'Verifica status do RDP (Área de Trabalho Remota), AnyDesk (com ID), TeamViewer e RustDesk.' }
    )
}

function Get-InstalledOfficeSummary {
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    return @(Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'Microsoft (Office|365|LTSC)' -and $_.DisplayName -notmatch 'MUI|Proof|Click-to-Run Extensibility' } |
        Select-Object -Property DisplayName, DisplayVersion -Unique)
}

function Get-RemoteAccessSummary {
    $rdpEnabled = $false
    try {
        $deny = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name 'fDenyTSConnections' -ErrorAction SilentlyContinue).fDenyTSConnections
        $rdpEnabled = ($deny -eq 0)
    } catch { }

    $anySvc = Get-Service -Name 'AnyDesk' -ErrorAction SilentlyContinue
    $anyId  = $null
    $anyExe = @(
        'C:\Program Files (x86)\AnyDesk\AnyDesk.exe',
        'C:\Program Files\AnyDesk\AnyDesk.exe'
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if ($anyExe) {
        try {
            $raw = & $anyExe --get-id 2>$null
            if ($raw) { $anyId = ("$raw").Trim() }
        } catch { }
    }

    $tvSvc = Get-Service -Name 'TeamViewer' -ErrorAction SilentlyContinue
    $rdSvc = Get-Service -Name 'RustDesk' -ErrorAction SilentlyContinue

    return [pscustomobject]@{
        RdpEnabled     = $rdpEnabled
        AnyDeskStatus  = if ($anySvc) { "$($anySvc.Status)" } elseif ($anyExe) { 'Instalado (sem serviço)' } else { 'Não instalado' }
        AnyDeskId      = $anyId
        TeamViewer     = if ($tvSvc) { "$($tvSvc.Status)" } else { 'Não instalado' }
        RustDesk       = if ($rdSvc) { "$($rdSvc.Status)" } else { 'Não instalado' }
    }
}

function Invoke-SupportAction {
    param(
        [Parameter(Mandatory)]
        [string]$ActionId,
        [Parameter(Mandatory)]
        $Config,
        [Parameter(Mandatory)]
        [string]$RootPath,
        [Parameter(Mandatory)]
        [string]$LogFile
    )

    $catalog = Get-SupportActionCatalog
    $meta    = $catalog | Where-Object { $_.Id -eq $ActionId } | Select-Object -First 1
    $title   = if ($meta) { $meta.Title } else { $ActionId }

    Write-PanelOutput ("==================================================================") 'MUTED'
    Write-PanelOutput ("  [$($Config.ShortName)] $title") 'TITLE'
    Write-PanelOutput ("  Início: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss') | PC: $($env:COMPUTERNAME)") 'MUTED'
    Write-PanelOutput ("==================================================================") 'MUTED'

    Write-PanelLog -Action "Iniciado: $title ($ActionId)" -Status 'INFO' -LogFile $LogFile

    try {
        switch ($ActionId) {

            # =================================================================
            # 1. SISTEMA & REPARO
            # =================================================================
            'sys_health_quick' {
                $cs = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
                $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue

                Write-PanelOutput ''
                Write-PanelOutput '[1/5] Sistema, Memória e Uptime' 'INFO'
                if ($os) {
                    $up = (Get-Date) - $os.LastBootUpTime
                    $totalRam = [double]$os.TotalVisibleMemorySize * 1KB
                    $freeRam  = [double]$os.FreePhysicalMemory * 1KB
                    $usedPct  = if ($totalRam -gt 0) { [math]::Round((($totalRam - $freeRam) / $totalRam) * 100, 1) } else { 0 }
                    Write-PanelOutput "  SO: $($os.Caption) (Build $($os.BuildNumber))" 'TEXT'
                    Write-PanelOutput ("  Uptime: {0}d {1:00}h {2:00}m | RAM em uso: {3}% ({4} livre de {5})" -f [int]$up.TotalDays, $up.Hours, $up.Minutes, $usedPct, (Format-ByteSize $freeRam), (Format-ByteSize $totalRam)) $(if ($usedPct -gt 90) { 'AVISO' } else { 'OK' })
                }

                Write-PanelOutput ''
                Write-PanelOutput '[2/5] Domínio / Active Directory' 'INFO'
                if ($cs -and $cs.PartOfDomain) {
                    Write-PanelOutput "  Domínio: $($cs.Domain)" 'OK'
                    try {
                        $sc = Test-ComputerSecureChannel -ErrorAction Stop
                        Write-PanelOutput ("  Canal seguro com DC: " + $(if ($sc) { 'OK' } else { 'FALHA' })) $(if ($sc) { 'OK' } else { 'ERRO' })
                    } catch {
                        Write-PanelOutput "  Canal seguro indisponível (offline/sem VPN?): $($_.Exception.Message)" 'AVISO'
                    }
                } else {
                    $wg = if ($cs) { $cs.Domain } else { 'WORKGROUP' }
                    Write-PanelOutput "  Workgroup / Sem domínio AD local ($wg)" 'MUTED'
                }

                Write-PanelOutput ''
                Write-PanelOutput '[3/5] Segurança (Antivírus & Firewall)' 'INFO'
                $avs = @(Get-AntivirusProducts)
                if ($avs.Count -gt 0) {
                    foreach ($av in $avs) {
                        $st = if ($av.Enabled) { 'Ativo' } else { 'Inativo' }
                        $upTxt = if ($av.Updated) { 'Atualizado' } else { 'Desatualizado' }
                        Write-PanelOutput "  AV: $($av.Name) -> $st / $upTxt" $(if ($av.Enabled) { 'OK' } else { 'AVISO' })
                    }
                } else {
                    Write-PanelOutput '  Nenhum antivírus reportado pelo SecurityCenter2.' 'AVISO'
                }
                $fwProfs = Get-NetFirewallProfile -ErrorAction SilentlyContinue
                foreach ($fp in $fwProfs) {
                    Write-PanelOutput ("  Firewall [{0}]: {1}" -f $fp.Name, $(if ($fp.Enabled) { 'Ligado' } else { 'Desligado' })) $(if ($fp.Enabled) { 'OK' } else { 'AVISO' })
                }

                Write-PanelOutput ''
                Write-PanelOutput '[4/5] Espaço em Disco' 'INFO'
                Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object {
                    $pct = if ($_.Size -gt 0) { [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1) } else { 0 }
                    $lvl = if ($pct -lt 10) { 'ERRO' } elseif ($pct -lt 20) { 'AVISO' } else { 'OK' }
                    Write-PanelOutput ("  Volume {0}: Livre {1} de {2} ({3}%)" -f $_.DriveLetter, (Format-ByteSize $_.SizeRemaining), (Format-ByteSize $_.Size), $pct) $lvl
                }

                Write-PanelOutput ''
                Write-PanelOutput '[5/5] Conectividade Básica & Compartilhamentos Customizados' 'INFO'
                $gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop
                if ($gw) {
                    $gwOk = Test-Connection -ComputerName $gw -Count 1 -Quiet -ErrorAction SilentlyContinue
                    Write-PanelOutput ("  Gateway ($gw): " + $(if ($gwOk) { 'OK' } else { 'SEM RESPOSTA' })) $(if ($gwOk) { 'OK' } else { 'ERRO' })
                }
                $inetOk = Test-Connection -ComputerName '8.8.8.8' -Count 1 -Quiet -ErrorAction SilentlyContinue
                $dnsOk  = Test-Connection -ComputerName 'google.com' -Count 1 -Quiet -ErrorAction SilentlyContinue
                Write-PanelOutput ("  Internet (8.8.8.8): " + $(if ($inetOk) { 'OK' } else { 'SEM RESPOSTA' })) $(if ($inetOk) { 'OK' } else { 'ERRO' })
                Write-PanelOutput ("  DNS Externo (google.com): " + $(if ($dnsOk) { 'OK' } else { 'FALHA' })) $(if ($dnsOk) { 'OK' } else { 'ERRO' })

                foreach ($share in @($Config.CustomEnvironment.CustomShares)) {
                    if (-not $share) { continue }
                    $okS = Test-Path -LiteralPath $share
                    Write-PanelOutput ("  Share {0}: {1}" -f $share, $(if ($okS) { 'Acessível' } else { 'Inacessível' })) $(if ($okS) { 'OK' } else { 'AVISO' })
                }

                Write-PanelOutput ''
                Write-PanelOutput 'Check-up rápido concluído.' 'OK'
                Write-PanelLog -Action 'Check-up rápido do Windows concluído' -Status 'OK' -LogFile $LogFile
            }

            'sys_temp' {
                $userCtx = Get-ActiveUserContext
                $targets = @(
                    $env:TEMP,
                    'C:\Windows\Temp',
                    (Join-Path $userCtx.ProfilePath 'AppData\Local\Temp')
                ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique

                [double]$totalBytes = 0
                [int]$removedCount  = 0
                [int]$skippedCount  = 0

                foreach ($dir in $targets) {
                    Write-PanelOutput "Limpando: $dir" 'INFO'
                    $items = Get-ChildItem -LiteralPath $dir -Force -ErrorAction SilentlyContinue
                    foreach ($it in $items) {
                        $sz = 0
                        try {
                            if ($it.PSIsContainer) {
                                $sz = (Get-ChildItem -LiteralPath $it.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
                            } else {
                                $sz = $it.Length
                            }
                            Remove-Item -LiteralPath $it.FullName -Recurse -Force -ErrorAction Stop
                            $removedCount++
                            if ($sz) { $totalBytes += [double]$sz }
                        } catch {
                            $skippedCount++
                        }
                    }
                }

                Write-PanelOutput ''
                Write-PanelOutput ("Limpeza concluída! Itens removidos: {0} | Em uso (pulados): {1} | Espaço liberado: {2}" -f $removedCount, $skippedCount, (Format-ByteSize $totalBytes)) 'OK'
                Write-PanelLog -Action ("Limpeza de temporários: {0} itens, {1} liberados" -f $removedCount, (Format-ByteSize $totalBytes)) -Status 'OK' -LogFile $LogFile
            }

            'sys_cleanmgr' {
                Write-PanelOutput 'Abrindo Limpeza de Disco (cleanmgr /d C:)...' 'INFO'
                Start-Process -FilePath 'cleanmgr.exe' -ArgumentList '/d C:'
                Write-PanelOutput 'Janela de Limpeza de Disco iniciada.' 'OK'
                Write-PanelLog -Action 'Limpeza de disco avançada aberta' -Status 'OK' -LogFile $LogFile
            }

            'sys_dism_sfc' {
                Write-PanelOutput '[1/2] Reparando imagem do Windows (DISM /Online /Cleanup-Image /RestoreHealth)...' 'INFO'
                $c1 = Invoke-NativeCommand -FilePath 'DISM.exe' -Arguments '/Online /Cleanup-Image /RestoreHealth'
                if ($c1 -eq -1) { break }
                Write-PanelOutput "DISM finalizado (código $c1)." $(if ($c1 -eq 0) { 'OK' } else { 'AVISO' })

                Write-PanelOutput ''
                Write-PanelOutput '[2/2] Verificando e reparando arquivos do sistema (sfc /scannow)...' 'INFO'
                $c2 = Invoke-NativeCommand -FilePath 'sfc.exe' -Arguments '/scannow'
                if ($c2 -eq -1) { break }
                Write-PanelOutput "SFC finalizado (código $c2)." $(if ($c2 -eq 0) { 'OK' } else { 'AVISO' })
                Write-PanelOutput 'Recomenda-se reiniciar o computador caso arquivos tenham sido reparados.' 'AVISO'
                Write-PanelLog -Action "DISM ($c1) + SFC ($c2) concluídos" -Status 'OK' -LogFile $LogFile
            }

            'sys_wupdate_reset' {
                $services = @('wuauserv', 'cryptSvc', 'bits', 'msiserver')
                Write-PanelOutput 'Parando serviços do Windows Update...' 'INFO'
                foreach ($s in $services) {
                    try {
                        Stop-Service -Name $s -Force -ErrorAction Stop
                        Write-PanelOutput "  Parado: $s" 'TEXT'
                    } catch {
                        Write-PanelOutput "  Aviso ao parar $s : $($_.Exception.Message)" 'AVISO'
                    }
                }

                $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
                $folders = @(
                    @{ Path = 'C:\Windows\SoftwareDistribution'; Base = 'SoftwareDistribution' },
                    @{ Path = 'C:\Windows\System32\catroot2';     Base = 'catroot2' }
                )
                Write-PanelOutput 'Renomeando pastas de cache do Windows Update...' 'INFO'
                foreach ($f in $folders) {
                    if (Test-Path -LiteralPath $f.Path) {
                        try {
                            $newName = "$($f.Base).old_$stamp"
                            Rename-Item -LiteralPath $f.Path -NewName $newName -ErrorAction Stop
                            Write-PanelOutput "  Renomeado: $($f.Path) -> $newName" 'OK'
                        } catch {
                            Write-PanelOutput "  Não foi possível renomear $($f.Path): $($_.Exception.Message)" 'AVISO'
                        }
                    }
                }

                Write-PanelOutput 'Reiniciando serviços...' 'INFO'
                foreach ($s in $services) {
                    try {
                        Start-Service -Name $s -ErrorAction Stop
                        Write-PanelOutput "  Iniciado: $s" 'OK'
                    } catch {
                        Write-PanelOutput "  Aviso ao iniciar $s : $($_.Exception.Message)" 'AVISO'
                    }
                }
                Write-PanelOutput 'Windows Update resetado! Tente buscar atualizações novamente.' 'OK'
                Write-PanelLog -Action 'Reset do Windows Update concluído' -Status 'OK' -LogFile $LogFile
            }

            'sys_chkdsk' {
                Write-PanelOutput 'Executando verificação online do volume C: (chkdsk C: /scan)...' 'INFO'
                $code = Invoke-NativeCommand -FilePath 'chkdsk.exe' -Arguments 'C: /scan'
                if ($code -ne -1) {
                    Write-PanelOutput "chkdsk finalizado (código $code)." $(if ($code -eq 0) { 'OK' } else { 'AVISO' })
                    Write-PanelLog -Action "chkdsk C: /scan (código $code)" -Status 'OK' -LogFile $LogFile
                }
            }

            # =================================================================
            # 2. HARDWARE & DISCOS
            # =================================================================
            'hw_inventory' {
                $cs   = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
                $os   = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue
                $bios = Get-CimInstance -ClassName Win32_BIOS -ErrorAction SilentlyContinue
                $cpu  = Get-CimInstance -ClassName Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
                $gpu  = @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction SilentlyContinue)
                $uCtx = Get-ActiveUserContext

                Write-PanelOutput '--- Identificação ---' 'INFO'
                Write-PanelOutput "  Hostname:          $($env:COMPUTERNAME)" 'TEXT'
                Write-PanelOutput "  Domínio/Workgroup: $($cs.Domain) (No domínio: $($cs.PartOfDomain))" 'TEXT'
                Write-PanelOutput "  Usuário ativo:     $($uCtx.FullUserName)" 'TEXT'
                Write-PanelOutput "  Fabricante/Modelo: $($cs.Manufacturer) / $($cs.Model)" 'TEXT'
                Write-PanelOutput "  Serial/ServiceTag: $($bios.SerialNumber)" 'OK'
                Write-PanelOutput "  BIOS:              $($bios.SMBIOSBIOSVersion)" 'TEXT'

                Write-PanelOutput ''
                Write-PanelOutput '--- Sistema Operacional & Hardware ---' 'INFO'
                if ($os) {
                    $up = (Get-Date) - $os.LastBootUpTime
                    $totalRam = [double]$os.TotalVisibleMemorySize * 1KB
                    $freeRam  = [double]$os.FreePhysicalMemory * 1KB
                    $usedPct  = if ($totalRam -gt 0) { [math]::Round((($totalRam - $freeRam) / $totalRam) * 100, 1) } else { 0 }
                    Write-PanelOutput "  Windows:           $($os.Caption) (Build $($os.BuildNumber) | $($os.OSArchitecture))" 'TEXT'
                    Write-PanelOutput ("  Uptime:            {0}d {1:00}h {2:00}m (Boot: {3:dd/MM/yyyy HH:mm})" -f [int]$up.TotalDays, $up.Hours, $up.Minutes, $os.LastBootUpTime) 'TEXT'
                    Write-PanelOutput ("  Memória RAM:       {0} total | {1} livre ({2}% em uso)" -f (Format-ByteSize $totalRam), (Format-ByteSize $freeRam), $usedPct) 'TEXT'
                }
                if ($cpu) {
                    Write-PanelOutput "  Processador:       $($cpu.Name.Trim()) ($($cpu.NumberOfCores) cores / $($cpu.NumberOfLogicalProcessors) threads)" 'TEXT'
                }
                foreach ($g in $gpu) {
                    Write-PanelOutput "  Vídeo (GPU):       $($g.Name) (Driver: $($g.DriverVersion))" 'TEXT'
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Armazenamento ---' 'INFO'
                Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object {
                    $pct = if ($_.Size -gt 0) { [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1) } else { 0 }
                    Write-PanelOutput ("  {0}: Livre {1} de {2} ({3}%)" -f $_.DriveLetter, (Format-ByteSize $_.SizeRemaining), (Format-ByteSize $_.Size), $pct) 'TEXT'
                }
                Write-PanelLog -Action 'Inventário completo do sistema exibido' -Status 'OK' -LogFile $LogFile
            }

            'hw_disk_health' {
                Write-PanelOutput '--- Discos Físicos ---' 'INFO'
                $disks = Get-PhysicalDisk -ErrorAction SilentlyContinue
                if ($disks) {
                    foreach ($d in $disks) {
                        $sizeGb = [math]::Round($d.Size / 1GB, 1)
                        $lvl    = if ($d.HealthStatus -eq 'Healthy') { 'OK' } else { 'ERRO' }
                        Write-PanelOutput ("  {0} | Tipo: {1} | Saúde: {2} | Status: {3} | Tamanho: {4} GB" -f $d.FriendlyName, $d.MediaType, $d.HealthStatus, $d.OperationalStatus, $sizeGb) $lvl
                        try {
                            $rel = $d | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
                            if ($rel) {
                                $parts = @()
                                if ($null -ne $rel.Temperature -and $rel.Temperature -gt 0) { $parts += "Temp: $($rel.Temperature)°C" }
                                if ($null -ne $rel.Wear) { $parts += "Desgaste: $($rel.Wear)%" }
                                if ($null -ne $rel.ReadErrorsTotal) { $parts += "Erros Leitura: $($rel.ReadErrorsTotal)" }
                                if ($null -ne $rel.WriteErrorsTotal) { $parts += "Erros Escrita: $($rel.WriteErrorsTotal)" }
                                if ($parts.Count -gt 0) {
                                    Write-PanelOutput ("    SMART: " + ($parts -join ' | ')) 'MUTED'
                                }
                            }
                        } catch { }
                    }
                } else {
                    Write-PanelOutput 'Não foi possível consultar Get-PhysicalDisk neste hardware/VM.' 'AVISO'
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Volumes / Espaço Livre ---' 'INFO'
                $vols = Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' }
                foreach ($v in $vols) {
                    $pct = if ($v.Size -gt 0) { [math]::Round(($v.SizeRemaining / $v.Size) * 100, 1) } else { 0 }
                    $lvl = if ($pct -lt 10) { 'ERRO' } elseif ($pct -lt 20) { 'AVISO' } else { 'OK' }
                    Write-PanelOutput ("  {0}: [{1}] Livre: {2} / {3} ({4}%) | FS: {5}" -f $v.DriveLetter, $v.FileSystemLabel, (Format-ByteSize $v.SizeRemaining), (Format-ByteSize $v.Size), $pct, $v.FileSystem) $lvl
                }
                Write-PanelLog -Action 'Verificação de saúde dos discos concluída' -Status 'OK' -LogFile $LogFile
            }

            'hw_battery' {
                $bat = Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue
                if (-not $bat) {
                    Write-PanelOutput 'Nenhuma bateria detectada (este computador parece ser um desktop).' 'AVISO'
                    Write-PanelLog -Action 'Relatório de bateria: sem bateria detectada' -Status 'INFO' -LogFile $LogFile
                    break
                }
                $reportDir  = Resolve-ReportDirectory -RootPath $RootPath -Config $Config
                $reportHtml = Join-Path $reportDir ("Bateria_{0}_{1:yyyyMMdd_HHmm}.html" -f $env:COMPUTERNAME, (Get-Date))
                Write-PanelOutput "Gerando relatório de bateria em: $reportHtml" 'INFO'
                $code = Invoke-NativeCommand -FilePath 'powercfg.exe' -Arguments "/batteryreport /output `"$reportHtml`""
                if ($code -eq 0 -and (Test-Path -LiteralPath $reportHtml)) {
                    Write-PanelOutput 'Relatório gerado! Abrindo no navegador...' 'OK'
                    Start-Process -FilePath $reportHtml
                    Write-PanelLog -Action "Relatório de bateria gerado: $reportHtml" -Status 'OK' -LogFile $LogFile
                } else {
                    Write-PanelOutput 'Não foi possível gerar o relatório de bateria.' 'AVISO'
                }
            }

            'hw_pnp_errors' {
                Write-PanelOutput 'Consultando dispositivos PnP com status diferente de OK...' 'INFO'
                $errors = @(Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.Status -ne 'OK' })
                if ($errors.Count -eq 0) {
                    Write-PanelOutput 'Nenhum dispositivo com erro encontrado!' 'OK'
                    Write-PanelLog -Action 'Verificação PnP: 0 erros' -Status 'OK' -LogFile $LogFile
                } else {
                    Write-PanelOutput "Encontrados $($errors.Count) dispositivo(s) com alerta/erro:" 'AVISO'
                    foreach ($e in $errors) {
                        Write-PanelOutput ("  [{0}] {1} - {2}" -f $e.Status, $e.Class, $e.FriendlyName) 'AVISO'
                    }
                    Write-PanelLog -Action "Dispositivos com erro encontrados: $($errors.Count)" -Status 'ALERTA' -LogFile $LogFile
                }
            }

            'hw_perfmon' {
                Write-PanelOutput 'Abrindo Monitor de Recursos (perfmon /res)...' 'INFO'
                Start-Process -FilePath 'perfmon.exe' -ArgumentList '/res'
                Write-PanelLog -Action 'Monitor de Recursos aberto' -Status 'OK' -LogFile $LogFile
            }

            # =================================================================
            # 3. REDE & INTERNET
            # =================================================================
            'net_connectivity' {
                $gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop
                if ($gw) {
                    Write-PanelOutput '--- Gateway Padrão ---' 'INFO'
                    $p = Test-Connection -ComputerName $gw -Count 2 -ErrorAction SilentlyContinue
                    if ($p) {
                        $avg = [math]::Round(($p | Measure-Object ResponseTime -Average).Average, 1)
                        Write-PanelOutput "  Gateway ($gw): OK (${avg} ms)" 'OK'
                    } else {
                        Write-PanelOutput "  Gateway ($gw): SEM RESPOSTA" 'ERRO'
                    }
                }

                $cs = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
                $internalTargets = @()
                if ($cs -and $cs.PartOfDomain -and $cs.Domain) { $internalTargets += $cs.Domain }
                if ($Config.CustomEnvironment.ExpectedDomain -and ($Config.CustomEnvironment.ExpectedDomain -notin $internalTargets)) {
                    $internalTargets += $Config.CustomEnvironment.ExpectedDomain
                }
                foreach ($ch in @($Config.CustomEnvironment.CustomHosts)) {
                    if ($ch -and ($ch -notin $internalTargets)) { $internalTargets += $ch }
                }

                if ($internalTargets.Count -gt 0) {
                    Write-PanelOutput ''
                    Write-PanelOutput '--- Rede Corporativa / Alvos Internos ---' 'INFO'
                    foreach ($h in $internalTargets) {
                        $p = Test-Connection -ComputerName $h -Count 2 -ErrorAction SilentlyContinue
                        if ($p) {
                            $avg = [math]::Round(($p | Measure-Object ResponseTime -Average).Average, 1)
                            Write-PanelOutput "  $h -> OK (${avg} ms)" 'OK'
                        } else {
                            Write-PanelOutput "  $h -> SEM RESPOSTA" 'AVISO'
                        }
                    }
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Internet / Externo ---' 'INFO'
                foreach ($h in @($Config.Connectivity.ExternalHosts)) {
                    $p = Test-Connection -ComputerName $h -Count 2 -ErrorAction SilentlyContinue
                    if ($p) {
                        $avg = [math]::Round(($p | Measure-Object ResponseTime -Average).Average, 1)
                        Write-PanelOutput "  $h -> OK (${avg} ms)" 'OK'
                    } else {
                        Write-PanelOutput "  $h -> SEM RESPOSTA" 'ERRO'
                    }
                }
                Write-PanelLog -Action 'Teste de conectividade completo concluído' -Status 'OK' -LogFile $LogFile
            }

            'net_info' {
                Write-PanelOutput '--- Resumo dos Adaptadores Ativos ---' 'INFO'
                $cfgs = Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4Address }
                foreach ($c in $cfgs) {
                    $ips = ($c.IPv4Address | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', '
                    $gw  = if ($c.IPv4DefaultGateway) { $c.IPv4DefaultGateway.NextHop } else { '-' }
                    $dns = ($c.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | Select-Object -ExpandProperty ServerAddresses) -join ', '
                    Write-PanelOutput "  Adaptador: $($c.InterfaceAlias)" 'OK'
                    Write-PanelOutput "    IPv4: $ips | Gateway: $gw" 'TEXT'
                    Write-PanelOutput "    DNS:  $dns" 'TEXT'
                }
                Write-PanelOutput ''
                Write-PanelOutput '--- Saída Completa (ipconfig /all) ---' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'ipconfig.exe' -Arguments '/all')
                Write-PanelLog -Action 'Consulta de informações de rede' -Status 'OK' -LogFile $LogFile
            }

            'net_flushdns' {
                [void](Invoke-NativeCommand -FilePath 'ipconfig.exe' -Arguments '/flushdns')
                [void](Invoke-NativeCommand -FilePath 'ipconfig.exe' -Arguments '/registerdns')
                Write-PanelOutput 'Cache de DNS limpo e registro atualizado.' 'OK'
                Write-PanelLog -Action 'Cache DNS limpo' -Status 'OK' -LogFile $LogFile
            }

            'net_reset' {
                $cmds = @(
                    @{ Exe = 'ipconfig.exe'; Args = '/release' },
                    @{ Exe = 'ipconfig.exe'; Args = '/flushdns' },
                    @{ Exe = 'ipconfig.exe'; Args = '/renew' },
                    @{ Exe = 'netsh.exe';    Args = 'winsock reset' },
                    @{ Exe = 'netsh.exe';    Args = 'int ip reset' }
                )
                foreach ($c in $cmds) {
                    $rc = Invoke-NativeCommand -FilePath $c.Exe -Arguments $c.Args
                    if ($rc -eq -1) { break }
                }
                Write-PanelOutput ''
                Write-PanelOutput 'Reset de rede concluído! Recomenda-se reiniciar o computador para aplicar o Winsock/IP.' 'AVISO'
                Write-PanelLog -Action 'Reset completo de rede executado' -Status 'OK' -LogFile $LogFile
            }

            'net_wifi_profiles' {
                Write-PanelOutput '--- Interface Wi-Fi Ativa ---' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'netsh.exe' -Arguments 'wlan show interfaces')
                Write-PanelOutput ''
                Write-PanelOutput '--- Perfis Wi-Fi Salvos ---' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'netsh.exe' -Arguments 'wlan show profiles')
                Write-PanelLog -Action 'Diagnóstico Wi-Fi executado' -Status 'OK' -LogFile $LogFile
            }

            'net_ncpa' {
                Write-PanelOutput 'Abrindo Conexões de Rede (ncpa.cpl)...' 'INFO'
                Start-Process -FilePath 'ncpa.cpl'
                Write-PanelLog -Action 'Conexões de Rede aberto' -Status 'OK' -LogFile $LogFile
            }

            # =================================================================
            # 4. DOMÍNIO & SEGURANÇA
            # =================================================================
            'ad_status' {
                $cs = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
                if (-not $cs -or -not $cs.PartOfDomain) {
                    $wg = if ($cs) { $cs.Domain } else { 'WORKGROUP' }
                    Write-PanelOutput "Este computador não está ingressado em um Active Directory local (Workgroup: $wg)." 'AVISO'
                    Write-PanelOutput 'Dica: se a empresa usa Microsoft 365 / Entra ID, utilize a rotina #22 (dsregcmd /status).' 'MUTED'
                    Write-PanelLog -Action "Status AD: computador fora do domínio ($wg)" -Status 'INFO' -LogFile $LogFile
                    break
                }
                Write-PanelOutput "Domínio atual: $($cs.Domain)" 'INFO'
                try {
                    $dns = Resolve-DnsName -Name $cs.Domain -Type A -ErrorAction Stop | Where-Object IPAddress
                    foreach ($rec in $dns) {
                        Write-PanelOutput "  DC DNS A: $($rec.IPAddress)" 'OK'
                    }
                } catch {
                    Write-PanelOutput "Falha ao resolver DNS de $($cs.Domain): $($_.Exception.Message)" 'ERRO'
                }

                $ok = $false
                try {
                    $ok = Test-ComputerSecureChannel -ErrorAction Stop
                } catch {
                    Write-PanelOutput "Erro ao testar canal seguro: $($_.Exception.Message)" 'ERRO'
                }

                if ($ok) {
                    Write-PanelOutput 'Canal seguro com o controlador de domínio está ÍNTEGRO (OK).' 'OK'
                    Write-PanelLog -Action "Canal seguro AD ($($cs.Domain)): OK" -Status 'OK' -LogFile $LogFile
                } else {
                    Write-PanelOutput 'Canal seguro com o domínio FALHOU. Verifique rede/DNS/VPN ou confiança da máquina.' 'ERRO'
                    Write-PanelLog -Action "Canal seguro AD ($($cs.Domain)): FALHA" -Status 'ERRO' -LogFile $LogFile
                }

                Write-PanelOutput ''
                Write-PanelOutput 'Consultando controlador de domínio ativo (nltest)...' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'nltest.exe' -Arguments "/dsgetdc:$($cs.Domain)")
            }

            'ad_gpupdate' {
                Write-PanelOutput 'Aplicando políticas de computador e usuário (gpupdate /force)...' 'INFO'
                $code = Invoke-NativeCommand -FilePath 'gpupdate.exe' -Arguments '/force'
                if ($code -eq 0) {
                    Write-PanelOutput 'Políticas de grupo atualizadas com sucesso!' 'OK'
                    Write-PanelLog -Action 'gpupdate /force concluído com sucesso' -Status 'OK' -LogFile $LogFile
                } elseif ($code -ne -1) {
                    Write-PanelOutput "gpupdate retornou código $code." 'AVISO'
                    Write-PanelLog -Action "gpupdate retornou código $code" -Status 'AVISO' -LogFile $LogFile
                }
            }

            'sec_av_firewall' {
                Write-PanelOutput '--- Antivírus / EDR (Windows Security Center) ---' 'INFO'
                $avs = @(Get-AntivirusProducts)
                if ($avs.Count -eq 0) {
                    Write-PanelOutput '  Nenhum produto reportado via SecurityCenter2 (em Windows Server isso é normal).' 'AVISO'
                } else {
                    foreach ($av in $avs) {
                        $lvl = if ($av.Enabled -and $av.Updated) { 'OK' } elseif ($av.Enabled) { 'AVISO' } else { 'ERRO' }
                        Write-PanelOutput ("  {0} | Ativo: {1} | Assinaturas em dia: {2} ({3})" -f $av.Name, $av.Enabled, $av.Updated, $av.StateHex) $lvl
                    }
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Perfis de Firewall do Windows ---' 'INFO'
                Get-NetFirewallProfile -ErrorAction SilentlyContinue | ForEach-Object {
                    Write-PanelOutput ("  {0,-10} | Status: {1,-10} | Entrada padrão: {2}" -f $_.Name, $(if ($_.Enabled) { 'Ligado' } else { 'Desligado' }), $_.DefaultInboundAction) $(if ($_.Enabled) { 'OK' } else { 'AVISO' })
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- BitLocker (Criptografia de Disco) ---' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'manage-bde.exe' -Arguments '-status')
                Write-PanelLog -Action 'Auditoria de Antivírus, Firewall e BitLocker concluída' -Status 'OK' -LogFile $LogFile
            }

            'sec_local_admins' {
                Write-PanelOutput '--- Membros do Grupo Administradores (SID S-1-5-32-544) ---' 'INFO'
                try {
                    $adminGroup = ([Security.Principal.SecurityIdentifier]'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value.Split('\')[-1]
                    $members = @(Get-LocalGroupMember -Name $adminGroup -ErrorAction Stop)
                    foreach ($m in $members) {
                        Write-PanelOutput ("  {0} ({1} | {2})" -f $m.Name, $m.ObjectClass, $m.PrincipalSource) 'TEXT'
                    }
                } catch {
                    Write-PanelOutput "Fallback via net localgroup ($($_.Exception.Message))" 'MUTED'
                    [void](Invoke-NativeCommand -FilePath 'net.exe' -Arguments 'localgroup Administradores')
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Contas de Usuário Locais ---' 'INFO'
                Get-LocalUser -ErrorAction SilentlyContinue | ForEach-Object {
                    $lvl = if ($_.Enabled) { 'OK' } else { 'MUTED' }
                    Write-PanelOutput ("  {0,-20} | Ativa: {1,-5} | Último logon: {2}" -f $_.Name, $_.Enabled, $(if ($_.LastLogon) { $_.LastLogon.ToString('dd/MM/yyyy HH:mm') } else { 'Nunca' })) $lvl
                }
                Write-PanelLog -Action 'Auditoria de contas locais e administradores concluída' -Status 'OK' -LogFile $LogFile
            }

            'sec_entra_status' {
                Write-PanelOutput 'Consultando estado Entra ID / Azure AD / MDM (dsregcmd /status)...' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'dsregcmd.exe' -Arguments '/status')
                Write-PanelLog -Action 'Consulta dsregcmd /status concluída' -Status 'OK' -LogFile $LogFile
            }

            # =================================================================
            # 5. OFFICE & E-MAIL
            # =================================================================
            'office_license' {
                Write-PanelOutput '--- Produtos Microsoft Office Instalados ---' 'INFO'
                $offices = Get-InstalledOfficeSummary
                if ($offices.Count -gt 0) {
                    foreach ($of in $offices) {
                        Write-PanelOutput "  $($of.DisplayName) (v$($of.DisplayVersion))" 'OK'
                    }
                } else {
                    Write-PanelOutput '  Nenhum produto Office detectado no registro.' 'AVISO'
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Status da Licença (OSPP.VBS /dstatus) ---' 'INFO'
                $osppPaths = @(
                    'C:\Program Files\Microsoft Office\Office16\OSPP.VBS',
                    'C:\Program Files (x86)\Microsoft Office\Office16\OSPP.VBS',
                    'C:\Program Files\Microsoft Office\root\Office16\OSPP.VBS',
                    'C:\Program Files (x86)\Microsoft Office\root\Office16\OSPP.VBS'
                )
                $ospp = $osppPaths | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
                if ($ospp) {
                    [void](Invoke-NativeCommand -FilePath 'cscript.exe' -Arguments "//nologo `"$ospp`" /dstatus")
                } else {
                    Write-PanelOutput 'OSPP.VBS não encontrado nos caminhos padrão do Office 16.' 'AVISO'
                }
                Write-PanelLog -Action 'Verificação de licença do Office concluída' -Status 'OK' -LogFile $LogFile
            }

            'office_repair' {
                $c2rPaths = @(
                    'C:\Program Files\Common Files\Microsoft Shared\ClickToRun\OfficeClickToRun.exe',
                    'C:\Program Files (x86)\Common Files\Microsoft Shared\ClickToRun\OfficeClickToRun.exe'
                )
                $c2r = $c2rPaths | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
                if ($c2r) {
                    Write-PanelOutput 'Iniciando Reparo Rápido do Microsoft Office (Click-to-Run)...' 'INFO'
                    Start-Process -FilePath $c2r -ArgumentList 'scenario=Repair platform=x64 culture=pt-br RepairType=QuickRepair DisplayLevel=True'
                    Write-PanelOutput 'Assistente de Reparo do Office iniciado na tela.' 'OK'
                    Write-PanelLog -Action 'Reparo Rápido do Office iniciado' -Status 'OK' -LogFile $LogFile
                } else {
                    Write-PanelOutput 'OfficeClickToRun.exe não encontrado. Abrindo Programas e Recursos (appwiz.cpl)...' 'AVISO'
                    Start-Process -FilePath 'appwiz.cpl'
                    Write-PanelLog -Action 'appwiz.cpl aberto para reparo do Office' -Status 'AVISO' -LogFile $LogFile
                }
            }

            'office_otp' {
                $otpLocal = Join-Path $RootPath 'Ferramentas\OfficeToolPlus\Office Tool Plus.exe'
                if (Test-Path -LiteralPath $otpLocal) {
                    Write-PanelOutput "Abrindo Office Tool Plus local: $otpLocal" 'OK'
                    Start-Process -FilePath $otpLocal
                    Write-PanelLog -Action 'Office Tool Plus local aberto' -Status 'OK' -LogFile $LogFile
                    break
                }

                Write-PanelOutput 'Não encontrado em Ferramentas\. Buscando última release oficial no GitHub...' 'INFO'
                try {
                    $ProgressPreference = 'SilentlyContinue'
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    $release = Invoke-RestMethod -Uri $Config.Office.OfficeToolPlusRepo -UseBasicParsing -TimeoutSec 20
                    $asset = $release.assets | Where-Object { $_.name -like '*with_runtime*x64*.zip' } | Select-Object -First 1
                    if (-not $asset) {
                        $asset = $release.assets | Where-Object { $_.name -like '*.zip' } | Select-Object -First 1
                    }
                    if (-not $asset) { throw 'Nenhum arquivo .zip encontrado na release.' }

                    $userCtx   = Get-ActiveUserContext
                    $pastaTemp = Join-Path $userCtx.ProfilePath 'Downloads\Temp'
                    New-Item -ItemType Directory -Path $pastaTemp -Force | Out-Null

                    $zipPath = Join-Path $pastaTemp $asset.name
                    $destOTP = Join-Path $pastaTemp 'OfficeToolPlus'

                    Write-PanelOutput "Baixando $($asset.name) para $pastaTemp ..." 'INFO'
                    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath -UseBasicParsing
                    Write-PanelOutput 'Extraindo pacote...' 'INFO'
                    Expand-Archive -Path $zipPath -DestinationPath $destOTP -Force

                    $exeBaixado = Get-ChildItem -LiteralPath $destOTP -Filter 'Office Tool Plus.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($exeBaixado) {
                        Write-PanelOutput "Concluído! Abrindo: $($exeBaixado.FullName)" 'OK'
                        Start-Process -FilePath $exeBaixado.FullName
                        Write-PanelLog -Action "Office Tool Plus baixado e aberto ($($asset.name))" -Status 'OK' -LogFile $LogFile
                    } else {
                        throw 'Executável não localizado após extração.'
                    }
                } catch {
                    Write-PanelOutput "Download automático falhou ($($_.Exception.Message)). Abrindo página oficial..." 'AVISO'
                    Start-Process -FilePath $Config.Office.OfficeToolPlusFallbackUrl
                    Write-PanelLog -Action 'Office Tool Plus: aberto link oficial' -Status 'AVISO' -LogFile $LogFile
                }
            }

            'office_portal' {
                $url = if ($Config.Office.PortalUrl) { $Config.Office.PortalUrl } else { 'https://myaccount.microsoft.com/' }
                Write-PanelOutput "Abrindo portal no navegador: $url" 'OK'
                Start-Process -FilePath $url
                Write-PanelLog -Action 'Portal Microsoft 365 aberto' -Status 'OK' -LogFile $LogFile
            }

            'mail_outlook_diag' {
                $userCtx = Get-ActiveUserContext
                Write-PanelOutput "Usuário ativo detectado: $($userCtx.FullUserName) ($($userCtx.ProfilePath))" 'INFO'

                $outlookExe = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\OUTLOOK.EXE' -ErrorAction SilentlyContinue).'(default)'
                if ($outlookExe) {
                    Write-PanelOutput "Executável Outlook: $($outlookExe.Trim('"'))" 'OK'
                } else {
                    Write-PanelOutput 'Outlook clássico não encontrado no registro.' 'AVISO'
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Arquivos PST / OST encontrados no perfil do usuário ---' 'INFO'
                $searchRoots = @(
                    (Join-Path $userCtx.ProfilePath 'Documents\Arquivos do Outlook'),
                    (Join-Path $userCtx.ProfilePath 'Documents\Outlook Files'),
                    (Join-Path $userCtx.ProfilePath 'AppData\Local\Microsoft\Outlook')
                ) | Where-Object { Test-Path -LiteralPath $_ }

                $dataFiles = @()
                foreach ($sr in $searchRoots) {
                    $dataFiles += Get-ChildItem -LiteralPath $sr -Include '*.pst', '*.ost' -Recurse -File -ErrorAction SilentlyContinue
                }

                if ($dataFiles.Count -gt 0) {
                    foreach ($df in ($dataFiles | Sort-Object Length -Descending)) {
                        $lvl = if ($df.Length -ge 40GB) { 'ERRO' } elseif ($df.Length -ge 20GB) { 'AVISO' } else { 'OK' }
                        Write-PanelOutput ("  {0} | Tamanho: {1} | Modificado: {2:dd/MM/yyyy HH:mm}" -f $df.FullName, (Format-ByteSize $df.Length), $df.LastWriteTime) $lvl
                    }
                    Write-PanelOutput 'Dica: arquivos PST/OST acima de 40 GB costumam causar lentidão ou travamentos no Outlook.' 'MUTED'
                } else {
                    Write-PanelOutput '  Nenhum arquivo .pst ou .ost encontrado nas pastas padrão.' 'MUTED'
                }

                $customMail = @($Config.CustomEnvironment.CustomMailServers)
                if ($customMail.Count -gt 0) {
                    Write-PanelOutput ''
                    Write-PanelOutput '--- Teste de Servidores de E-mail Customizados (config.json) ---' 'INFO'
                    foreach ($srv in $customMail) {
                        if (-not $srv.Host -or -not $srv.Port) { continue }
                        $okPort = Test-TcpPort -ComputerName $srv.Host -Port ([int]$srv.Port)
                        Write-PanelOutput ("  {0} ({1}:{2}) -> {3}" -f $srv.Name, $srv.Host, $srv.Port, $(if ($okPort) { 'CONECTADO' } else { 'SEM RESPOSTA' })) $(if ($okPort) { 'OK' } else { 'ERRO' })
                    }
                }
                Write-PanelLog -Action 'Diagnóstico do Outlook concluído' -Status 'OK' -LogFile $LogFile
            }

            'mail_outlook_safe' {
                $p = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\OUTLOOK.EXE' -ErrorAction SilentlyContinue).'(default)'
                $exe = if ($p) { $p.Trim('"') } else { $null }
                if ($exe -and (Test-Path -LiteralPath $exe)) {
                    Write-PanelOutput "Abrindo Outlook em Modo Seguro: `"$exe`" /safe" 'OK'
                    Start-Process -FilePath $exe -ArgumentList '/safe'
                    Write-PanelLog -Action 'Outlook aberto em Modo Seguro' -Status 'OK' -LogFile $LogFile
                } else {
                    Write-PanelOutput 'Outlook não encontrado neste computador.' 'ERRO'
                    Write-PanelLog -Action 'Outlook não encontrado para Modo Seguro' -Status 'ERRO' -LogFile $LogFile
                }
            }

            # =================================================================
            # 6. IMPRESSÃO
            # =================================================================
            'print_clear' {
                Write-PanelOutput 'Parando serviço Spooler de Impressão...' 'INFO'
                Stop-Service -Name Spooler -Force -ErrorAction Stop
                $spoolDir = 'C:\Windows\System32\spool\PRINTERS'
                $files = @(Get-ChildItem -LiteralPath $spoolDir -Force -ErrorAction SilentlyContinue)
                $count = $files.Count
                if ($count -gt 0) {
                    $files | Remove-Item -Force -ErrorAction SilentlyContinue
                }
                Write-PanelOutput 'Reiniciando serviço Spooler...' 'INFO'
                Start-Service -Name Spooler -ErrorAction Stop
                Write-PanelOutput "Fila de impressão limpa ($count arquivo(s) removido(s)) e Spooler reiniciado!" 'OK'
                Write-PanelLog -Action "Fila de impressão limpa ($count arquivos)" -Status 'OK' -LogFile $LogFile
            }

            'print_list' {
                $printers = @(Get-Printer -ErrorAction SilentlyContinue)
                if ($printers.Count -eq 0) {
                    Write-PanelOutput 'Nenhuma impressora encontrada (ou serviço Spooler parado).' 'AVISO'
                } else {
                    Write-PanelOutput "Total de impressoras instaladas: $($printers.Count)" 'INFO'
                    Write-PanelOutput ''
                    foreach ($pr in $printers) {
                        $lvl = if ($pr.PrinterStatus -eq 'Normal') { 'OK' } else { 'AVISO' }
                        Write-PanelOutput ("  {0}" -f $pr.Name) $lvl
                        Write-PanelOutput ("    Driver: {0} | Porta: {1} | Status: {2}" -f $pr.DriverName, $pr.PortName, $pr.PrinterStatus) 'MUTED'
                    }
                }
                Write-PanelLog -Action "Impressoras listadas ($($printers.Count))" -Status 'OK' -LogFile $LogFile
            }

            'print_panel' {
                Write-PanelOutput 'Abrindo Dispositivos e Impressoras...' 'INFO'
                Start-Process -FilePath 'control.exe' -ArgumentList 'printers'
                Write-PanelLog -Action 'Painel de impressoras aberto' -Status 'OK' -LogFile $LogFile
            }

            # =================================================================
            # 7. DRIVERS & APPS
            # =================================================================
            'sw_devmgmt' {
                Write-PanelOutput 'Abrindo Gerenciador de Dispositivos (devmgmt.msc)...' 'INFO'
                Start-Process -FilePath 'devmgmt.msc'
                Write-PanelLog -Action 'Gerenciador de Dispositivos aberto' -Status 'OK' -LogFile $LogFile
            }

            'sw_wupdate' {
                Write-PanelOutput 'Abrindo Windows Update e Atualizações Opcionais (Drivers)...' 'INFO'
                Start-Process -FilePath 'ms-settings:windowsupdate'
                Start-Sleep -Milliseconds 400
                Start-Process -FilePath 'ms-settings:windowsupdate-optionalupdates'
                Write-PanelLog -Action 'Windows Update / drivers opcionais abertos' -Status 'OK' -LogFile $LogFile
            }

            'sw_winget_list' {
                if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
                    Write-PanelOutput 'Winget não está instalado ou não está no PATH desta máquina.' 'AVISO'
                    Write-PanelLog -Action 'Winget não disponível' -Status 'AVISO' -LogFile $LogFile
                    break
                }
                Write-PanelOutput 'Consultando atualizações disponíveis via Winget (somente listagem)...' 'INFO'
                [void](Invoke-NativeCommand -FilePath 'winget.exe' -Arguments 'upgrade --accept-source-agreements')
                Write-PanelLog -Action 'Listagem winget upgrade concluída' -Status 'OK' -LogFile $LogFile
            }

            'sw_installed' {
                Write-PanelOutput 'Consultando programas instalados (registro 64/32 bits)...' 'INFO'
                $keys = @(
                    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
                )
                $apps = @(Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue |
                    Where-Object { $_.DisplayName -and $_.DisplayName.Trim().Length -gt 0 } |
                    Sort-Object DisplayName -Unique)
                Write-PanelOutput "Total encontrado: $($apps.Count) aplicativo(s)" 'OK'
                Write-PanelOutput ''
                foreach ($a in $apps) {
                    $ver = if ($a.DisplayVersion) { "v$($a.DisplayVersion)" } else { '-' }
                    $pub = if ($a.Publisher) { " | $($a.Publisher)" } else { '' }
                    Write-PanelOutput ("  {0} ({1}){2}" -f $a.DisplayName.Trim(), $ver, $pub) 'TEXT'
                }
                Write-PanelLog -Action "Programas instalados listados ($($apps.Count))" -Status 'OK' -LogFile $LogFile
            }

            'sw_startup' {
                Write-PanelOutput '--- Chaves Run (HKLM e HKCU) ---' 'INFO'
                $runKeys = @(
                    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
                    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
                    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
                )
                foreach ($rk in $runKeys) {
                    if (-not (Test-Path -LiteralPath $rk)) { continue }
                    $props = Get-ItemProperty -LiteralPath $rk -ErrorAction SilentlyContinue
                    $names = $props.PSObject.Properties | Where-Object { $_.Name -notin 'PSPath', 'PSParentPath', 'PSChildName', 'PSDrive', 'PSProvider' }
                    if ($names) {
                        Write-PanelOutput "  [$rk]" 'MUTED'
                        foreach ($p in $names) {
                            Write-PanelOutput ("    {0} -> {1}" -f $p.Name, $p.Value) 'TEXT'
                        }
                    }
                }

                Write-PanelOutput ''
                Write-PanelOutput '--- Pastas Inicializar (Startup) ---' 'INFO'
                $uCtx = Get-ActiveUserContext
                $startupDirs = @(
                    'C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp',
                    (Join-Path $uCtx.ProfilePath 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup')
                ) | Where-Object { Test-Path -LiteralPath $_ }
                foreach ($sd in $startupDirs) {
                    $items = @(Get-ChildItem -LiteralPath $sd -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' })
                    if ($items.Count -gt 0) {
                        Write-PanelOutput "  [$sd]" 'MUTED'
                        foreach ($it in $items) { Write-PanelOutput "    $($it.Name)" 'TEXT' }
                    }
                }
                Write-PanelLog -Action 'Verificação de programas na inicialização concluída' -Status 'OK' -LogFile $LogFile
            }

            # =================================================================
            # 8. LOGS & RELATÓRIOS
            # =================================================================
            'ti_export_report' {
                $reportDir  = Resolve-ReportDirectory -RootPath $RootPath -Config $Config
                $stamp      = Get-Date -Format 'yyyyMMdd_HHmmss'
                $reportFile = Join-Path $reportDir ("Relatorio_{0}_{1}.txt" -f $env:COMPUTERNAME, $stamp)

                Write-PanelOutput 'Coletando dados técnicos completos da máquina...' 'INFO'
                $sb = New-Object System.Text.StringBuilder
                [void]$sb.AppendLine("======================================================================")
                [void]$sb.AppendLine("  RELATORIO TECNICO DE SUPORTE - $($Config.AppName.ToUpper()) v$($Config.Version)")
                [void]$sb.AppendLine("  Gerado em: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')")
                [void]$sb.AppendLine("======================================================================")
                [void]$sb.AppendLine('')

                $cs   = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue
                $os   = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue
                $bios = Get-CimInstance -ClassName Win32_BIOS -ErrorAction SilentlyContinue
                $cpu  = Get-CimInstance -ClassName Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
                $uCtx = Get-ActiveUserContext

                [void]$sb.AppendLine('[SISTEMA E HARDWARE]')
                [void]$sb.AppendLine("Hostname:          $($env:COMPUTERNAME)")
                [void]$sb.AppendLine("Usuario Ativo:     $($uCtx.FullUserName)")
                [void]$sb.AppendLine("Dominio:           $($cs.Domain) (No dominio: $($cs.PartOfDomain))")
                [void]$sb.AppendLine("Fabricante/Modelo: $($cs.Manufacturer) / $($cs.Model)")
                [void]$sb.AppendLine("Serial/ServiceTag: $($bios.SerialNumber)")
                if ($os) {
                    $up = (Get-Date) - $os.LastBootUpTime
                    [void]$sb.AppendLine("Windows:           $($os.Caption) (Build $($os.BuildNumber) $($os.OSArchitecture))")
                    [void]$sb.AppendLine("Ultimo Boot:       $($os.LastBootUpTime.ToString('dd/MM/yyyy HH:mm:ss')) (Uptime: $([int]$up.TotalDays)d $($up.Hours)h $($up.Minutes)m)")
                    [void]$sb.AppendLine("RAM Total/Livre:   $(Format-ByteSize ([double]$os.TotalVisibleMemorySize * 1KB)) / $(Format-ByteSize ([double]$os.FreePhysicalMemory * 1KB))")
                }
                if ($cpu) { [void]$sb.AppendLine("CPU:               $($cpu.Name.Trim())") }
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[REDE]')
                Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4Address } | ForEach-Object {
                    $ips = ($_.IPv4Address | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', '
                    $gw  = if ($_.IPv4DefaultGateway) { $_.IPv4DefaultGateway.NextHop } else { '-' }
                    $dns = ($_.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | Select-Object -ExpandProperty ServerAddresses) -join ', '
                    [void]$sb.AppendLine("Interface: $($_.InterfaceAlias) | IPv4: $ips | GW: $gw | DNS: $dns")
                }
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[DISCOS E VOLUMES]')
                Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object {
                    [void]$sb.AppendLine("Disco: $($_.FriendlyName) | $($_.MediaType) | Saude: $($_.HealthStatus) | $([math]::Round($_.Size / 1GB, 1)) GB")
                }
                Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object {
                    [void]$sb.AppendLine("Volume $($_.DriveLetter): Livre $(Format-ByteSize $_.SizeRemaining) de $(Format-ByteSize $_.Size)")
                }
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[SEGURANCA / OFFICE / ACESSO REMOTO]')
                foreach ($av in @(Get-AntivirusProducts)) {
                    [void]$sb.AppendLine("Antivirus: $($av.Name) | Ativo: $($av.Enabled) | Atualizado: $($av.Updated)")
                }
                foreach ($of in (Get-InstalledOfficeSummary)) {
                    [void]$sb.AppendLine("Office: $($of.DisplayName) (v$($of.DisplayVersion))")
                }
                $rem = Get-RemoteAccessSummary
                [void]$sb.AppendLine("RDP: $($rem.RdpEnabled) | AnyDesk: $($rem.AnyDeskStatus) (ID: $($rem.AnyDeskId)) | TeamViewer: $($rem.TeamViewer) | RustDesk: $($rem.RustDesk)")
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[DISPOSITIVOS COM ERRO]')
                $pnpErr = @(Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.Status -ne 'OK' })
                if ($pnpErr.Count -eq 0) {
                    [void]$sb.AppendLine('Nenhum dispositivo com erro.')
                } else {
                    foreach ($e in $pnpErr) {
                        [void]$sb.AppendLine("[$($e.Status)] $($e.Class) - $($e.FriendlyName)")
                    }
                }
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[IMPRESSORAS]')
                $printers = @(Get-Printer -ErrorAction SilentlyContinue)
                if ($printers.Count -eq 0) {
                    [void]$sb.AppendLine('Nenhuma impressora listada.')
                } else {
                    foreach ($pr in $printers) {
                        [void]$sb.AppendLine("$($pr.Name) | Porta: $($pr.PortName) | Status: $($pr.PrinterStatus)")
                    }
                }
                [void]$sb.AppendLine('')

                [void]$sb.AppendLine('[ULTIMOS 15 EVENTOS CRITICOS/ERRO - SYSTEM E APPLICATION]')
                try {
                    $evts = Get-WinEvent -FilterHashtable @{ LogName = 'System', 'Application'; Level = 1, 2 } -MaxEvents 15 -ErrorAction SilentlyContinue
                    foreach ($ev in $evts) {
                        $msgOneLine = (($ev.Message -replace '\r?\n', ' ') -replace '\s+', ' ').Trim()
                        if ($msgOneLine.Length -gt 180) { $msgOneLine = $msgOneLine.Substring(0, 180) + '...' }
                        [void]$sb.AppendLine(("{0:dd/MM/yyyy HH:mm:ss} [{1}] {2} (ID {3}): {4}" -f $ev.TimeCreated, $ev.LogName, $ev.ProviderName, $ev.Id, $msgOneLine))
                    }
                } catch {
                    [void]$sb.AppendLine('Nao foi possivel ler o Visualizador de Eventos.')
                }

                Set-Content -LiteralPath $reportFile -Value $sb.ToString() -Encoding UTF8
                Write-PanelOutput "Relatório salvo em: $reportFile" 'OK'
                Write-PanelLog -Action "Relatório exportado: $reportFile" -Status 'OK' -LogFile $LogFile
                Start-Process -FilePath 'explorer.exe' -ArgumentList "/select,`"$reportFile`""
            }

            'ti_view_log' {
                Write-PanelOutput "Arquivo de log atual: $LogFile" 'INFO'
                Write-PanelOutput ''
                if (Test-Path -LiteralPath $LogFile) {
                    $lines = Get-Content -LiteralPath $LogFile -Encoding UTF8 -ErrorAction SilentlyContinue
                    if ($lines) {
                        foreach ($l in $lines) {
                            $lvl = if ($l -match '\[ERRO\]') { 'ERRO' } elseif ($l -match '\[(AVISO|ALERTA)\]') { 'AVISO' } else { 'TEXT' }
                            Write-PanelOutput $l $lvl
                        }
                    } else {
                        Write-PanelOutput 'O arquivo de log ainda está vazio.' 'MUTED'
                    }
                } else {
                    Write-PanelOutput 'Nenhum registro encontrado para este computador ainda.' 'AVISO'
                }
            }

            'ti_event_errors' {
                Write-PanelOutput 'Consultando últimos 15 eventos Crítico/Erro (System e Application)...' 'INFO'
                Write-PanelOutput ''
                try {
                    $evts = @(Get-WinEvent -FilterHashtable @{ LogName = 'System', 'Application'; Level = 1, 2 } -MaxEvents 15 -ErrorAction Stop)
                    if ($evts.Count -eq 0) {
                        Write-PanelOutput 'Nenhum evento crítico ou de erro encontrado!' 'OK'
                    } else {
                        foreach ($ev in $evts) {
                            $lvl = if ($ev.Level -eq 1) { 'ERRO' } else { 'AVISO' }
                            $msg = (($ev.Message -replace '\r?\n', ' ') -replace '\s+', ' ').Trim()
                            if ($msg.Length -gt 160) { $msg = $msg.Substring(0, 160) + '...' }
                            Write-PanelOutput ("[{0:dd/MM HH:mm:ss}] [{1}] {2} (ID {3})" -f $ev.TimeCreated, $ev.LogName, $ev.ProviderName, $ev.Id) $lvl
                            Write-PanelOutput "  $msg" 'MUTED'
                        }
                    }
                } catch {
                    Write-PanelOutput "Não foi possível ler os eventos: $($_.Exception.Message)" 'AVISO'
                }
                Write-PanelLog -Action 'Consulta de eventos críticos do Event Viewer concluída' -Status 'OK' -LogFile $LogFile
            }

            'ti_remote_info' {
                $rem = Get-RemoteAccessSummary
                Write-PanelOutput ("RDP (Área de Trabalho Remota): " + $(if ($rem.RdpEnabled) { 'HABILITADO' } else { 'Desabilitado' })) $(if ($rem.RdpEnabled) { 'OK' } else { 'MUTED' })
                Write-PanelOutput ("AnyDesk:    {0}{1}" -f $rem.AnyDeskStatus, $(if ($rem.AnyDeskId) { "  |  ID: $($rem.AnyDeskId)" } else { '' })) $(if ($rem.AnyDeskStatus -eq 'Running') { 'OK' } else { 'MUTED' })
                Write-PanelOutput ("TeamViewer: {0}" -f $rem.TeamViewer) $(if ($rem.TeamViewer -eq 'Running') { 'OK' } else { 'MUTED' })
                Write-PanelOutput ("RustDesk:   {0}" -f $rem.RustDesk) $(if ($rem.RustDesk -eq 'Running') { 'OK' } else { 'MUTED' })
                Write-PanelLog -Action "Diagnóstico de acesso remoto (RDP=$($rem.RdpEnabled), AnyDesk=$($rem.AnyDeskStatus))" -Status 'OK' -LogFile $LogFile
            }

            default {
                Write-PanelOutput "Ação desconhecida: $ActionId" 'ERRO'
                Write-PanelLog -Action "Ação desconhecida: $ActionId" -Status 'ERRO' -LogFile $LogFile
            }
        }
    } catch {
        $msg = $_.Exception.Message
        Write-PanelOutput "ERRO ao executar '$title': $msg" 'ERRO'
        Write-PanelLog -Action "Falha em $title ($ActionId): $msg" -Status 'ERRO' -LogFile $LogFile
    }
}
