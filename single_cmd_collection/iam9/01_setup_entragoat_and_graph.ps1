# ==============================================================================
# 1. ENTRAGOAT KLONEN & MICROSOFT GRAPH POWERSHELL-MODUL INSTALLIEREN
# ==============================================================================
# Lädt das EntraGoat-Repository von Semperis herunter und installiert das
# Microsoft.Graph PowerShell SDK für den aktuellen Benutzer.
#
# Voraussetzungen:
# - Windows PowerShell >= 5.1 (oder PowerShell 7+)
# - Git muss installiert und im PATH verfügbar sein
#
# Hinweis zu PowerShell 5.1:
# - Der Verkettungsoperator `&&` wird erst ab PowerShell 7 unterstützt.
#   In Windows PowerShell 5.1 werden `git clone` und `Set-Location` (`cd`)
#   daher als getrennte Befehle ausgeführt.
#
# Parameter:
#   -Scope CurrentUser : Installiert das Modul ohne lokale Admin-Rechte im
#                        Benutzerprofil
#   -Force             : Überspringt Rückfragen und aktualisiert bei Bedarf

git clone https://github.com/Semperis/EntraGoat
Set-Location EntraGoat

Install-Module Microsoft.Graph -Scope CurrentUser -Force
