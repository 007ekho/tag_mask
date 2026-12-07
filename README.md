# Snowflake Tag Masking

Terraform configuration for centrally defining Snowflake data governance tags, masking policies, and column-level tag assignments.

## Problem Statement

Sensitive Snowflake columns need consistent classification and masking across databases. Managing tags and masking policies as separate manual processes makes configuration difficult to review, reproduce, and enforce.

This project solves that problem by managing the complete workflow as Terraform code:

- Create governance tags and allowed values.
- Define masking behavior for sensitive data types.
- Associate tags with database columns.
- Keep sensitive Snowflake credentials outside Terraform state.
- Control which PII roles can see unmasked values.

## How It Works

```text
dev.tfvars
    |
    v
Terraform variables
    |
    +--> HashiCorp Vault --> Snowflake credentials
    |
    +--> Tag module --> Snowflake governance tags
    |       |
    |       v
    +--> Tag association module --> Tags assigned to columns
    |
    +--> Masking module --> Policies applied by tag
```

The configuration is applied in dependency order:

1. Snowflake credentials are retrieved ephemerally from a Vault KV v2 secret.
2. Masking policies are generated from role-aware SQL expressions.
3. Governance tags are created in the configured database and schema.
4. Tags are associated with Snowflake objects, including individual columns.
5. Terraform outputs expose the tagged objects and fully qualified policy names.

## Masking Behavior

| Policy | Data Type | Unmasked Role Behavior | Masked Behavior |
| --- | --- | --- | --- |
| `MASK_EMAIL` | `VARCHAR` | Original email | Replaces text before `@` with `****` |
| `MASK_PHONE` | `VARCHAR` | Original phone number | Keeps the final four digits |
| `MASK_NATIONAL_ID` | `VARCHAR` | Original national ID | Replaces value with `***MASKED***` |
| `MASK_DATE` | `DATE` | Original date | Truncates the date to the year |

Roles can unmask data when they are active in the session or available through the user's secondary roles.

## Repository Structure

| File | Purpose |
| --- | --- |
| `main.tf` | Connects the tag, association, and masking modules |
| `variable.tf` | Defines configurable inputs |
| `locals.tf` | Builds role conditions and masking policy expressions |
| `data.tf` | Reads the ephemeral Vault secret |
| `provider.tf` | Configures Vault and Snowflake providers |
| `versions.tf` | Declares Terraform and provider requirements |
| `dev.tfvars` | Example development configuration |
| `output.tf` | Exposes assignment and policy results |

## Prerequisites

- Terraform 1.10 or newer
- A Snowflake account, database, and schema
- HashiCorp Vault with a KV v2 secrets engine
- Snowflake roles with permission to manage tags and masking policies

## Vault Secret

The Vault secret must contain the following Snowflake key-pair authentication values:

- `org_name`
- `account_name`
- `user`
- `role`
- `warehouse`
- `private_key`

Vault values are retrieved as ephemeral data and are not written to Terraform state or plan files.

Set the Vault location and secret path through `dev.tfvars` or environment-specific variable files.

## Required Inputs

| Variable | Description |
| --- | --- |
| `database_name` | Database containing governance tags |
| `schema_name` | Schema containing governance tags |
| `pii_roles` | Roles permitted to view unmasked PII |
| `vault_address` | Vault server address |
| `vault_kv_mount` | Vault KV mount path |
| `vault_secret_path` | Vault secret path |
| `tags` | Tag definitions |
| `assignments` | Tag assignments for Snowflake objects |
| `masking_policies` | Optional masking policy definitions |

## Commands

Initialize providers:

```bash
terraform init
```

Review configuration changes:

```bash
terraform plan -var-file="dev.tfvars"
```

Create or update Snowflake tags and policies:

```bash
terraform apply -var-file="dev.tfvars"
```

Inspect Terraform outputs:

```bash
terraform output
```

Remove the managed resources:

```bash
terraform destroy -var-file="dev.tfvars"
```

## Example Tag Assignment

```hcl
assignments = {
  crm_email = {
    tag         = "PII_EMAIL"
    value       = "TRUE"
    object_type = "COLUMN"
    objects = [
      {
        database = "PROD_CORE_DB"
        schema   = "CRM"
        table    = "CUSTOMERS"
        column   = "EMAIL"
      }
    ]
  }
}
```

## Outputs

| Output | Description |
| --- | --- |
| `tagged_objects` | Assignment keys mapped to tagged objects |
| `masking_policy_fqns` | Fully qualified masking policy names |

## Security

- Never commit private keys or Vault credentials.
- Restrict write access to `dev.tfvars` and environment-specific variable files.
- Review PII role membership before applying changes.
- Store Terraform state in secure remote storage if this configuration is used by a team.
