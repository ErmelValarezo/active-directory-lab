# Active Directory & GPO Lab

Documentation and PowerShell automation scripts for a virtualized **Windows Server Active Directory Domain Services (AD DS)** lab running on Proxmox VE. Built to practice Help Desk L1/L2 identity management, DNS integration, OU architecture, and Group Policy administration.

## Lab Topology

- **Hypervisor:** Proxmox VE (isolated virtualized lab environment)
- **Domain Controller:** Windows Server (`AD DS`, `DNS`, `Group Policy Management`)
- **Reference Lab Domain:** `ad.corp.internal` (avoids `.local` mDNS conflicts on mixed Linux/Windows networks)
- **Management:** Local console, Windows Admin Center, and PowerShell (`ActiveDirectory` module)

## Organizational Unit (OU) Hierarchy

Custom OUs separate administrative objects so GPOs can be scoped cleanly without touching default Active Directory containers (`CN=Users`, `CN=Computers`):

- **`OU=Corp`**
  - `OU=Users` — Sub-OUs by department (`IT`, `Operations`, `Finance`)
  - `OU=Workstations` — Domain-joined Windows client machines
  - `OU=Servers` — Member servers
  - `OU=Groups` — Role-based Global Security Groups (`GRP_<Dept>_Users`)
  - `OU=DisabledAccounts` — Offboarded user accounts kept for audit retention

## Repository Structure

- `scripts/Initialize-LabAD.ps1` — Idempotent PowerShell script to create the OU structure, departmental security groups, and bulk-provision users from CSV.
- `samples/users.example.csv` — Sanitized CSV template for user onboarding.
- `docs/gpo-baseline.md` — Security and workstation GPO baseline plus client-side verification commands (`gpupdate`, `gpresult`, `nltest`).

## Usage (Domain Controller)

Run from an elevated PowerShell session on the Domain Controller:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Initialize-LabAD.ps1 -CsvPath .\samples\users.example.csv