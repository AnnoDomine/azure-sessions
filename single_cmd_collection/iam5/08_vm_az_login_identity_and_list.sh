#!/usr/bin/env bash
# ==============================================================================
# 8. MANAGED-IDENTITY-LOGIN & BLOB-ZUGRIFFSTEST (AUF DER VM)
# ==============================================================================
# Authentifiziert die Azure CLI innerhalb der VM schlüssellos über die
# System-Assigned Managed Identity und versucht anschließend, den Inhalt des
# Containers "testfiles" per Entra-ID-Auth aufzulisten.
#
# Erwartetes Verhalten:
# - VOR Schritt 10 (ohne RBAC-Rolle): `az login --identity` gelingt (AuthN),
#   aber `az storage blob list` schlägt fehl (AuthorizationPermissionMismatch / AuthZ).
# - NACH Schritt 10 (mit Rolle 'Storage Blob Data Reader'): `demo-file.txt`
#   wird erfolgreich tabellarisch angezeigt.
# - NACH Schritt 11 (Rollenentzug): Zugriff wird nach kurzer Propagation wieder verweigert.
#
# Parameter:
#   --identity                : Authentifiziert sich über den lokalen Azure IMDS-Endpunkt
#   --allow-no-subscriptions  : Erlaubt den Login auch ohne Subscription-RBAC-Rechte
#   --account-name $STORAGE   : Name des Storage Accounts (auf der VM setzen!)
#   --container-name testfiles: Name des Ziel-Containers
#   --auth-mode login         : Nutzt das Entra-ID-Token der Managed Identity
#   --output table            : Übersichtliche tabellarische Ausgabe

az login \
  --identity \
  --allow-no-subscriptions

az storage blob list \
  --account-name "$STORAGE" \
  --container-name testfiles \
  --auth-mode login \
  --output table
