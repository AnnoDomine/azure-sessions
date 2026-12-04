# ==============================================================================
# 7. FLAG-ABRUF ÜBER MICROSOFT GRAPH EXPLORER (BROWSER)
# ==============================================================================
# Öffnet den Microsoft Graph Explorer im Standardbrowser. Dort erfolgt der Login
# mit den in Schritt 6 ausgegebenen Zugangsdaten (`$targetAdmin.UserPrincipalName`
# und `$newAdminPassword`), um die Stage-1-Flag aus den Extension Attributes
# auszulesen.
#
# Manueller Ablauf im Microsoft Graph Explorer:
# 1. Mit dem kompromittierten Admin-Account (`EntraGoat-admin-s1...`) anmelden
# 2. HTTP-Methode `GET` auf folgenden Endpoint ausführen:
#    https://graph.microsoft.com/v1.0/me?$select=id,userPrincipalName,onPremisesExtensionAttributes
# 3. In der JSON-Antwort den Wert auslesen unter:
#    onPremisesExtensionAttributes -> extensionAttribute1

Start-Process "https://developer.microsoft.com/en-us/graph/graph-explorer"
