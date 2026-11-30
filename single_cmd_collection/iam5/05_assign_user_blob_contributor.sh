#!/usr/bin/env bash
# ==============================================================================
# 5. EIGENEM BENUTZER 'STORAGE BLOB DATA CONTRIBUTOR' ZUWEISEN
# ==============================================================================
# Weist dem aktuell angemeldeten Entra-ID-Benutzer die Data-Plane-Rolle
# "Storage Blob Data Contributor" auf dem Storage Account zu, damit Container
# erstellt und Testdateien per Entra-ID-Authentifizierung (--auth-mode login)
# statt mit Account-Keys hochgeladen werden können.
#
# Hinweise zur Nutzung:
# - Mit `source 05_assign_user_blob_contributor.sh` ausführen, falls $MY_OID in
#   der aktuellen Shell weiterverwendet werden soll.
#
# Parameter:
#   --assignee-object-id $MY_OID : Entra-ID Object-ID des angemeldeten Benutzers
#   --assignee-principal-type    : Typ des Principals (User)
#   --role                       : Built-in Data-Plane-Rolle (Storage Blob Data Contributor)
#   --scope                      : Ressourcen-ID des Ziel-Storage-Accounts
#   sleep 30                     : Wartezeit für die Azure-RBAC-Replikation (Propagation)

export MY_OID=$(az ad signed-in-user show \
  --query id \
  --output tsv)

az role assignment create \
  --assignee-object-id "$MY_OID" \
  --assignee-principal-type User \
  --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/$SUB_ID/resourceGroups/$RG/providers/Microsoft.Storage/storageAccounts/$STORAGE"

# RBAC-Propagation abwarten, bevor Data-Plane-Operationen ausgeführt werden
sleep 30
