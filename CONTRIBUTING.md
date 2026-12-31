# Contributing

Thank you for your interest in contributing to the AWS Terraform Library!

## Reporting Bugs

Open a [GitHub Issue](../../issues) with:

- Module or composition affected
- Terraform and AWS provider versions
- Expected vs actual behavior
- Minimal reproduction steps

## Proposing Changes

1. Fork the repository
2. Create a feature branch (`feature/my-change` or `fix/my-fix`)
3. Make your changes following the conventions below
4. Run `terraform fmt -recursive`, `terraform validate` and `terraform test`
5. Open a Pull Request with a clear description

## Module Conventions

Every module follows this structure:

```
modules/<scope>/<category>/<name>/
  main.tf           # Resources
  variables.tf      # Inputs (with tier defaults)
  outputs.tf        # Standard outputs: id, arn, name, config
  locals.tf         # Tier resolution logic
  versions.tf       # Provider constraints
  README.md         # Usage by hand, tables by terraform-docs
  tests/            # terraform test, with a mocked provider
```

### Required Variables

All modules must accept:

- `name` (string) — Name prefix for resources
- `environment` (string) — dev, staging, or production
- `tier` (string, optional) — basic, starter, standard, or enterprise
- `tags` (map(string), optional) — Additional tags

### Required Outputs

All modules must expose:

- `id` — Primary resource identifier
- `arn` — Primary resource ARN
- `name` — Resource name

### Code Style

- Terraform >= 1.14.0, AWS Provider >= 6.0
- `terraform fmt` is mandatory
- `terraform validate` must pass
- snake_case for all resources and variables
- Commit messages in English, descriptive (e.g., `feat: Add new-module`, `fix: Correct VPC endpoint routing`)

## Adding a New Module

1. Create the module under the appropriate scope (`global/`, `regional/`, or `cross-region/`)
2. Follow the structure and conventions above
3. Add an entry to `scripts/module-map.json`
4. Add an example under `examples/`
5. Write the README and run `scripts/update-docs.sh`, which fills in the tables

## License

By contributing, you agree that your contributions will be licensed under the [Apache License 2.0](LICENSE).
