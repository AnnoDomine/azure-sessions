# IAM 9: EntraGoat Stage 1 Walkthrough (PowerShell & Microsoft Graph)

> [!NOTE]
> **PowerShell statt Unix Bash**: Alle Befehle dieser Session sind für **Windows PowerShell `>= 5.1`** (oder PowerShell 7+) in Verbindung mit dem **Microsoft Graph PowerShell SDK (`Microsoft.Graph`)** und **Git** ausgelegt.

Themenschwerpunkte dieser Session sind **Entra ID Offensive Security & Privilege Escalation** am Beispiel von **Semperis EntraGoat (Stage 1)**: die Enumeration eigener Rollen sowie von **Group- und Service-Principal-Ownerships** über Microsoft Graph, die Injektion eines eigenen **Client Secrets (`Add-MgServicePrincipalPassword`)** in einen überprivilegierten Service Principal (`Finance Analytics Dashboard`), die anschließende **App-Only-Authentifizierung (`ClientSecretCredential`)**, der **Passwort-Reset** eines Ziel-Admin-Kontos (`EntraGoat-admin-s1*`) sowie das Auslesen der Stage-1-Flag über den **Microsoft Graph Explorer**.

---

## Übersicht der Dateien

| Datei | Beschreibung |
| --- | --- |
| [`00_env_variables.ps1`](./00_env_variables.ps1) | Zentrale Basisvariablen für PowerShell (`$UPN`, `$SP_DISPLAY_NAME`, `$SECRET_DISPLAY_NAME`, `$TARGET_ADMIN_PREFIX`) per Dot-Sourcing (`. .\00_env_variables.ps1`) |
| [`01_setup_entragoat_and_graph.ps1`](./01_setup_entragoat_and_graph.ps1) | Klont `Semperis/EntraGoat` (PowerShell-5.1-kompatibel ohne `&&`), wechselt ins Verzeichnis und installiert das Modul `Microsoft.Graph` im `CurrentUser`-Scope |
| [`02_enum_current_user_and_roles.ps1`](./02_enum_current_user_and_roles.ps1) | Liest das eigene Benutzerobjekt (`Get-MgUser`) aus und prüft direkt zugewiesene Entra-ID-Directory-Rollen (`Get-MgRoleManagementDirectoryRoleAssignment`) |
| [`03_enum_owned_groups_and_sps.ps1`](./03_enum_owned_groups_and_sps.ps1) | Enumeriert alle Gruppen (`Get-MgGroupOwner`) und Service Principals (`Get-MgServicePrincipalOwner`), bei denen der aktuelle Benutzer als **Owner** eingetragen ist |
| [`04_inspect_target_sp_roles.ps1`](./04_inspect_target_sp_roles.ps1) | Lädt den Service Principal `Finance Analytics Dashboard`, löst dessen Entra-ID-Directory-Rollen (`Get-MgRoleManagementDirectoryRoleDefinition`) auf und speichert `$tenantId` |
| [`05_add_sp_secret_and_reauth.ps1`](./05_add_sp_secret_and_reauth.ps1) | Erstellt ein neues Client Secret (`pwn-secret`, 1 Jahr gültig) über `Add-MgServicePrincipalPassword`, trennt die User-Session (`Disconnect-MgGraph`) und meldet sich als Service Principal an (`Connect-MgGraph -ClientSecretCredential`) |
| [`06_reset_target_admin_password.ps1`](./06_reset_target_admin_password.ps1) | Sucht den Ziel-Admin (`EntraGoat-admin-s1*`), führt einen Passwort-Reset via `Update-MgUser` (`ForceChangePasswordNextSignIn = $false`) durch und gibt `$targetAdmin` sowie `$newAdminPassword` aus |
| [`07_graph_explorer_flag_retrieval.ps1`](./07_graph_explorer_flag_retrieval.ps1) | Öffnet den Microsoft Graph Explorer im Browser und dokumentiert den Ziel-Endpoint zum Auslesen der Flag in `extensionAttribute1` |

---

## Attack Chain & Sicherheitskonzepte

