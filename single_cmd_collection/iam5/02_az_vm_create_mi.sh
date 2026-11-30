#!/usr/bin/env bash
# ==============================================================================
# 2. VM MIT SYSTEM-ASSIGNED MANAGED IDENTITY ERSTELLEN & SSH-PORT ÖFFNEN
# ==============================================================================
# Erstellt eine Ubuntu-22.04-VM mit aktivierter System-Assigned Managed Identity
# (--assign-identity), sodass die VM eine eigene Non-Human Identity (Service
# Principal) in Microsoft Entra ID erhält, und öffnet Port 22 für SSH.
#
# Parameter (az vm create):
#   -g / --resource-group $RG : Ziel-Resource-Group (rg-mi-demo)
#   -n / --name $VM           : Name der virtuellen Maschine (vm-mi-demo)
#   --image Ubuntu2204        : Ubuntu Server 22.04 LTS Image
#   --size Standard_D2s_v3    : VM-Größe (2 vCPUs, 8 GB RAM)
#   --admin-username          : Name des Administrator-Benutzers (azureuser)
#   --generate-ssh-keys       : Nutzt vorhandene SSH-Keys (~/.ssh/id_rsa) oder erzeugt neue
#   --assign-identity         : Aktiviert die System-Assigned Managed Identity in Entra ID
#   --public-ip-sku Standard  : Erstellt eine Standard Public-IP für direkten SSH-Zugang
#
# Parameter (az vm open-port):
#   --port 22                 : Erlaubt eingehenden SSH-Traffic in der zugehörigen NSG

az vm create \
  --resource-group "$RG" \
  --name "$VM" \
  --image Ubuntu2204 \
  --size Standard_D2s_v3 \
  --admin-username azureuser \
  --generate-ssh-keys \
  --assign-identity \
  --public-ip-sku Standard

az vm open-port \
  --resource-group "$RG" \
  --name "$VM" \
  --port 22
