#!/usr/bin/env bash
# ==============================================================================
# 1. RESOURCE GROUP ERSTELLEN
# ==============================================================================
# Erstellt die dedizierte Azure Resource Group für die Managed-Identity-Demo.
# Parameter:
#   -n / --name     $RG  : Name der Resource Group (rg-mi-demo)
#   -l / --location $LOC : Azure-Region (westeurope)

az group create \
  --name "$RG" \
  --location "$LOC"
