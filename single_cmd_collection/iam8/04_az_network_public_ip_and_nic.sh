#!/usr/bin/env bash
# ==============================================================================
# 4. PUBLIC IP & NIC ERSTELLEN
# ==============================================================================
# Erstellt eine statische Standard-IPv4-Adresse (pip-dc1) sowie die
# Netzwerkkarte (nic-dc1) mit Verknüpfung zu VNet, Subnetz, NSG und Public IP.

az network public-ip create \
  --resource-group "$RG" \
  --location "$REGION" \
  --name "$PIP" \
  --sku Standard \
  --allocation-method Static \
  --version IPv4 \
  --output table

az network nic create \
  --resource-group "$RG" \
  --location "$REGION" \
  --name "$NIC" \
  --vnet-name "$VNET" \
  --subnet "$SUBNET" \
  --network-security-group "$NSG" \
  --public-ip-address "$PIP" \
  --output table
