# Troubleshooting & Lessons Learned

This document captures every real error encountered during this project
and the exact steps used to resolve each one. This is the most valuable
section of this portfolio project — real troubleshooting demonstrates
more skill than a clean run would.

---

## Error 1: AADSTS50020 — Wrong Account Type

**Error message:**
```
AADSTS50020: User account 'musah.issah.gh@outlook.com' from identity
provider 'live.com' does not exist in tenant 'Microsoft Services'
```

**When it occurred:** Entra Connect wizard → "Connect to Microsoft Entra ID" step

**Root cause:**
Personal Microsoft/Outlook accounts (live.com) cannot authenticate
Entra Connect. The wizard requires a cloud-only Entra ID work account
that lives inside the destination tenant.

**Resolution:**
1. Go to entra.microsoft.com → Identity → Users → New user → Create new user
2. Create: `syncadmin@musahissahghoutlook.onmicrosoft.com`
3. Assign Global Administrator role
4. Open private browser → sign in as syncadmin → complete password activation
5. Return to Entra Connect wizard → use syncadmin account

**Time to resolve:** ~20 minutes
**Key lesson:** Always create a dedicated cloud-only tenant admin account
before starting Entra Connect. Never use a personal Microsoft account.

---

## Error 2: M365 Developer Sandbox Denied

**Error message:**
```
"You don't currently qualify for a Microsoft 365 Developer Program
sandbox subscription."
```

**When it occurred:** Attempted signup at developer.microsoft.com/microsoft-365/dev-program

**Root cause:**
Microsoft tightened eligibility for the free M365 Developer sandbox
in 2024-2025. Accounts without active development history (GitHub
commits, Visual Studio usage, etc.) are frequently denied.

**Resolution:**
Used the existing Azure free account tenant instead. The Entra ID Free
tier included with every Azure account is sufficient to:
- Install and run Entra Connect
- Sync on-premises users to Azure
- Enforce MFA via Security Defaults

For Conditional Access (which requires P1/P2), switched to Security
Defaults as the MFA enforcement method.

**Time to resolve:** ~15 minutes
**Key lesson:** The M365 sandbox denial is extremely common and well-documented.
The Azure free tenant achieves 90% of what the project requires.
Security Defaults is a legitimate alternative to Conditional Access.

---

## Error 3: AADSTS700016 — App Registration in Wrong Tenant

**Error message:**
```
AADSTS700016: Application with identifier '0ca877e8-146b-40be-b998-
7e4c5028f10e' was not found in the directory 'Microsoft Services'.
This can happen if the application has not been installed by the
administrator of the tenant or consented to by any user in the tenant.
```

**When it occurred:** Entra Connect wizard → final "Configuring" stage

**Root cause:**
During a previous failed installation attempt (Error 1), Entra Connect
partially registered an application in the tenant. When the wizard ran
again, it tried to authenticate using a certificate for that orphaned
app — but the app was registered against `Microsoft Services` (the
personal account namespace) rather than the correct Entra tenant.

**Resolution:**
1. Went to portal.azure.com → Microsoft Entra ID → App registrations → All applications
2. Found app registered on the date of the failed run with no proper name
3. Deleted the orphaned app registration
4. Reran the full Entra Connect wizard from scratch using the syncadmin account
5. Installation completed successfully

**Time to resolve:** ~45 minutes (including diagnosis from installation logs)
**Key lesson:** When Entra Connect fails mid-installation, always check
App Registrations before retrying. Failed installations leave orphaned
entries that will cause subsequent attempts to fail with AADSTS700016.
The installation log at `C:\ProgramData\AADConnect\trace-*.log` shows
exactly what happened.

---

## Error 4: Conditional Access Create Button Greyed Out

**Error message:**
No error message — the "+ New policy" Create button was simply unclickable
in the Conditional Access policies blade.

**When it occurred:** Entra admin center → Identity → Protection → Conditional Access

**Root cause:**
Conditional Access is a Microsoft Entra ID P1 or P2 feature. The Azure
free tier includes Entra ID Free, which does not include Conditional Access.
The UI renders but the creation functionality is locked behind licensing.

**Resolution:**
Enabled Security Defaults instead:
- entra.microsoft.com → Identity → Overview → Properties
- Manage security defaults → Enabled → Save

Security Defaults enforces MFA for all users across the tenant at no
additional cost and requires no P1/P2 licensing.

**Time to resolve:** ~5 minutes once the cause was identified
**Key lesson:** Understanding the Microsoft licensing model is an important
IT professional skill. Entra ID Free → Basic → P1 → P2 is a progression
with specific features at each tier. Conditional Access sits at P1.
Being able to explain this licensing distinction demonstrates depth of
knowledge beyond just clicking buttons.

---

## Warning (Non-Blocking): UPN Suffix Mismatch

**Warning message in Entra Connect wizard:**
```
Users will not be able to sign-in to Azure AD with on-premises credentials
as the Azure tenant (outlook.com) has no verified domains.
```

**Status:** Warning only — not a blocking error

**Explanation:**
The on-premises domain `company.org` is a non-routable internal domain.
Azure requires a routable public domain for UPN matching. Since no public
domain was purchased, the `.onmicrosoft.com` domain was used as the UPN
suffix instead. This generates a warning in the wizard but does not
prevent synchronization from working.

**Resolution:**
Checked "Continue without matching all UPN suffixes to verified domains"
and proceeded. Users synced successfully. UPN suffix was pre-configured
in Active Directory Domains and Trusts before the wizard ran.

---

## Warning (Non-Blocking): Active Directory Recycle Bin Not Enabled

**Warning message on Configuration Complete screen:**
```
The Active Directory Recycle Bin is not enabled for your forest (company.org)
and is strongly recommended.
```

**Status:** Recommendation only — does not affect sync functionality

**What AD Recycle Bin does:**
Allows recovery of deleted AD objects (users, groups, OUs) without
requiring a full AD restore from backup. Strongly recommended in
production environments.

**Resolution for future:**
Enable via PowerShell on the Domain Controller:
```powershell
Enable-ADOptionalFeature 'Recycle Bin Feature' `
  -Scope ForestOrConfigurationSet `
  -Target 'company.org'
```

---

## Overall Troubleshooting Statistics

| Error | Severity | Time to Resolve |
|---|---|---|
| AADSTS50020 — Wrong account | Blocking | 20 min |
| M365 Sandbox denied | Blocking | 15 min |
| AADSTS700016 — Orphaned app | Blocking | 45 min |
| Conditional Access locked | Blocking | 5 min |
| UPN mismatch warning | Non-blocking | 0 min |
| AD Recycle Bin warning | Non-blocking | 0 min |
| **Total** | | **~85 min** |

Total troubleshooting time: approximately 85 minutes out of a 6-hour build.
This is realistic for enterprise identity configuration work.
