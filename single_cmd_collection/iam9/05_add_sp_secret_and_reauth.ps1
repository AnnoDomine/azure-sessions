# ==============================================================================
# 5. CLIENT SECRET HINZUFÜGEN & ALS SERVICE PRINCIPAL ANMELDEN
# ==============================================================================
# Nutzt die Owner-Rechte auf dem Service Principal (`$SP`), um ein neues Client
# Secret (`pwn-secret`, 1 Jahr gültig) zu generieren, trennt die ursprüngliche
# Low-Privilege-Benutzersession und authentifiziert sich anschließend über den
# OAuth2 Client Credentials Flow direkt als der privilegierte Service Principal.
#
# Parameter & Schritte:
#   Add-MgServicePrincipalPassword : Fügt dem Service Principal ein neues
#                                    Password Credential hinzu; `SecretText` ist
#                                    nur einmalig in der Antwort sichtbar
#   Disconnect-MgGraph             : Beendet die bisherige Delegated-Session
#   ConvertTo-SecureString         : Wandelt das Klartext-Secret in einen
#                                    SecureString für PSCredential um
#   PSCredential($SP.AppId, ...)   : Kombiniert Application (Client) ID & Secret
#   Connect-MgGraph                : Meldet sich App-Only als Service Principal
#                                    gegen `$tenantId` an
#   Get-MgContext                  : Verifiziert den neuen AuthType (`AppOnly`)
#                                    und die aktive ClientId

$passwordCredential = @{
    DisplayName = $SECRET_DISPLAY_NAME
    EndDateTime = (Get-Date).AddYears(1)
}

$newSecret = Add-MgServicePrincipalPassword `
    -ServicePrincipalId $SP.Id `
    -PasswordCredential $passwordCredential

$clientSecret = $newSecret.SecretText

Disconnect-MgGraph

$secureSecret = ConvertTo-SecureString -String $clientSecret -AsPlainText -Force
$credential   = New-Object System.Management.Automation.PSCredential($SP.AppId, $secureSecret)

Connect-MgGraph -TenantId $tenantId -ClientSecretCredential $credential
Get-MgContext
