# Handoff — WordPress HA Example + Assessment Concertação Amazônia

**Data:** 2026-03-09
**Prioridade:** WP example primeiro, Concertação depois

---

## Track A: Exemplo WordPress HA

### Objectivo

Criar `examples/wordpress-ha` demonstrando deploy de WordPress na AWS usando módulos da lib. Dois tiers para mostrar progressão de complexidade.

### Tier Starter

**Módulos:** `vpc`, `security-group`, `ec2-asg` (single instance, min=max=1), `rds-instance` (MySQL single-AZ), `alb`, `target-group`

Inclui:
- WordPress instalado via user_data (WP-CLI)
- RDS MySQL para database
- ALB para HTTPS termination
- Security groups restritivos

### Tier Standard

**Módulos adicionais:** `efs`, `cdn` (CloudFront), `waf`, `backup-plan`, `acm`

Inclui:
- ASG com min=2, max=4 para HA
- EFS para shared media/uploads entre instâncias
- CloudFront para cache estático
- WAF para protecção
- RDS Multi-AZ para failover
- Backup automatizado
- ACM para certificado SSL

### Estrutura

```
examples/wordpress-ha/
├── starter/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── README.md
├── standard/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── README.md
└── README.md (overview com diagrama)
```

### Notas de implementação

- User data script deve instalar WordPress automaticamente (WP-CLI + `wp-config.php` gerado)
- RDS endpoint e EFS mount passados via Terraform outputs → user_data template
- CloudFront origin = ALB DNS name
- WAF pode usar as regras padrão do módulo `waf` da lib (rate limiting + managed rules)
- Referência: exemplos existentes `standalone-starter` e `standalone-standard` como base

---

## Track B: Assessment Concertação Amazônia

### Objectivo

Analisar a infra AWS actual de produção do cliente Concertação Amazônia (Bureau-IT) e propor:
1. Gestão da infra actual via Terraform (import + módulos da lib)
2. Roadmap de evolução (HA, scaling, backup, monitoring)

### Passos

1. **Discovery:** Levantar recursos actuais (EC2, RDS, S3, CloudFront, Route53, etc.)
   - Ferramentas: AWS CLI (`aws resourcegroupstaggingapi get-resources`), Console
   - Thiago precisa fornecer acesso ou export da infra actual
2. **Mapping:** Mapear recursos existentes para módulos da lib
3. **Import plan:** Plano de `terraform import` para cada recurso
4. **Evolution roadmap:** Proposta de melhorias:
   - EC2 standalone → ASG (auto-scaling, self-healing)
   - Backup automatizado (módulo `backup-plan`)
   - WAF para protecção
   - Monitoring (CloudWatch alarms, módulo `observability`)
   - Multi-AZ para RDS (se aplicável)
5. **Documentação:** Assessment report

### Pré-requisitos

- Acesso à conta AWS do cliente (read-only suficiente para discovery)
- Lista de serviços/domínios em uso
- Informação sobre budget constraints

### Output esperado

- `docs/assessment-concertacao.md` — relatório completo
- Terraform config proposto usando módulos da lib
- Roadmap de evolução com estimativa de custo
