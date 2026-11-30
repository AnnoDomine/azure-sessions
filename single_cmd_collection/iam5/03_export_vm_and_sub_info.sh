#!/usr/bin/env bash
# ==============================================================================
# 3. PRINCIPAL-ID, VM-IP UND SUBSCRIPTION-ID AUSLESEN
# ==============================================================================
# Liest die Entra-ID Object-/Principal-ID der System-Assigned Managed Identity
# der VM, die öffentliche IP-Adresse der VM sowie die aktuelle Subscription-ID
# aus und exportiert sie für nachfolgende RBAC- und SSH-Schritte.
#
# Hinweise zur Nutzung:
# - Mit `source 03_export_vm_and_sub_info.sh` ausführen, damit die exportierten
#   Variablen in der aktuellen Shell verfügbar bleiben.
#
# Parameter:
#   --query identity.principalId : Extrahiert die Object-ID der Managed Identity
#   -d / --show-details          : Erforderlich, um dynamische Daten wie publicIps abzufragen
#   --query publicIps            : Extrahiert die öffentliche IP-Adresse der VM
#   --query id                   : Extrahiert die aktuelle Azure Subscription-ID
#   -o tsv                       : Ausgabe als reiner Text ohne Anführungszeichen

export PRINCIPAL_ID=$(az vm show \
  --resource-group "$RG" \
  --name "$VM" \
  --query identity.principalId \
  --output tsv)

export VM_IP=$(az vm show \
  --show-details \
  --resource-group "$RG" \
  --name "$VM" \
  --query publicIps \
  --output tsv)

export SUB_ID=$(az account show \
  --query id \
  --output tsv)

echo "PRINCIPAL_ID = $PRINCIPAL_ID"
echo "VM_IP        = $VM_IP"
echo "SUB_ID       = $SUB_ID"
