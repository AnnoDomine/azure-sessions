# ==============================================================================
# 3. OWNED GROUPS & SERVICE PRINCIPALS ENUMERIEREN
# ==============================================================================
# Durchsucht alle Gruppen und Service Principals (Enterprise Applications) im
# Tenant danach, bei welchen Objekten der aktuelle Benutzer (`$currentUser.Id`)
# als Owner eingetragen ist.
#
# Sicherheitsrelevanz:
# - Ownership über eine Gruppe oder einen Service Principal ist ein klassischer
#   Privilege-Escalation-Pfad in Microsoft Entra ID, da Owner häufig Credentials
#   hinzufügen oder Gruppenmitgliedschaften verändern können.
#
# Parameter:
#   -All                          : Ruft sämtliche Objekte (mit Paging) ab
#   -GroupId / -ServicePrincipalId : Objekt-ID des jeweils geprüften Elements
#   -ErrorAction SilentlyContinue : Unterdrückt Fehler bei Objekten ohne
#                                   Leseberechtigung auf die Owner-Liste

Get-MgGroup -All | Where-Object {
    (Get-MgGroupOwner -GroupId $_.Id -ErrorAction SilentlyContinue).Id -contains $currentUser.Id
}

Get-MgServicePrincipal -All | Where-Object {
    (Get-MgServicePrincipalOwner -ServicePrincipalId $_.Id -ErrorAction SilentlyContinue).Id -contains $currentUser.Id
}
