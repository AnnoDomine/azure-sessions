# IAM 5: Non-Human Identities (Managed Identities, IMDS & Storage RBAC)

Themenschwerpunkte dieser Session sind **Non-Human Identities (NHI)** in Azure am Beispiel von **System-Assigned Managed Identities**, die schlüssellose Authentifizierung auf der **Data Plane** von Azure Blob Storage (`--auth-mode login`), der direkte OAuth2-Token-Abruf über den **Azure Instance Metadata Service (IMDS, `169.254.169.254`)** sowie die granulare Vergabe und der Entzug von **Entra-ID-RBAC-Rollen** (`Storage Blob Data Contributor` / `Storage Blob Data Reader`).

---

## Übersicht der Dateien

| Datei | Beschreibung |
| --- | --- |
| [`00_env_variables.sh`](./00_env_variables.sh) | Zentrale Basis-Umgebungsvariablen (`RG`, `LOC`, `VM`, `STORAGE`) |
| [`01_az_group_create.sh`](./01_az_group_create.sh) | Erstellt die Resource Group `rg-mi-demo` in `westeurope` |
| [`02_az_vm_create_mi.sh`](./02_az_vm_create_mi.sh) | Erstellt die Ubuntu-22.04-VM `vm-mi-demo` mit System-Assigned Managed Identity (`--assign-identity`) und öffnet Port `22` |
| [`03_export_vm_and_sub_info.sh`](./03_export_vm_and_sub_info.sh) | Liest `PRINCIPAL_ID` (Managed Identity), `VM_IP` und `SUB_ID` aus und exportiert sie |
| [`04_az_storage_account_create.sh`](./04_az_storage_account_create.sh) | Erstellt den Storage Account `stmidemo$RANDOM` (`Standard_LRS`) |
| [`05_assign_user_blob_contributor.sh`](./05_assign_user_blob_contributor.sh) | Weist dem eigenen Entra-ID-Benutzer `Storage Blob Data Contributor` auf dem Storage Account zu (`sleep 30` für Propagation) |
| [`06_create_container_and_upload_blob.sh`](./06_create_container_and_upload_blob.sh) | Erstellt den Container `testfiles` und lädt `demo-file.txt` per `--auth-mode login` hoch |
| [`07_ssh_and_install_cli_on_vm.sh`](./07_ssh_and_install_cli_on_vm.sh) | SSH-Verbindung zur VM (`azureuser@$VM_IP`) und Installation der Azure CLI direkt auf der VM |
| [`08_vm_az_login_identity_and_list.sh`](./08_vm_az_login_identity_and_list.sh) | *(Auf der VM)* Anmeldung via `az login --identity --allow-no-subscriptions` und Blob-Auflistung via `--auth-mode login` |
| [`09_vm_imds_token_and_rest_api.sh`](./09_vm_imds_token_and_rest_api.sh) | *(Auf der VM)* Direkter OAuth2-Token-Abruf via IMDS (`169.254.169.254`) und REST-API-Call gegen Azure Blob Storage mit Bearer-Token |
| [`10_assign_mi_blob_reader.sh`](./10_assign_mi_blob_reader.sh) | *(Lokal)* Vergibt `Storage Blob Data Reader` (Least Privilege) an die VM Managed Identity (`ServicePrincipal`) |
| [`11_revoke_mi_blob_reader.sh`](./11_revoke_mi_blob_reader.sh) | *(Lokal)* Entzieht der VM Managed Identity die Rolle `Storage Blob Data Reader` wieder (Revocation) |
| [`12_az_group_delete.sh`](./12_az_group_delete.sh) | Löscht die gesamte Resource Group asynchron (`--yes --no-wait`) zur Bereinigung |

---

## Architektur & Sicherheitskonzepte

### 1. Non-Human Identities (NHI) & System-Assigned Managed Identity
- **Zero-Secret-Ansatz**: Anstelle statischer Storage Account Keys, SAS-Tokens oder Service-Principal-Passwörter in Konfigurationsdateien erhält die VM über `--assign-identity` eine **System-Assigned Managed Identity** (einen von Azure verwalteten `ServicePrincipal` in Microsoft Entra ID).
- **Lebenszyklus-Kopplung**: Die Identität und ihre kurzlebigen Credentials werden automatisch von Azure rotiert und beim Löschen der VM (`az group delete`) rückstandsfrei entfernt.

### 2. AuthN vs. AuthZ & Control Plane vs. Data Plane
- **Control Plane vs. Data Plane**: Selbst als Subscription-`Owner` oder `Contributor` darf man Daten in einem Storage Account nicht automatisch per `--auth-mode login` lesen/schreiben – dafür sind dedizierte Data-Plane-Rollen wie `Storage Blob Data Contributor` (für den Upload durch den Benutzer) bzw. `Storage Blob Data Reader` (Least Privilege für die VM) nötig.
- **AuthN gelingt, AuthZ entscheidet**:
  1. **Vor Schritt 10** (ohne RBAC-Rolle): `az login --identity --allow-no-subscriptions` und der IMDS-Token-Abruf gelingen (die VM kann sich authentifizieren), aber der Storage-Zugriff wird mit `AuthorizationPermissionMismatch` abgelehnt.
  2. **Nach Schritt 10** (mit `Storage Blob Data Reader`): Sowohl `az storage blob list --auth-mode login` als auch der direkte REST-API-Aufruf mit `Authorization: Bearer $TOKEN` liefern `demo-file.txt` zurück.
  3. **Nach Schritt 11** (`az role assignment delete`): Der Zugriff wird nach kurzer RBAC-Propagation sofort wieder unterbunden – ganz ohne Schlüsselrotation.

### 3. Funktionsweise unter der Haube: Azure IMDS (`169.254.169.254`)

```mermaid
flowchart LR
    VM["Ubuntu VM<br/>(vm-mi-demo)"] -->|"1. GET /metadata/identity/oauth2/token<br/>Header: Metadata:true<br/>resource=https://storage.azure.com/"| IMDS["Azure IMDS<br/>(169.254.169.254)"]
    IMDS -->|"2. Kurzlebiges JWT<br/>(access_token)"| VM
    VM -->|"3. GET /testfiles?restype=container&comp=list<br/>Header: Authorization: Bearer TOKEN"| BLOB["Azure Blob Storage<br/>($STORAGE.blob.core.windows.net)"]
    BLOB -->|"4. Prüft Entra ID RBAC<br/>(Storage Blob Data Reader)"| RBAC["Microsoft Entra ID<br/>& Azure RBAC"]
```

- **Link-Local-Endpunkt**: `169.254.169.254` ist ausschließlich lokal aus der Azure-VM heraus erreichbar (nicht über das Internet routbar).
- **`Metadata:true`-Header**: Zwingend erforderlich als Schutz gegen einfache SSRF-Angriffe und offene Proxys, die keine benutzerdefinierten HTTP-Header setzen können.
- **Scoped Token (`resource=https://storage.azure.com/`)**: Das ausgestellte OAuth2-JWT ist streng an die Ziel-Audience (Azure Storage) gebunden und besitzt eine begrenzte Lebensdauer.