```mermaid
flowchart LR
    U["Low-Priv User<br/>($UPN)"] -->|"1. Enum Ownership<br/>(Get-MgServicePrincipalOwner)"| SP["Service Principal<br/>(Finance Analytics Dashboard)"]
    SP -->|"2. Add Secret<br/>(Add-MgServicePrincipalPassword)"| SEC["Neues Client Secret<br/>(pwn-secret)"]
    SEC -->|"3. Re-Auth AppOnly<br/>(Connect-MgGraph -ClientSecretCredential)"| AUTH["Privilegierte SP-Session<br/>(Directory Role)"]
    AUTH -->|"4. Password Reset<br/>(Update-MgUser)"| ADM["Ziel-Admin<br/>(EntraGoat-admin-s1*)"]
    ADM -->|"5. Browser Login & GET /v1.0/me<br/>(Microsoft Graph Explorer)"| FLAG["Stage-1 Flag<br/>(onPremisesExtensionAttributes.extensionAttribute1)"]
```

### 1. PowerShell-5.1-Hinweise & Voraussetzungen
- **PowerShell-Version**: Die Befehle laufen ab **Windows PowerShell 5.1** (sowie PowerShell 7+). Da der Verkettungsoperator `&&` in Windows PowerShell 5.1 nicht existiert, werden `git clone` und `Set-Location` (`cd`) in [`01_setup_entragoat_and_graph.ps1`](./01_setup_entragoat_and_graph.ps1) als getrennte Anweisungen ausgeführt.
- **Dot-Sourcing**: Im Gegensatz zu `source` in Bash werden PowerShell-Skripte mit `. .\00_env_variables.ps1` (Punkt + Leerzeichen + Pfad) geladen, damit Variablen wie `$UPN`, `$SP` oder `$tenantId` über die einzelnen Schritte hinweg in der Session bestehen bleiben.
- **Initiale Anmeldung**: Vor Schritt 2 muss eine aktive Microsoft-Graph-Session mit dem Startbenutzer aus EntraGoat Stage 1 bestehen (`Connect-MgGraph`).

### 2. Warum Service-Principal-Ownership kritisch ist
- **Indirekte Privilegienerweiterung**: Ein Benutzer ohne eigene Entra-ID-Admin-Rollen kann dennoch faktisch Admin-Rechte besitzen, wenn er **Owner** einer App Registration oder eines **Service Principals** ist, dem eine privilegierte Directory Role (z. B. zur Passwortverwaltung) zugewiesen wurde.
- **Credential Injection**: Als Owner darf der Benutzer über `Add-MgServicePrincipalPassword` ein neues **Client Secret** (oder Zertifikat) hinzufügen. Nach `Disconnect-MgGraph` kann er sich im **Client Credentials Flow** (`PSCredential` aus `$SP.AppId` und `$secureSecret`) als dieser Service Principal anmelden und erbt sämtliche Berechtigungen der Enterprise Application (`AuthType: AppOnly`).
- **Defense & Hardening**:
  - **Least Privilege bei App-/SP-Ownership**: Keine regulären Benutzer als Owner auf privilegierten Service Principals eintragen.
  - **Trennung & Monitoring**: Audit-Logs auf `Add service principal credentials` / `Update application – Certificates and secrets management` überwachen und privilegierte Directory Roles möglichst durch **Conditional Access for Workload Identities** sowie **Privileged Identity Management (PIM)** absichern.

---

## Finaler Schritt: Flag-Abruf im Microsoft Graph Explorer

Nach Ausführung von [`06_reset_target_admin_password.ps1`](./06_reset_target_admin_password.ps1) liegen der UPN des Ziel-Admins (`$targetAdmin.UserPrincipalName`) und das neu gesetzte Passwort (`$newAdminPassword`) vor:

1. **Microsoft Graph Explorer öffnen** (oder [`07_graph_explorer_flag_retrieval.ps1`](./07_graph_explorer_flag_retrieval.ps1) ausführen):
   - URL: `https://developer.microsoft.com/en-us/graph/graph-explorer`
2. **Mit den neuen Admin-Zugangsdaten anmelden** (`EntraGoat-admin-s1...` + `$newAdminPassword`).
3. **`GET`-Abfrage auf folgenden Endpoint ausführen**:

   ```text
   https://graph.microsoft.com/v1.0/me?$select=id,userPrincipalName,onPremisesExtensionAttributes
   ```

4. **Flag aus der JSON-Antwort auslesen**:
   - In der Response unter `onPremisesExtensionAttributes` -> `extensionAttribute1` befindet sich die Stage-1-Flag.
