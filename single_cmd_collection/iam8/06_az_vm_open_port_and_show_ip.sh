#!/usr/bin/env bash
# ==============================================================================
# 6. RDP-PORT ÖFFNEN & PUBLIC IP AUSGEBEN
# ==============================================================================
# Öffnet Port 3389 über `az vm open-port` und liest die zugewiesene öffentliche
# IPv4-Adresse sowohl über `az vm show -d` als auch über `az network public-ip show`
# aus.

az vm open-port \
  --resource-group "$RG" \
  --name "$VM" \
  --port 3389

az vm show \
  -g "$RG" \
  -n "$VM" \
  -d \
  --query publicIps \
  -o tsv

PUBLIC_IP="$(az network public-ip show \
  --resource-group "$RG" \
  --name "$PIP" \
  --query ipAddress \
  --output tsv)"

printf '\nVM %s bereit. Public IP: %s (RDP erlaubt von %s)\n' \
  "$VM" "$PUBLIC_IP" "$RDP_SOURCE_CIDR"
