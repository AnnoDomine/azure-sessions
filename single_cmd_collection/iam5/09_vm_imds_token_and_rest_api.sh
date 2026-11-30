#!/usr/bin/env bash
# ==============================================================================
# 9. IMDS OAUTH2-TOKEN ABRUFEN & DIREKTER BLOB-STORAGE-REST-CALL (AUF DER VM)
# ==============================================================================
# Demonstriert die Funktionsweise von Managed Identities "under the hood" ohne
# Azure CLI: Direktes Abrufen eines OAuth2-Access-Tokens über den nicht-routbaren
# Azure Instance Metadata Service (IMDS, 169.254.169.254) und anschließender
# direkter Aufruf der Azure Blob Storage REST API mit Bearer-Token.
#
# Hinweise zur Ausführung:
# - Direkt auf der VM ausführen (IMDS ist nur lokal innerhalb der Azure VM erreichbar).
# - Die Variable `$STORAGE` muss in der VM-Shell gesetzt sein.
#
# Parameter:
#   -H "Metadata:true"                      : Pflicht-Header für Azure IMDS (SSRF-Schutz)
#   api-version=2018-02-01                  : IMDS Identity Endpoint API-Version
#   resource=https://storage.azure.com/     : Ziel-Audience (Resource URI) für das OAuth2-Token
#   -H "Authorization: Bearer $TOKEN"       : Übergabe des kurzlebigen JWT-Access-Tokens
#   -H "x-ms-version: 2021-04-10"           : Erforderlicher Azure Storage REST-API-Versionsheader
#   restype=container&comp=list             : Listet alle Blobs im Container als XML auf

# 1) Vollständige IMDS-Token-Antwort (inkl. expires_on, resource, access_token) formatiert anzeigen
curl -s -H "Metadata:true" \
  "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://storage.azure.com/" \
  | python3 -m json.tool

# 2) Nur das access_token extrahieren und in der Variable $TOKEN speichern
TOKEN=$(curl -s -H "Metadata:true" \
  "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://storage.azure.com/" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])")

# 3) Direkter REST-API-Aufruf gegen den Blob-Container mit Bearer-Token
curl -H "Authorization: Bearer $TOKEN" \
  -H "x-ms-version: 2021-04-10" \
  "https://$STORAGE.blob.core.windows.net/testfiles?restype=container&comp=list"
