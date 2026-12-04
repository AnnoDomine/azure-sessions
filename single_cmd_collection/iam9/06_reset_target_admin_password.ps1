# ==============================================================================
# 6. PASSWORT-RESET DES ZIEL-ADMINS & AUSGABE DER ZUGANGSDATEN
# ==============================================================================
# Sucht im Kontext des privilegierten Service Principals den EntraGoat-Stage-1-
# Admin-Account (`EntraGoat-admin-s1*`), generiert ein neues zeitstempelbasiertes
# Passwort und setzt das Passwort per `Update-MgUser` zurück, ohne beim nächsten
# Login eine Passwortänderung zu erzwingen.
#
# Parameter:
#   -Filter "startswith(userPrincipalName, '$TARGET_ADMIN_PREFIX')"
#       : Findet den Ziel-Admin-Account anhand des UPN-Präfixes
#   ForceChangePasswordNextSignIn = $false
#       : Ermöglicht die direkte Anmeldung ohne Passwortwechsel-Dialog
#   Update-MgUser -UserId $targetAdmin.Id -PasswordProfile $passwordProfile
#       : Führt den Passwort-Reset auf dem Zielkonto aus

$targetAdmin = Get-MgUser -Filter "startswith(userPrincipalName, '$TARGET_ADMIN_PREFIX')"

$newAdminPassword = "EntraGoat-$(Get-Date -Format 'yyyyMMdd-HHmmss')!"
$passwordProfile = @{
    Password                      = $newAdminPassword
    ForceChangePasswordNextSignIn = $false
}

Update-MgUser -UserId $targetAdmin.Id -PasswordProfile $passwordProfile

# Zugangsdaten (UPN / User-Objekt und neues Passwort) ausgeben
Write-Output $targetAdmin
Write-Output $newAdminPassword
