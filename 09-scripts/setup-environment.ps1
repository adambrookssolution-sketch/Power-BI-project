# =====================================================================
# Developer Environment Setup — Leandro Dias Project
# Run once after receiving client tenant access
# =====================================================================

# --- 1. Install required modules (run as admin if first time) ---
if (-not (Get-Module -ListAvailable PnP.PowerShell)) {
    Install-Module PnP.PowerShell -Scope CurrentUser -Force
}

# --- 2. Install Power Platform CLI via winget ---
# winget install Microsoft.PowerPlatformCLI

# --- 3. Variables — ADJUST AFTER CLIENT PROVIDES TENANT INFO ---
$tenantUrl    = "https://<tenant>.sharepoint.com"
$siteUrl      = "$tenantUrl/sites/Producao-Sistema"
$envUrl       = "https://<org>.crm2.dynamics.com"   # from Power Platform Admin Center
$authProfile  = "LeandroDev"

# --- 4. Authenticate pac CLI ---
pac auth create --name $authProfile --url $envUrl
pac auth select --name $authProfile
pac org who

# --- 5. Connect to SharePoint ---
Connect-PnPOnline -Url $siteUrl -Interactive
Get-PnPWeb | Select Title, Url

# --- 6. Initialize Power Platform solution ---
cd "e:\Power BI\LeandroDias\04-solutions\dev"
pac solution init --publisher-name GabrielDev --publisher-prefix gdev

Write-Host "`nEnvironment ready. Next steps:" -ForegroundColor Green
Write-Host "  1. cd 03-sharepoint-schema && .\create-lists.ps1"
Write-Host "  2. .\seed-etapas.ps1"
Write-Host "  3. Open make.powerapps.com and create Canvas App"
