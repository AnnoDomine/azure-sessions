#!/usr/bin/env bash
# ==============================================================================
# 5. WINDOWS SERVER 2022 VM (DC1) ERSTELLEN
# ==============================================================================
# Fragt das Admin-Passwort verdeckt ab, erstellt die Windows-Server-2022-Gen2-VM
# (DC1) mit der vorbereiteten NIC und löscht das Passwort anschließend aus der
# Shell-Umgebung.
# Parameter:
#   --nics        $NIC          : Zuvor erstellte Netzwerkkarte
#   --image       $VM_IMAGE     : Windows Server 2022 Datacenter Gen2
#   --size        $VM_SIZE      : VM-Größe (Standard_D2s_v6)
#   --os-disk-name $OS_DISK     : Name des OS-Datenträgers (osdisk-dc1)
#   --storage-sku $OS_DISK_SKU  : Datenträger-SKU (StandardSSD_LRS)

read -r -s -p "Admin-Passwort für ${ADMIN_USER}: " ADMIN_PASSWORD
printf '\n'

az vm create \
  --resource-group "$RG" \
  --location "$REGION" \
  --name "$VM" \
  --nics "$NIC" \
  --image "$VM_IMAGE" \
  --size "$VM_SIZE" \
  --admin-username "$ADMIN_USER" \
  --admin-password "$ADMIN_PASSWORD" \
  --os-disk-name "$OS_DISK" \
  --storage-sku "$OS_DISK_SKU" \
  --output table

unset ADMIN_PASSWORD
