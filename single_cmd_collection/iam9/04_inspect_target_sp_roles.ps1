# ==============================================================================
# 4. ZIEL-SERVICE-PRINCIPAL, DIRECTORY-ROLLEN & TENANT-ID AUSLESEN
# ==============================================================================
# Lädt das Objekt des in Schritt 3 identifizierten Service Principals
# (`Finance Analytics Dashboard`), löst alle ihm zugewiesenen Entra-ID-Directory-
# Rollen auf (Name & Beschreibung via UnifiedRoleDefinitionId) und speichert die
# Tenant-ID (`$tenantId`) für die spätere App-Authentifizierung.
#
# Parameter:
#   -Filter "displayName eq '$SP_DISPLAY_NAME'" : Findet den Ziel-SP per Namen
#   -Filter "principalId eq '$($SP.Id)'"        : Listet Role Assignments des SP
#   -UnifiedRoleDefinitionId                    : Löst die Rollen-ID in die
#                                                 lesbare Rollendefinition auf

$SP = Get-MgServicePrincipal -Filter "displayName eq '$SP_DISPLAY_NAME'"

Get-MgRoleManagementDirectoryRoleAssignment -Filter "principalId eq '$($SP.Id)'" | ForEach-Object {
    Get-MgRoleManagementDirectoryRoleDefinition -UnifiedRoleDefinitionId $_.RoleDefinitionId
}

$tenantId = (Get-MgOrganization).Id
