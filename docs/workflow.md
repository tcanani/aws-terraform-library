# Development and Release Workflow

How a change goes from a branch to a published version.

```
branch → pull request → merge to main → tags → HCP Terraform private registry
          (checks)                      (one per changed module)
```

Everything can also be used straight from GitHub, without the registry. See [Getting Started](getting-started.md).

## 1. Develop

Compositions and blueprints call the modules by relative path, so a change to a module can be tested with everything that uses it, before publishing:

```bash
cd compositions/network-stack
terraform init -backend=false
terraform validate
terraform test # uses a mocked provider: no AWS account needed
```

Before opening the pull request:

```bash
terraform fmt -recursive
scripts/update-docs.sh # after changing a variable or an output
```

## 2. Pull request

`.github/workflows/validate-pr.yml` runs:

| Check | What it does |
|-------|--------------|
| Terraform Format | `terraform fmt -check` on the whole repository |
| Terraform Validate | `validate` and `test` in each changed module |
| Validate consumers | `validate` in the compositions, blueprints and examples, which may use what changed |

The tests plan and apply against a mocked provider. They catch wrong arguments and broken logic, but not what only AWS can refuse. The [Terratest suite](../tests/) covers that for ten modules, by hand, on a test account.

## 3. Merge

`.github/workflows/ci.yml` runs on `main`. It repeats the checks and publishes the modules, compositions and blueprints whose files changed. Direct pushes to `main` are reverted.

**Version.** Each one has its own version, and the merge commit decides the bump for all that changed in it:

| Commit message | Bump |
|----------------|------|
| Contains `BREAKING CHANGE` | Major |
| Has a line starting with `feat` | Minor |
| Anything else | Patch |

**Steps:**

1. Register in HCP Terraform any module that is not there yet
2. Tag the changed modules, such as `module-vpc-v1.2.0`, on the merge commit
3. Convert the relative paths of compositions and blueprints to registry addresses, commit the result to the `registry-releases` branch and tag it
4. Push the tags one by one, because the registry needs one webhook per tag
5. Ask the registry for the status of each version, and fail if one was not published

`scripts/module-map.json` lists every module with its path and tag prefix. `scripts/swap-sources.py` does the conversion of step 3.

## Adding a module

Follow [CONTRIBUTING.md](../CONTRIBUTING.md) and add an entry to `scripts/module-map.json`:

```json
"module-example": { "path": "modules/regional/compute/example", "tag_prefix": "module-example-" }
```

The first merge registers and publishes it.

## Repository secrets

| Secret | Used for |
|--------|----------|
| `HCP_TF_TOKEN` | Registry API |
| `TF_OAUTH_TOKEN_ID` | Connection between HCP Terraform and GitHub |
| `PAT_REGISTRY_PUBLISH` | Pushing tags in a way that triggers the webhooks |
