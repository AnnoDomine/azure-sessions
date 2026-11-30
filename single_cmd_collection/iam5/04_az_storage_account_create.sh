#!/usr/bin/env bash
# ==============================================================================
# 4. STORAGE ACCOUNT ERSTELLEN
# ==============================================================================
# Erstellt einen Azure Storage Account für die Demonstration von schlüssellosem
# Datenebenen-Zugriff (Data Plane) via Entra ID RBAC und Managed Identity.
#
# Parameter:
#   -n / --name $STORAGE      : Global eindeutiger Name des Storage Accounts (stmidemo$RANDOM)
#   -g / --resource-group $RG : Ziel-Resource-Group (rg-mi-demo)
#   -l / --location $LOC      : Azure-Region (westeurope)
#   --sku Standard_LRS        : Locally Redundant Storage (Standard-Tier)

az storage account create \
  --name "$STORAGE" \
  --resource-group "$RG" \
  --location "$LOC" \
  --sku Standard_LRS
