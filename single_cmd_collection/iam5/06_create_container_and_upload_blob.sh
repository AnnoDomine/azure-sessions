#!/usr/bin/env bash
# ==============================================================================
# 6. BLOB-CONTAINER ERSTELLEN & TESTDATEI HOCHLADEN (--auth-mode login)
# ==============================================================================
# Erstellt den Container "testfiles" im Storage Account, legt eine lokale
# Testdatei (demo-file.txt) an und lädt diese schlüssellos über die eigene
# Entra-ID-Identität (--auth-mode login) hoch.
#
# Parameter:
#   --account-name $STORAGE   : Name des Ziel-Storage-Accounts
#   --name / --container-name : Name des Blob-Containers (testfiles)
#   --file demo-file.txt      : Pfad zur lokalen Quelldatei
#   --auth-mode login         : Erzwingt Entra-ID-RBAC-Auth statt Storage Account Key

az storage container create \
  --account-name "$STORAGE" \
  --name testfiles \
  --auth-mode login

echo "hello from the managed identity demo" > demo-file.txt

az storage blob upload \
  --account-name "$STORAGE" \
  --container-name testfiles \
  --name demo-file.txt \
  --file demo-file.txt \
  --auth-mode login
