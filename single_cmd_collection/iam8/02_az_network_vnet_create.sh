#!/usr/bin/env bash
# ==============================================================================
# 2. VNET & SUBNET ERSTELLEN
# ==============================================================================
# Erstellt das Virtual Network (10.0.0.0/16) inklusive des Subnetzes snet-dc1
# (10.0.0.0/24) in einem Befehl.
# Parameter:
#   --resource-group   $RG     : Ziel-Resource-Group
#   --location         $REGION : Azure-Region
#   --name             $VNET   : Name des VNets
#   --address-prefixes         : Adressbereich des VNets (10.0.0.0/16)
#   --subnet-name      $SUBNET : Name des Subnetzes (snet-dc1)
#   --subnet-prefixes          : Adressbereich des Subnetzes (10.0.0.0/24)

az network vnet create \
  --resource-group "$RG" \
  --location "$REGION" \
  --name "$VNET" \
  --address-prefixes 10.0.0.0/16 \
  --subnet-name "$SUBNET" \
  --subnet-prefixes 10.0.0.0/24 \
  --output table
