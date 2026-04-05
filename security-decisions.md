# Security Configuration Decisions

## Authentication Security: Microsoft Entra ID Security Defaults

### What Was Implemented
Enabled Microsoft Entra ID Security Defaults across all users in the
`musahissahghoutlook.onmicrosoft.com` tenant, covering all 54 users
including 51 synced from on-premises Active Directory.

### What Security Defaults Enforces
- MFA required for all users on first cloud sign-in
- MFA always required for Global Administrator accounts
- Legacy authentication protocols blocked (SMTP Auth, IMAP, POP3)
- All users must register MFA within 14 days of first login
- Azure management portal requires MFA regardless of other settings

### Why Security Defaults Instead of Conditional Access
Conditional Access policies require Microsoft Entra ID P1 or P2 licensing.
The Azure free tier includes Entra ID Free, which does not support
Conditional Access policy creation.

Security Defaults provide equivalent baseline protection and are the
Microsoft-recommended configuration for organizations without premium
licensing. This is the default security configuration Microsoft enables
on all new tenants created after October 2019.

### Security Defaults vs Conditional Access Comparison

| Feature | Security Defaults | Conditional Access |
|---|---|---|
| MFA for all users | Yes | Yes |
| License required | No (Free) | Yes (P1/P2) |
| Granular policy control | No | Yes |
| Location-based rules | No | Yes |
| Per-app rules | No | Yes |
| Service account exclusions | Limited | Full control |
| Best for | SMBs, labs, free tier | Enterprise |

### Real-World Relevance
Many small government agencies, nonprofits, and small-to-medium businesses
run Security Defaults as their primary identity security configuration.
Understanding when to use Security Defaults versus Conditional Access —
and being able to articulate the licensing difference — is an important
distinction for IT support professionals working in hybrid environments.

### MFA Verification
Tested MFA enforcement by signing into portal.office.com as synced user
`arobinson@musahissahghoutlook.onmicrosoft.com`. User was immediately
prompted with "Let's keep your account secure" — confirming Security
Defaults is actively enforcing MFA registration on first cloud sign-in.

See screenshot: `screenshots/12-mfa-prompt-working.png`
