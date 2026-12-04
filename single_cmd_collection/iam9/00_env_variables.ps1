# ==============================================================================
# 0. UMGEBUNGSVARIABLEN (POWERSHELL >= 5.1)
# ==============================================================================
# Zentrale Basisvariablen für IAM 9 (EntraGoat Stage 1 Walkthrough).
#
# Hinweise zur Nutzung:
# - Alle Befehle dieser Session sind für Windows PowerShell 5.1+ bzw. PowerShell
#   ausgelegt (nicht für Unix Bash).
# - Mit Dot-Sourcing (`. .\00_env_variables.ps1`) in die aktuelle PowerShell-
#   Session laden, damit alle Variablen für die nachfolgenden Schritte erhalten
#   bleiben.
# - Falls vorab bereits `Connect-MgGraph` ausgeführt wurde, wird `$UPN`
#   automatisch aus dem aktiven Graph-Kontext (`(Get-MgContext).Account`)
#   übernommen; andernfalls den UPN des Stage-1-Startbenutzers manuell eintragen.

$UPN = if ((Get-Command Get-MgContext -ErrorAction SilentlyContinue) -and (Get-MgContext).Account) {
    (Get-MgContext).Account
} else {
    "<entragoat-stage1-user>@<tenant>.onmicrosoft.com"
}

$SP_DISPLAY_NAME     = "Finance Analytics Dashboard"
$SECRET_DISPLAY_NAME = "pwn-secret"
$TARGET_ADMIN_PREFIX = "EntraGoat-admin-s1"
