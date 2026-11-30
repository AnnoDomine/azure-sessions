#!/usr/bin/env bash
# ==============================================================================
# 7. SSH-VERBINDUNG ZUR VM & INSTALLATION DER AZURE CLI AUF DER VM
# ==============================================================================
# Stellt eine interaktive SSH-Verbindung zur Demo-VM her. Anschließend wird
# direkt auf der VM die Azure CLI über das offizielle Microsoft-Installationsskript
# eingerichtet.
#
# Hinweise zur Ausführung:
# - Der SSH-Befehl wird auf dem lokalen Arbeitsrechner ausgeführt.
# - Der curl-Befehl sowie die Schritte 08 und 09 werden direkt IN der SSH-Session
#   auf der VM ausgeführt!
# - Merke dir vor dem SSH-Login den Wert von `$STORAGE` (z. B. `echo "$STORAGE"`)
#   und exportiere ihn auf der VM erneut: `export STORAGE="<storage-account-name>"`.

# 1) Auf dem lokalen Rechner: SSH-Verbindung zur VM öffnen
ssh azureuser@"$VM_IP"

# 2) Auf der VM ausführen: Azure CLI für Debian/Ubuntu installieren
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
