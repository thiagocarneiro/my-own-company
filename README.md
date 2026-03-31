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
ANTHROPIC_API_KEY=sk-ant-...   # Para agentes Claude
OPENAI_API_KEY=sk-...          # Para agentes GPT (Planning, Monitoring, Support)
```

### 4. Iniciar o Paperclip

```bash
cd ~/paperclip
pnpm dev
```

Acesse o dashboard em: **http://localhost:3100**

### 5. Configurar a empresa Nutrir

No dashboard do Paperclip, crie a empresa "Nutrir" usando a configuração de referência em `config/nutrir-company.json`. Esta configuração define:

- **5 agentes especializados** com orçamentos e heartbeats
- **5 departamentos** mapeados aos bounded contexts do DDD
- **Hierarquia de reporte** entre agentes
- **Regras de governança** com aprovações obrigatórias

## Arquitetura dos Agentes

| Agente | Modelo | Departamento | Função |
|--------|--------|-------------|--------|
| Registration Agent | GPT-4o | Onboarding | Cadastro multicanal + verificação OTP |
| Anamnesis Agent | GPT-4o | Clinical Assessment | Entrevista nutricional com Event Sourcing |
| Planning Agent | GPT-4o-mini | Nutritional Planning | Pipeline híbrido de geração de planos |
| Monitoring Agent | GPT-4o-mini | Patient Care | Check-ins diários + ajustes proativos |
| Support Agent | GPT-3.5-turbo | Support | FAQ, receitas e suporte geral |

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
