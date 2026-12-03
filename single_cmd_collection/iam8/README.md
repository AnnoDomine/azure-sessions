# IAM 8: Hybrid Identity (Entra Identity Bridge & Domain Controller DC1)

> [!NOTE]
> Basis script von Stan

Themenschwerpunkte dieser Session sind der Aufbau einer **Hybrid-Identity-Umgebung** mit einer **Windows Server 2022 Datacenter (Gen2) VM (`DC1`)** als On-Premises-Active-Directory-Domain-Controller (`corp.contoso.com`) sowie die anschließende Anbindung an **Microsoft Entra ID** über **Microsoft Entra Connect**.

---

## Übersicht der Dateien

| Datei | Beschreibung |
| --- | --- |
| [`00_env_variables.sh`](./00_env_variables.sh) | Zentrale Basis-Umgebungsvariablen (`RG`, `REGION`, `VNET`, `SUBNET`, `NSG`, `PIP`, `NIC`, `VM`, `RDP_SOURCE_CIDR`) |
| [`01_az_login_and_rg.sh`](./01_az_login_and_rg.sh) | Prüft/startet den Azure-Login (`--use-device-code`), setzt optional die Subscription und legt die Resource Group `rg-entra-identity-bridge` an (oder übernimmt die Region einer bestehenden RG) |
| [`02_az_network_vnet_create.sh`](./02_az_network_vnet_create.sh) | Erstellt das VNet `vnet-entra-identity-bridge` (`10.0.0.0/16`) inkl. Subnetz `snet-dc1` (`10.0.0.0/24`) |
| [`03_az_network_nsg_and_rdp_rule.sh`](./03_az_network_nsg_and_rdp_rule.sh) | Erstellt die NSG `nsg-dc1` und beschränkt eingehendes RDP (TCP `3389`) auf die eigene öffentliche `/32`-IP |
| [`04_az_network_public_ip_and_nic.sh`](./04_az_network_public_ip_and_nic.sh) | Erstellt die statische Standard-Public-IP `pip-dc1` und die Netzwerkkarte `nic-dc1` |
| [`05_az_vm_create_dc1.sh`](./05_az_vm_create_dc1.sh) | Fragt das Admin-Passwort verdeckt ab und erstellt die Windows-Server-2022-VM `DC1` (`Standard_D2s_v6`, `StandardSSD_LRS`) |
| [`06_az_vm_open_port_and_show_ip.sh`](./06_az_vm_open_port_and_show_ip.sh) | Öffnet Port `3389` via `az vm open-port` und gibt die öffentliche IPv4-Adresse der VM aus |
| [`07_dc_ad_ds_setup.ps1`](./07_dc_ad_ds_setup.ps1) | *(Auf DC1 / PowerShell)* AD-DS-Promotion (`corp.contoso.com`), `dsa.msc`-Aufruf und Vorbereitung für Microsoft Entra Connect |

---

## Architektur & Ablauf

```mermaid
flowchart LR
    Admin["Admin-Workstation<br/>($RDP_SOURCE_CIDR)"] -->|"RDP (TCP 3389)<br/>nur eigene /32-IP"| NSG["NSG (nsg-dc1)<br/>Allow-RDP-From-My-IP"]
    NSG --> PIP["Public IP (pip-dc1)<br/>Standard / Static"]
    PIP --> NIC["NIC (nic-dc1)<br/>snet-dc1 (10.0.0.0/24)"]
    NIC --> DC1["Windows Server 2022 VM<br/>(DC1 / corp.contoso.com)"]
    DC1 -->|"Entra Connect Sync"| ENTRA["Microsoft Entra ID<br/>(entra.microsoft.com)"]
```

### 1. Netzwerk- und RDP-Absicherung
- **Restriktive NSG-Regel**: Über `curl -fsS https://api.ipify.org` wird automatisch die aktuelle öffentliche IPv4-Adresse ermittelt und als `/32`-CIDR (`$RDP_SOURCE_CIDR`) in der NSG-Regel `Allow-RDP-From-My-IP` hinterlegt.
- **Dediziertes Subnetz & statische IP**: `DC1` erhält eine statische Standard-IPv4-Adresse (`pip-dc1`), damit RDP-Verbindungen und DNS/AD-Konfigurationen stabil bleiben.

### 2. Bereinigung nach Abschluss des Labs
Wenn die Resource Group nicht mehr benötigt wird, können alle erstellten Ressourcen vollständig gelöscht werden:

```bash
az group delete --name "$RG" --yes --no-wait
```

---

## Post-Deployment auf dem Domain Controller (`DC1`)

Die vollständigen PowerShell-Befehle für `DC1` liegen gesammelt in [`07_dc_ad_ds_setup.ps1`](./07_dc_ad_ds_setup.ps1). Nach der Verbindung per RDP auf die ausgegebene `$PUBLIC_IP` (Benutzer `$ADMIN_USER`) erfolgen die Schritte direkt auf `DC1`:

1. **Active Directory Domain Services (AD DS) promoten (PowerShell)**:

   ```powershell
   Install-ADDSForest `
     -DomainName "corp.contoso.com" `
     -DomainNetbiosName "CORP" `
     -InstallDNS `
     -Force
   ```

2. **Neustart & Anmeldung**:
   - Server neu starten (`Restart`) und anschließend mit `demouser` anmelden.

3. **Organizational Units (OUs) & Benutzer anlegen**:
   - Active Directory Users and Computers über `dsa.msc` öffnen und die OUs `Local_Only` sowie `Sync_Users` (mit den Demo-Benutzern `alice.johnson`, `bob.smith`, `carol.danvers`) erstellen:

   ![Anzulegende Demo-Benutzer für corp.contoso.com](./images/3038dce7-e95f-49e1-a6e7-a1fec45fc20d.jpg)

   ![OU-Struktur unter corp.contoso.com mit Local_Only und Sync_Users](./images/3f52401f-fc62-4a88-b193-eddacef20c83.jpg)

4. **Microsoft Entra Connect vorbereiten & Portal öffnen (PowerShell)**:

   ```powershell
   New-Item -ItemType Directory -Path C:\Temp -Force
   Start-Process "https://entra.microsoft.com"
   ```
