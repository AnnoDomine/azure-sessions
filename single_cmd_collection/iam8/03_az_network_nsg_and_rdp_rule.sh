#!/usr/bin/env bash
# ==============================================================================
# 3. NSG & RDP-REGEL ERSTELLEN
# ==============================================================================
# Erstellt die Network Security Group (nsg-dc1) und erlaubt eingehenden
# RDP-Verkehr (TCP 3389) ausschließlich von der eigenen öffentlichen /32-IP.
# Parameter:
#   --priority 100                      : Regelpriorität
#   --direction Inbound                 : Eingehender Traffic
#   --access Allow                      : Zugriff erlauben
#   --protocol Tcp                      : TCP-Protokoll
#   --source-address-prefixes           : Eigene öffentliche IP ($RDP_SOURCE_CIDR)
#   --destination-port-ranges 3389      : RDP-Zielport

az network nsg create \
  --resource-group "$RG" \
  --location "$REGION" \
  --name "$NSG" \
  --output table

az network nsg rule create \
  --resource-group "$RG" \
  --nsg-name "$NSG" \
  --name Allow-RDP-From-My-IP \
  --priority 100 \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "$RDP_SOURCE_CIDR" \
  --source-port-ranges '*' \
  --destination-address-prefixes '*' \
  --destination-port-ranges 3389 \
  --output table
