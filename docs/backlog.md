# Backlog & Ideias

> Ideias, melhorias e features para o futuro da AWS Terraform Library.

---

## Documentacao

- [ ] README para `modules/_common/naming/`
- [ ] README para `modules/_common/tags/`
- [ ] `docs/getting-started.md` — guia rapido para novos usuarios
- [ ] `docs/tier-comparison.md` — comparativo detalhado dos tiers
- [ ] `docs/architecture.md` — diagramas e explicacao da arquitetura

---

## Exemplos

- [ ] Exemplo `standalone-starter` — blueprint standalone-web-app com tier starter
- [ ] Exemplo `standalone-standard` — blueprint standalone-web-app com tier standard
- [ ] Exemplo `multi-account-standard` — blueprint multi-account-foundation
- [ ] Exemplo de data-tier (RDS Aurora + ElastiCache + Secrets Manager)
- [ ] Exemplo de security modules (WAF, KMS, ACM)
- [ ] Exemplo de observability stack (CloudWatch Logs + Alarms + Dashboard)

---

## CI/CD

- [ ] Setup `.github/workflows/` com GitHub Actions
  - [ ] `terraform fmt -check` em PRs
  - [ ] `terraform validate` em PRs
  - [ ] terraform-docs auto-generation
- [ ] Pre-commit hooks (fmt, validate, docs)

---

## Testes

- [ ] Setup Terratest (`tests/`)
  - [ ] Testes unitarios para modulos core (VPC, SG, S3)
  - [ ] Testes de integracao para compositions
  - [ ] Testes E2E para blueprints

---

## Features Futuras

- [ ] EKS (eks-cluster + eks-node-group + eks-addons + IRSA) — escoped out no PRD mas necessario para enterprise Kubernetes
- [ ] Lambda@Edge para CloudFront
- [ ] Step Functions state machine
- [ ] Scripts utilitarios (`scripts/preset_to_tfvars.py`, `scripts/validate_config.py`)

---

## Melhorias Tecnicas

<!-- Refactoring, performance, debito tecnico -->

---

## Feedback de Usuarios

<!-- Sugestoes de quem usar a biblioteca -->

---

## Nice-to-haves

<!-- Coisas legais mas nao prioritarias -->

---

## Arquivo

<!-- Ideias descartadas ou ja implementadas -->
