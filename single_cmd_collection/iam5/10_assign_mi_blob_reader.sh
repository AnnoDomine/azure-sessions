#!/usr/bin/env bash
# ==============================================================================
# 10. MANAGED IDENTITY DIE ROLLE 'STORAGE BLOB DATA READER' ZUWEISEN
# ==============================================================================
# Vergibt auf dem lokalen Admin-Rechner die minimal erforderliche Leserolle
# ("Storage Blob Data Reader" – Principle of Least Privilege) an die
# System-Assigned Managed Identity der VM, beschränkt auf den einzelnen
# Storage Account.
#
# Parameter:
#   --assignee-object-id $PRINCIPAL_ID       : Entra-ID Principal-ID der VM Managed Identity
#   --assignee-principal-type ServicePrincipal: Kennzeichnet die Non-Human Identity (Service Principal)
#   --role "Storage Blob Data Reader"        : Reiner Lesezugriff auf Blob-Daten (kein Schreiben/Löschen)
#   --scope                                  : Exakte Ressourcen-ID des Ziel-Storage-Accounts

az role assignment create \
  --assignee-object-id "$PRINCIPAL_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Reader" \
  --scope "/subscriptions/$SUB_ID/resourceGroups/$RG/providers/Microsoft.Storage/storageAccounts/$STORAGE"
