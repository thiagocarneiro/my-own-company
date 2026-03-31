# Nutrir — Empresa Autônoma via Paperclip + OpenClaw + MCP

Plataforma de nutrição personalizada operada por agentes de IA. [Paperclip](https://github.com/paperclipai/paperclip) é a empresa (C-suite), [OpenClaw](https://github.com/openclaw/openclaw) são os funcionários, MCP servers são as ferramentas.

## Arquitetura de 3 Camadas

```
┌─────────────────────────────────────────────────────────────┐
│              PAPERCLIP (a empresa — C-suite)                  │
│  CEO · CTO · CPO · CMO · CFO · COO · DevOps                 │
│  Goals · Budgets · Governance · Tickets · Audit              │
│                                                               │
│  ┌─── Marketing (CMO gerencia) ────────────────────────────┐ │
│  │  OpenClaw: Campaign Manager (Meta Ads, TikTok, Clarity) │ │
│  │  OpenClaw: Creative Director (HeyGen, Creatify, Remotion)│ │
│  │  OpenClaw: SEO Analyst (SEMrush, GSC)                   │ │
│  │  OpenClaw: Analytics & Nurture (GA4, PostHog, Resend)   │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                               │
│  ┌─── Product (CPO + CTO) ─────────────────────────────────┐ │
│  │  Claude Code: Feature Dev · Bug Triage                   │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                               │
│  ┌─── Customer Success (COO gerencia) ─────────────────────┐ │
│  │  OpenClaw: Onboarding + Support (Resend, PostHog, CRM)  │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                               │
│  Twenty CRM ←── single source of truth ──→ todos leem/escrevem│
└─────────────────────────────────────────────────────────────┘
```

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
OPENAI_API_KEY=sk-...          # Para agentes GPT (CMO, CFO, COO, DevOps + OpenClaw fleet)
```

### 4. Iniciar o Paperclip

```bash
cd ~/paperclip
pnpm dev
```

Acesse o dashboard em: **http://localhost:3100**

### 5. Configurar a empresa Nutrir

No dashboard do Paperclip, crie a empresa "Nutrir" usando `config/nutrir-company.json`. A configuração define:

- **7 agentes de gestão empresarial** (C-suite + DevOps)
- **6 departamentos** corporativos
- **Fleet OpenClaw** gerenciado pelo CMO (4 agentes especializados via MCP)
- **Go To Market** em 6 fases (validação → oferta → LP → automação → lançamento → otimização)
- **Governance** com cadeia de aprovação por tipo de decisão

## Agentes Paperclip (Gestão Empresarial)

### C-Suite — Reasoning (claude-haiku-4-5-20251001)

| Agente | Departamento | Função |
|--------|-------------|--------|
| **CEO** | Executive | Visão estratégica, Go To Market, OKRs, alinhamento |
| **CTO** | Technology | Arquitetura, segurança, SLAs, tech debt, deploys |
| **CPO** | Product | Roadmap, discovery, PostHog, feature flags, A/B tests |

### Gestores — Standard (gpt-5-mini)

| Agente | Departamento | Função |
|--------|-------------|--------|
| **CMO** | Marketing | Gerencia fleet OpenClaw (Vibe Marketing), CAC/LTV/ROAS |
| **CFO** | Finance | Unit economics, pricing, burn rate, budget por agente |
| **COO** | Customer Success | Health score, churn prevention, NPS, referral |

### Operacional — Lightweight (gpt-5-nano)

| Agente | Departamento | Função |
|--------|-------------|--------|
| **DevOps** | Technology | Monitoramento 24/7, deploys, containers, alertas |

## Fleet OpenClaw (Gerenciado pelo CMO)

| Agente OpenClaw | MCP Servers | Função |
|-----------------|-------------|--------|
| Campaign Manager | Meta Ads, TikTok Ads, Clarity | Criar/pausar/otimizar campanhas, DCO/ACO |
| Creative Director | HeyGen, Creatify, Remotion Lambda | UGC com avatares IA, composição de ads |
| SEO Analyst | SEMrush (77 tools), GSC | Keywords, competitor analysis, quick wins, GEO |
| Analytics & Nurture | GA4, PostHog, Resend, Twenty CRM | Funis, email sequences, abandoned checkout |

## Go To Market (6 Fases)

| Fase | Semanas | Owner | Foco |
|------|---------|-------|------|
| 1. Validação | 1-4 | CEO + CPO | Mom Test, linguagem do mercado |
| 2. Oferta | 5-6 | CPO + CFO | Grand Slam Offer (Hormozi), pricing |
| 3. LP + Checkout | 7-8 | CTO + CPO | Next.js, quiz, MP/Woovi, GA4, Clarity |
| 4. Automação | 9 | CMO + CTO | OpenClaw fleet, MCP servers, CRM, blog |
| 5. Lançamento | 10-11 | CMO + COO | TikTok → Meta Ads, UGC pipeline, nurture |
| 6. Otimização | 12+ | All | Full-funnel, OUTCOME_SALES, SEO, referral |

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
│   └── nutrir-company.json        # Empresa + agentes + GTM + governance
├── scripts/
│   ├── setup-paperclip.sh         # Instalação do Paperclip
│   └── init-db.sql                # Schema PostgreSQL (event store + pgvector)
├── docker-compose.services.yml    # Infraestrutura (PG, Redis, Kafka, RabbitMQ, MinIO)
├── .env.example                   # Template de variáveis de ambiente
└── README.md
```
