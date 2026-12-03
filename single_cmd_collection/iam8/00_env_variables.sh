#!/usr/bin/env bash
# ==============================================================================
# 0. UMGEBUNGSVARIABLEN (ENVIRONMENT VARIABLES)
# ==============================================================================
# Zentrale Basis-Umgebungsvariablen für IAM 8 (Hybrid Identity / Entra Identity
# Bridge mit Windows Server 2022 Domain Controller DC1).
#
# Hinweise zur Nutzung:
# - Mit `source 00_env_variables.sh` in die aktuelle Shell laden, damit die
#   Variablen für alle nachfolgenden Schritte erhalten bleiben.
# - RDP_SOURCE_CIDR ermittelt automatisch die eigene öffentliche IP (/32), falls
#   sie nicht vorab gesetzt wurde.

export RG="rg-entra-identity-bridge"
export REGION="germanywestcentral"
export SUBSCRIPTION=""

export VNET="vnet-entra-identity-bridge"
export SUBNET="snet-dc1"
export NSG="nsg-dc1"
export PIP="pip-dc1"
export NIC="nic-dc1"

export VM="DC1"
export VM_SIZE="Standard_D2s_v6"
export ADMIN_USER="azureuser"
export VM_IMAGE="MicrosoftWindowsServer:WindowsServer:2022-datacenter-g2:latest"
export OS_DISK="osdisk-dc1"
export OS_DISK_SKU="StandardSSD_LRS"

export RDP_SOURCE_CIDR="${RDP_SOURCE_CIDR:-$(curl -fsS https://api.ipify.org)/32}"
