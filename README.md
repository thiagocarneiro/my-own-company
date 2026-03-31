# Nutrir — Paperclip Orchestrator

Plataforma de nutrição personalizada orquestrada pelo [Paperclip](https://github.com/paperclipai/paperclip), operando como tenant especializado do ecossistema WiseOS.

## Pré-requisitos

- Ubuntu 20.04+ (ou derivado)
- Docker e Docker Compose
- Git

## Setup Rápido

### 1. Subir serviços de infraestrutura

```bash
docker compose -f docker-compose.services.yml up -d
```

Isso inicia: PostgreSQL (pgvector), Redis, Kafka, RabbitMQ e MinIO.

### 2. Instalar e configurar o Paperclip

```bash
./scripts/setup-paperclip.sh
```

O script instala automaticamente:
- Node.js 20+ (via nvm)
- pnpm 9.15+
- Paperclip (clone + build)

### 3. Configurar API keys

Edite o `.env` criado em `~/paperclip/.env`:

```bash
ANTHROPIC_API_KEY=sk-ant-...   # Para agentes Claude (CEO, CTO, CPO)
OPENAI_API_KEY=sk-...          # Para agentes GPT (CMO, CFO, COO, DevOps, Content, CS)
```

### 4. Iniciar o Paperclip

```bash
cd ~/paperclip
pnpm dev
```

Acesse o dashboard em: **http://localhost:3100**

### 5. Configurar a empresa Nutrir

No dashboard do Paperclip, crie a empresa "Nutrir" usando a configuração de referência em `config/nutrir-company.json`. Esta configuração define:

- **9 agentes de gestão empresarial** (C-suite + operacionais)
- **6 departamentos** corporativos
- **Hierarquia de reporte** com CEO no topo
- **Regras de governança** com aprovações obrigatórias
- **Estratégia de modelos** otimizada por custo/capacidade

## Agentes de Gestão Empresarial

### C-Suite (reasoning — claude-haiku-4-5-20251001)

| Agente | Departamento | Função |
|--------|-------------|--------|
| CEO Agent | Executive | Visão estratégica, OKRs, alinhamento entre departamentos |
| CTO Agent | Technology | Arquitetura, code reviews, CI/CD, segurança, SLAs |
| CPO Agent | Product | Roadmap, discovery, métricas de produto, user stories |

### Gestores (standard — gpt-5-mini)

| Agente | Departamento | Função |
|--------|-------------|--------|
| CMO Agent | Marketing | Aquisição, campanhas, SEO, growth hacking |
| CFO Agent | Finance | Budget, unit economics, pricing, projeções |
| COO Agent | Operations | Processos, SLAs de atendimento, eficiência operacional |

### Operacionais (lightweight — gpt-5-nano)

| Agente | Departamento | Função |
|--------|-------------|--------|
| DevOps Engineer Agent | Technology | Deploys, monitoramento, containers, CI/CD |
| Content Writer Agent | Marketing | Blog, redes sociais, newsletters, SEO |
| Customer Success Agent | Operations | Suporte, NPS, churn, retenção |

## Serviços de Infraestrutura

| Serviço | Porta | Função |
|---------|-------|--------|
| PostgreSQL + pgvector | 5432 | Banco principal + similarity search |
| Redis | 6379 | Cache, sessões, rate limiting |
| Kafka | 9092 | Event streaming entre agentes |
| RabbitMQ | 5672 / 15672 | Task queues (Celery) |
| MinIO | 9000 / 9001 | Object storage (S3-compatible) |
| Paperclip | 3100 | Dashboard de orquestração |

## Comandos Úteis

```bash
# Paperclip
cd ~/paperclip && pnpm dev           # Iniciar
cd ~/paperclip && pnpm dev:stop      # Parar
cd ~/paperclip && pnpm paperclipai doctor  # Diagnóstico

# Infraestrutura
docker compose -f docker-compose.services.yml up -d     # Subir serviços
docker compose -f docker-compose.services.yml down       # Parar serviços
docker compose -f docker-compose.services.yml logs -f    # Ver logs

# Health checks
curl http://localhost:3100/api/health    # Paperclip
curl http://localhost:9001               # MinIO Console
```

## Estrutura do Projeto

```
my-own-company/
├── config/
│   └── nutrir-company.json        # Configuração da empresa e agentes
├── scripts/
│   ├── setup-paperclip.sh         # Script de instalação do Paperclip
│   └── init-db.sql                # Inicialização do PostgreSQL
├── docker-compose.services.yml    # Serviços de infraestrutura
└── README.md
```
