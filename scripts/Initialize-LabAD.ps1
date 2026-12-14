<#
.SYNOPSIS
    Provisions a clean Active Directory OU hierarchy, departmental security groups,
    and sample users from a CSV file in an idempotent way.
.NOTES
    Run on a Domain Controller (or RSAT-enabled workstation) as a Domain Admin.
#>
[CmdletBinding()]
param (
    [string]$CsvPath = ".\samples\users.example.csv",
    [string]$RootOUName = "Corp"
)

Import-Module ActiveDirectory -ErrorAction Stop

$domain   = Get-ADDomain
$domainDN = $domain.DistinguishedName
$dnsRoot  = $domain.DNSRoot
$rootOUDN = "OU=$RootOUName,$domainDN"

function Ensure-OU {
    param ([string]$Name, [string]$Path)
    $targetDN = "OU=$Name,$Path"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$targetDN'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $Name -Path $Path -ProtectedFromAccidentalDeletion $true
        Write-Host "[CREATED] OU: $targetDN" -ForegroundColor Green
    } else {
        Write-Host "[EXISTS]  OU: $targetDN" -ForegroundColor DarkGray
    }
}

# 1. Create base OU hierarchy
Ensure-OU -Name $RootOUName -Path $domainDN
foreach ($subOU in @("Users", "Workstations", "Servers", "Groups", "DisabledAccounts")) {
    Ensure-OU -Name $subOU -Path $rootOUDN
}

$usersRootDN  = "OU=Users,$rootOUDN"
$groupsRootDN = "OU=Groups,$rootOUDN"

# 2. Import CSV and create departmental OUs, security groups, and users
if (-not (Test-Path $CsvPath)) {
    throw "CSV file not found at path: $CsvPath"
}

$defaultPassword = Read-Host -Prompt "Enter temporary initial password for new lab users" -AsSecureString
$users = Import-Csv -Path $CsvPath

foreach ($u in $users) {
    $deptOUName = $u.Department
    $deptOUDN   = "OU=$deptOUName,$usersRootDN"
    Ensure-OU -Name $deptOUName -Path $usersRootDN

    $groupName = "GRP_$($deptOUName)_Users"
    if (-not (Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $groupName -GroupScope Global -GroupCategory Security -Path $groupsRootDN
        Write-Host "[CREATED] Group: $groupName" -ForegroundColor Green
    }

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.SamAccountName)'" -ErrorAction SilentlyContinue)) {
        New-ADUser `
            -Name "$($u.FirstName) $($u.LastName)" `
            -GivenName $u.FirstName `
            -Surname $u.LastName `
            -SamAccountName $u.SamAccountName `
            -UserPrincipalName "$($u.SamAccountName)@$dnsRoot" `
            -Department $u.Department `
            -Title $u.Title `
            -Path $deptOUDN `
            -AccountPassword $defaultPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        Add-ADGroupMember -Identity $groupName -Members $u.SamAccountName
        Write-Host "[CREATED] User: $($u.SamAccountName) -> $groupName" -ForegroundColor Green
    } else {
        Write-Host "[EXISTS]  User: $($u.SamAccountName)" -ForegroundColor DarkGray
    }
}