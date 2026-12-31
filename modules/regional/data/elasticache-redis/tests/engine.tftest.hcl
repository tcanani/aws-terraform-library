mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name               = "app"
  environment        = "dev"
  tier               = "standard"
  subnet_ids         = ["subnet-a", "subnet-b"]
  security_group_ids = ["sg-0123456789abcdef0"]
}

run "redis_is_the_default" {
  command = plan

  assert {
    condition     = aws_elasticache_replication_group.this.engine == "redis" && aws_elasticache_replication_group.this.engine_version == "7.1" && aws_elasticache_parameter_group.this.family == "redis7"
    error_message = "The default is Redis 7.1 with its own parameter family."
  }
}

run "valkey_gets_its_own_version_and_family" {
  command = plan

  variables {
    engine = "valkey"
  }

  assert {
    condition     = aws_elasticache_replication_group.this.engine == "valkey" && aws_elasticache_replication_group.this.engine_version == "8.2" && aws_elasticache_parameter_group.this.family == "valkey8"
    error_message = "Valkey must not use a Redis version or parameter family."
  }
}

run "connection_url_uses_tls_when_the_cluster_does" {
  command = apply

  assert {
    condition     = startswith(output.connection_url, "rediss://")
    error_message = "A client that connects without TLS cannot reach an encrypted cluster."
  }
}

run "connection_url_without_tls" {
  command = apply

  variables {
    transit_encryption_enabled = false
  }

  assert {
    condition     = startswith(output.connection_url, "redis://")
    error_message = "Without transit encryption the scheme is redis."
  }
}
