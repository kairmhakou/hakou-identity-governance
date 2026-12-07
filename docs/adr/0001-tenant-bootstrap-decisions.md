# ADR-0001: Tenant bootstrap decisions

- Status: Accepted
- Date: 2026-12-06

## Context
New Entra tenant for Hakou Cloud Solutions (learning/portfolio tenant).
Identity and governance will be managed with Terraform from a public GitHub repo.

## Decisions
1. Initial domain: `hakoucloud.onmicrosoft.com` (as printed by the Graph domains query).
2. Two break-glass Global Admin accounts, outside all groups, MFA on a dedicated device until FIDO2 keys are added.
3. Entra ID P2 trial is NOT started yet; it is reserved for Phase 5 (PIM and Conditional Access).
4. Terraform Graph permissions start least-privilege: Group.ReadWrite.All and User.Read.All only.
5. Subscription budget `budget-hakou-monthly` (EUR 25, alerts at 50/80/100% actual and 100% forecast)
   was created manually in the portal; it will be imported into Terraform in Phase 2.

## Consequences
- Security defaults stay on until Phase 5.
- The manually created budget is temporary drift until it is imported into Terraform.