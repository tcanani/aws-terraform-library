# =============================================================================
# Backup Cross-Account Module - Version Constraints
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"

      # aws: the account with the resources. aws.destination: the one that keeps the copies
      configuration_aliases = [aws.destination]
    }
  }
}
