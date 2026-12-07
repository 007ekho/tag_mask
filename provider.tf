provider "vault" {
  address = var.vault_address
}

# Snowflake is configured entirely from the Vault secret: no credentials
# appear in this repo, and none are written to state. See data.tf.
#
# This uses key-pair authentication (SNOWFLAKE_JWT) rather than a password,
# which is the supported path for automation users.
provider "snowflake" {
  organization_name = ephemeral.vault_kv_secret_v2.snowflake.data["org_name"]
  account_name      = ephemeral.vault_kv_secret_v2.snowflake.data["account_name"]
  user              = ephemeral.vault_kv_secret_v2.snowflake.data["user"]
  role              = ephemeral.vault_kv_secret_v2.snowflake.data["role"]
  warehouse         = ephemeral.vault_kv_secret_v2.snowflake.data["warehouse"]

  authenticator = "SNOWFLAKE_JWT"
  private_key   = ephemeral.vault_kv_secret_v2.snowflake.data["private_key"]
}