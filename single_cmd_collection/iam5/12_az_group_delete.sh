#!/usr/bin/env bash
# ==============================================================================
# 12. CLEANUP: RESOURCE GROUP LÖSCHEN
# ==============================================================================
# Löscht die gesamte Resource Group inkl. VM, Managed Identity, Public IP, NSG
# und Storage Account asynchron im Hintergrund zur Kostenvermeidung.
#
# Parameter:
#   -n / --name $RG : Name der zu löschenden Resource Group (rg-mi-demo)
#   --yes           : Überspringt die interaktive Sicherheitsabfrage
#   --no-wait       : Gibt die Shell sofort wieder frei (asynchrones Löschen)

az group delete \
  --name "$RG" \
  --yes \
  --no-wait
