

module "tags" {
  source = "git::https://github.com/007ekho/snowflake_tag_module.git?ref=main"

 

  database = upper(var.database_name)
  schema   = upper(var.schema_name)
  tags     = var.tags

  depends_on = [module.masking_policies]
}

module "tag_associations" {
  source = "git::https://github.com/007ekho/snowflake_tag_association.git?ref=main"


  tag_database = upper(var.database_name)
  tag_schema   = upper(var.schema_name)
  assignments  = var.assignments

  # Tags must exist before anything can be tagged with them.
  depends_on = [module.tags]
}

module "masking_policies" {
  source = "git::https://github.com/007ekho/snowflake_masking_module.git?ref=main"


  database = upper(var.database_name)
  schema   = upper(var.schema_name)
  policies = local.masking_policies
}