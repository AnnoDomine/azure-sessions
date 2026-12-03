#!/usr/bin/env bash
# ==============================================================================
# 1. AZURE LOGIN, SUBSCRIPTION & RESOURCE GROUP
# ==============================================================================
# Prüft, ob eine aktive Azure-CLI-Sitzung vorliegt (sonst Device-Code-Login),
# setzt optional die Subscription und übernimmt eine vorhandene Resource Group
# (inkl. deren Region) oder erstellt sie neu.

if ! az account show --output none 2>/dev/null; then
  az login --use-device-code
fi

if [[ -n "$SUBSCRIPTION" ]]; then
  az account set --subscription "$SUBSCRIPTION"
fi

if az group show --name "$RG" --output none 2>/dev/null; then
  REGION="$(az group show --name "$RG" --query location --output tsv)"
else
  az group create \
    --name "$RG" \
    --location "$REGION" \
    --output table
fi
