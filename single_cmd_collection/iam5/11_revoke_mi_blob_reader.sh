#!/usr/bin/env bash
# ==============================================================================
# 11. RBAC-ROLLE DER MANAGED IDENTITY WIEDER ENTZIEHEN (REVOCATION)
# ==============================================================================
# Entfernt die zuvor vergebene Rolle "Storage Blob Data Reader" wieder von der
# System-Assigned Managed Identity der VM. Nach kurzer RBAC-Propagation schlagen
# erneute Zugriffe von der VM aus wieder fehl – ohne dass Schlüssel rotiert
# werden müssen.
#
# Parameter:
#   --assignee-object-id $PRINCIPAL_ID : Entra-ID Principal-ID der VM Managed Identity
#   --role "Storage Blob Data Reader"  : Zu entfernende Built-in Rolle
#   --scope                            : Ressourcen-ID des Ziel-Storage-Accounts

az role assignment delete \
  --assignee-object-id "$PRINCIPAL_ID" \
  --role "Storage Blob Data Reader" \
  --scope "/subscriptions/$SUB_ID/resourceGroups/$RG/providers/Microsoft.Storage/storageAccounts/$STORAGE"
