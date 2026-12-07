variable "database_name" {
  description = "Names of the databases to create."
  type        = string
}

variable "schema_name" {
  description = "Names of the schemas to create inside the first database."
  type        = string
}

variable "vault_address" {
  description = "Vault server address. Leave null to use the VAULT_ADDR environment variable."
  type        = string
  default     = null
}

variable "vault_kv_mount" {
  description = "Mount path of the Vault KV v2 secrets engine."
  type        = string
  default     = "secret"
}

variable "vault_secret_path" {
  description = "Path of the secret within the KV mount holding the Snowflake credentials."
  type        = string
  default     = "datheon/snowflake_data"
}

variable "masking_policies" {
  description = "Masking policies to create. The map key is the policy name."
  type = map(object({
    data_type      = string       # VARCHAR, NUMBER, DATE...
    unmasked_roles = list(string) # roles that see the real value
    masked_value   = string       # SQL expression everyone else sees
    comment        = optional(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags to create. The map key is the tag name; masking_policies lists keys from var.masking_policies."
  type = map(object({
    comment                = optional(string)
    ordered_allowed_values = optional(list(string))
    masking_policies       = optional(list(string), [])
    propagate              = optional(string)
    on_conflict = optional(object({
      allowed_values_sequence = optional(bool)
      custom_value            = optional(string)
    }))
  }))
  default = {}
}

#---------tag association -------

variable "assignments" {
  description = "Tag assignments. Passed to the association module, which types and validates them."
  type        = any
  default     = {}
}

variable "pii_roles" {
  description = "Roles that see unmasked PII. Include service roles (e.g. dynamic table owners)."
  type        = list(string)

  validation {
    condition     = alltrue([for r in var.pii_roles : can(regex("^[A-Za-z_][A-Za-z0-9_$]*$", r))])
    error_message = "pii_roles must be plain role names."
  }
}