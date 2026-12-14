# Group Policy (GPO) Baseline

Standard workstation and user hardening policies applied in the Active Directory lab. All GPOs are linked to custom OUs under `OU=Corp` rather than editing the Default Domain Policy unnecessarily.

## Applied Policies

| GPO Name | Linked Scope | Configuration Summary | Purpose |
| :--- | :--- | :--- | :--- |
| `GPO-SEC-PasswordPolicy` | Domain Root | Min length 12 chars, complexity enabled, lockout after 5 failed attempts (15 min) | Enforce baseline credential hygiene |
| `GPO-WS-ScreenLock` | `OU=Workstations,OU=Corp` | Interactive logon machine inactivity limit set to 600 seconds | Prevent unattended unlocked endpoints |
| `GPO-USR-RestrictAdminTools` | `OU=Operations,OU=Users,OU=Corp` | Disable Control Panel settings access and Command Prompt for standard non-IT users | Reduce accidental misconfigurations |
| `GPO-WS-RDP-ITOnly` | `OU=Workstations,OU=Corp` | Allow Remote Desktop access exclusively for IT support security group via Windows Firewall rules | Enforce least-privilege remote support |

## Client-Side Verification Workflow

After linking a GPO and joining a Windows client workstation to the domain (pointing its primary DNS to the Domain Controller):

1. Force immediate policy refresh on the client:
   ```cmd
   gpupdate /force