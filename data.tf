# Snowflake credentials read from Vault at plan/apply time.
# Ephemeral: values are never persisted to state or plan files.
ephemeral "vault_kv_secret_v2" "snowflake" {
  mount = var.vault_kv_mount
  name  = var.vault_secret_path
}
