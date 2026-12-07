locals {
  # ---------------------------------------------------------------------------
  # The rule: who sees real values
  # ---------------------------------------------------------------------------
  # A role passes if it is active in the session (covers dynamic table refresh
  # as the owner role) OR granted to the user at all (secondary roles off).
  unmask_condition = length(var.pii_roles) == 0 ? "FALSE" : join("\n    OR ", flatten([
    for r in var.pii_roles : [
      "IS_ROLE_IN_SESSION('${upper(r)}')",
      "ARRAY_CONTAINS('${upper(r)}'::VARIANT, PARSE_JSON(CURRENT_AVAILABLE_ROLES()))",
    ]
  ]))

  # ---------------------------------------------------------------------------
  # The policies: one per kind of data
  # ---------------------------------------------------------------------------
  masking_policies = {
    # jane.doe@example.com -> ****@example.com
    MASK_EMAIL = {
      data_type = "VARCHAR"
      comment   = "Email: hide the part before @."
      body      = <<-SQL
        CASE
          WHEN ${local.unmask_condition}
            THEN VAL
          ELSE REGEXP_REPLACE(VAL, '^[^@]+', '****')
        END
      SQL
    }

    # +447700900123 -> *********0123
    MASK_PHONE = {
      data_type = "VARCHAR"
      comment   = "Phone: keep the last 4 digits."
      body      = <<-SQL
        CASE
          WHEN ${local.unmask_condition}
            THEN VAL
          ELSE CONCAT(REPEAT('*', GREATEST(LENGTH(VAL) - 4, 0)), RIGHT(VAL, 4))
        END
      SQL
    }

    # AB123456C -> ***MASKED***
    MASK_NATIONAL_ID = {
      data_type = "VARCHAR"
      comment   = "National ID: hide completely."
      body      = <<-SQL
        CASE
          WHEN ${local.unmask_condition}
            THEN VAL
          ELSE '***MASKED***'
        END
      SQL
    }

    # 1990-07-14 -> 1990-01-01
    MASK_DATE = {
      data_type = "DATE"
      comment   = "Date of birth: year only."
      body      = <<-SQL
        CASE
          WHEN ${local.unmask_condition}
            THEN VAL
          ELSE DATE_TRUNC('YEAR', VAL)
        END
      SQL
    }
  }
}