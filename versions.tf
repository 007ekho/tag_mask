terraform {
  required_version = ">= 1.10" # ephemeral resources

  required_providers {
    snowflake = {
      source  = "snowflakedb/snowflake"
      version = ">= 1.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = ">= 4.7" # ephemeral vault_kv_secret_v2
    }
  }
}
