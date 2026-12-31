mock_provider "aws" {}

variables {
  name        = "app"
  environment = "dev"
  tier        = "enterprise"
}

run "enterprise_lock_can_be_removed" {
  command = plan
  assert {
    condition     = aws_backup_vault_lock_configuration.this[0].changeable_for_days == null
    error_message = "A lock that nobody can remove must be asked for."
  }
}

run "permanent_lock_is_opt_in" {
  command = plan
  variables {
    changeable_for_days = 3
  }
  assert {
    condition     = aws_backup_vault_lock_configuration.this[0].changeable_for_days == 3
    error_message = "The caller must be able to ask for compliance mode."
  }
}
