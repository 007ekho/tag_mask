database_name = "governance"
schema_name   = "tag_schema"



vault_address     = "http://51.20.103.5:8200"
vault_kv_mount    = "secret"
vault_secret_path = "datheon/snowflake_data"


pii_roles = ["PII_READER", "DT_OWNER"]


tags = {
  PII_EMAIL = {
    ordered_allowed_values = ["TRUE"]
    masking_policies       = ["MASK_EMAIL"]
    propagate              = "ON_DEPENDENCY_AND_DATA_MOVEMENT"
    comment                = "Column holds email addresses."
  }


}

assignments = {
  crm_email = {
    tag         = "PII_EMAIL"
    value       = "TRUE"
    object_type = "COLUMN"
    objects = [
      { database = "PROD_CORE_DB", schema = "CRM", table = "CUSTOMERS", column = "EMAIL" }]
  }
}