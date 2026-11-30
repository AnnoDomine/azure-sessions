#!/usr/bin/env bash
# ==============================================================================
# 0. UMGEBUNGSVARIABLEN (ENVIRONMENT VARIABLES)
# ==============================================================================
# Zentrale Basis-Umgebungsvariablen für IAM 5 (Non-Human Identities / Managed
# Identities & Azure IMDS).
# Die Zufallszahl ($RANDOM) stellt sicher, dass der Name des Storage Accounts
# global eindeutig ist.
#
# Hinweise zur Nutzung:
# - Mit `source 00_env_variables.sh` in die aktuelle Shell laden, damit die
#   Variablen für alle nachfolgenden Schritte erhalten bleiben.

# Ziel-Resource-Group, Azure-Region und Name der Demo-VM
export RG="rg-mi-demo"
export LOC="westeurope"
export VM="vm-mi-demo"

# Global eindeutiger Name für den Azure Storage Account (nur Kleinbuchstaben & Ziffern)
export STORAGE="stmidemo$RANDOM"

# Platzhalter für später dynamisch ermittelte IDs und IP-Adressen (Schritte 03 & 05)
export PRINCIPAL_ID=""
export VM_IP=""
export SUB_ID=""
export MY_OID=""
