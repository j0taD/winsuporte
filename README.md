# WinSuporte — Kit Portátil de Suporte TI Windows

Toolkit portátil e generalista para suporte técnico em estações **Windows 10/11**, desenvolvido para rodar em **qualquer empresa ou cliente** (Active Directory, Microsoft Entra ID / Intune ou Workgroup) — direto de um pendrive, pasta local ou compartilhamento de rede, **sem dependências externas**.

---

## Modos de Uso

### 1. Modo Gráfico — Recomendado (`Iniciar.bat`)
1. Extraia ou copie a pasta `winsuporte` para seu pendrive de suporte ou pasta local.
2. Execute **`Iniciar.bat`** (aceite o aviso de Administrador/UAC).
3. Navegue pelas **8 categorias** na barra lateral ou use o campo **Buscar rotina** para filtrar instantaneamente.
4. Acompanhe a saída em tempo real no console embutido, com botões para **Cancelar**, **Copiar Saída** e **Limpar**.

### 2. Modo Terminal / CLI (`Iniciar_CLI.bat`)
- Menu numérico em PowerShell (`1` a `40`), compartilhando exatamente o mesmo catálogo e `config.json` da interface gráfica.
- Ideal para Modo de Segurança, acesso remoto ou operação rápida pelo teclado.

### 3. Modo Offline / WinRE (`WinRE\boot.bat`)
- Copie `WinRE\boot.bat` para a raiz do seu pendrive de boot/suporte.
- No Prompt de Recuperação do Windows (WinRE), acesse a letra do pendrive e rode `boot.bat` para `diskpart`, `bcdboot`, `bootrec`, `SFC`, `DISM` e `CHKDSK /f /r` offline.

### 4. Modo Visualização (sem Admin)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\WinSuporte.ps1 -Preview
```

---

## Catálogo de Rotinas (8 Categorias • 40 Ações)

| Categoria | Rotinas incluídas |
|---|---|
| **Sistema & Reparo** | Check-up Rápido do Windows (auto-detecta domínio, antivírus, firewall, disco, RAM, gateway e internet), Limpeza de Temporários (com MB liberados), Limpeza de Disco (`cleanmgr`), DISM + SFC, Reset Windows Update, `chkdsk C: /scan` |
| **Hardware & Discos** | Inventário Completo via CIM (Modelo, Serial/Service Tag, BIOS, CPU, GPU, RAM, Discos, Uptime), Saúde de HD/SSD/NVMe + SMART, Relatório de Bateria para Notebooks (`powercfg /batteryreport`), Dispositivos com Erro PnP, Monitor de Recursos |
| **Rede & Internet** | Teste de Conectividade Completo (Gateway + Domínio/Alvos Custom + Internet), `ipconfig /all` + Resumo, Limpar/Registrar DNS, Reset Completo de Rede (IP/Winsock/DNS), Diagnóstico Wi-Fi e Perfis Salvos (sem expor senhas), Conexões de Rede (`ncpa.cpl`) |
| **Domínio & Segurança** | Status do Domínio AD / Canal Seguro / `nltest` (auto-detectado), `gpupdate /force`, Auditoria de Antivírus/EDR (SecurityCenter2) + Firewall + BitLocker, Auditoria de Contas Locais e Administradores, Status Entra ID / Azure AD (`dsregcmd /status`) |
| **Office & E-mail** | Verificar Licença (`OSPP.VBS /dstatus`), Reparo Rápido Click-to-Run, Executar/Baixar Office Tool Plus, Portal Microsoft 365, Diagnóstico Outlook (PST/OST + testes de e-mail customizados), Abrir Outlook em Modo Seguro (`/safe`) |
| **Impressão** | Limpar Fila de Impressão Travada (`Spooler`), Listar Impressoras e Portas, Abrir Dispositivos e Impressoras |
| **Drivers & Apps** | Gerenciador de Dispositivos (`devmgmt.msc`), Windows Update e Drivers Opcionais, Listar Atualizações (`winget upgrade`), Listar Programas Instalados (64/32 bits), Programas na Inicialização do Windows |
| **Logs & Relatórios** | Exportar Relatório Técnico `.txt` completo para chamado, Ver Log de Ações deste PC, Últimos 15 Erros Críticos do Event Viewer, Diagnóstico de Acesso Remoto (RDP, AnyDesk + ID, TeamViewer e RustDesk) |

---

## Personalização Opcional por Empresa (`config.json`)

O **WinSuporte** funciona 100% pronto sem precisar configurar nada. Se você quiser adaptar rapidamente para uma empresa específica, basta editar a seção `CustomEnvironment` (e opcionalmente `Theme` ou colocar `assets\logo.png`) em `config.json`:

```json
"CustomEnvironment": {
    "CompanyName": "Minha Empresa",
    "ExpectedDomain": "empresa.local",
    "CustomShares": ["\\\\servidor\\Files"],
    "CustomHosts": ["servidor", "10.0.0.10"],
    "CustomMailServers": [
        { "Name": "IMAP", "Host": "mail.empresa.com.br", "Port": 993 },
        { "Name": "SMTP", "Host": "mail.empresa.com.br", "Port": 587 }
    ]
}
```

---

## Estrutura do Projeto

| Caminho | Função |
|---|---|
| `Iniciar.bat` | Atalho principal — abre o WinSuporte (GUI) como Administrador |
| `Iniciar_CLI.bat` | Atalho alternativo — abre o WinSuporte em Modo Terminal (CLI) |
| `WinSuporte.ps1` | Interface Gráfica Dark (WinForms + Worker assíncrono em Runspace) |
| `WinSuporteCLI.ps1` | Interface de Terminal compartilhando os mesmos módulos |
| `config.json` | Configurações globais, tema e customizações opcionais por cliente |
| `Modules/Core.ps1` | Funções base: config, logs com fallback, elevação, SecurityCenter2, streaming nativo |
| `Modules/Actions.ps1` | Catálogo e lógica das 40 rotinas universais |
| `WinRE/boot.bat` | Script de reparo offline para ambiente de recuperação (WinRE) |
| `Ferramentas/` | Pasta opcional para executáveis portáteis (ex.: `OfficeToolPlus\Office Tool Plus.exe`) |
| `Logs/` | Logs por máquina (`<HOSTNAME>.log`) com fallback automático para `C:\ProgramData\WinSuporte\Logs` |
