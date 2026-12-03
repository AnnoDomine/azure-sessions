# ==============================================================================
# 7. DOMAIN CONTROLLER (DC1) – AD DS & ENTRA CONNECT VORBEREITUNG
# ==============================================================================
# Diese PowerShell-Schritte werden nach dem RDP-Login direkt auf DC1 ausgeführt.
# Hinweis: Nach Install-ADDSForest erfolgt ein automatischer Neustart; die
# nachfolgenden Schritte werden nach dem erneuten Login (als demouser) ausgeführt.

# 1. Active Directory Domain Services (AD DS) promoten
Install-ADDSForest `
  -DomainName "corp.contoso.com" `
  -DomainNetbiosName "CORP" `
  -InstallDNS `
  -Force

# Nach dem Neustart und Login mit 'demouser':
# 2. Active Directory Users and Computers öffnen (OUs & Benutzer anlegen)
dsa.msc

# 3. Temp-Verzeichnis für Microsoft Entra Connect anlegen & Entra-Portal öffnen
New-Item -ItemType Directory -Path C:\Temp -Force
Start-Process "https://entra.microsoft.com"
