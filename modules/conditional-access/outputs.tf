output "policy_ids" {
  value = {
    mfa_admins        = azuread_conditional_access_policy.mfa_admins.id
    block_legacy_auth = azuread_conditional_access_policy.block_legacy_auth.id
  }
}