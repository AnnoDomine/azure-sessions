# ==============================================================================
# 2. AKTUELLEN BENUTZER & DIRECTORY-ROLLEN ENUMERIEREN
# ==============================================================================
# Liest das eigene Microsoft-Entra-ID-Benutzerobjekt anhand von `$UPN` aus und
# prüft, ob dem Benutzer direkt Entra-ID-Directory-Rollen zugewiesen sind.
#
# Voraussetzung:
# - Aktive Microsoft-Graph-Session als EntraGoat-Stage-1-Startbenutzer
#   (z. B. via `Connect-MgGraph`) und geladene Variable `$UPN`.
#
# Parameter:
#   -Filter "userPrincipalName eq '$UPN'"        : Filtert exakt nach dem UPN
#   -Filter "principalId eq '$($currentUser.Id)'" : Listet alle Directory Role
#                                                   Assignments des Benutzers

$currentUser = Get-MgUser -Filter "userPrincipalName eq '$UPN'"
Get-MgRoleManagementDirectoryRoleAssignment -Filter "principalId eq '$($currentUser.Id)'"
