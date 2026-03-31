-- =============================================================================
-- Nutrir — Inicialização do PostgreSQL
-- Cria extensões e schemas necessários para o ecossistema
-- =============================================================================

-- pgvector para similarity search (template matching de planos nutricionais)
CREATE EXTENSION IF NOT EXISTS vector;

-- UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Schemas por bounded context
CREATE SCHEMA IF NOT EXISTS user_management;
CREATE SCHEMA IF NOT EXISTS clinical_assessment;
CREATE SCHEMA IF NOT EXISTS nutritional_planning;
CREATE SCHEMA IF NOT EXISTS knowledge_base;
CREATE SCHEMA IF NOT EXISTS monitoring;

-- Event store para Event Sourcing
CREATE TABLE IF NOT EXISTS public.event_store (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    aggregate_id UUID NOT NULL,
    aggregate_type VARCHAR(100) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    event_data JSONB NOT NULL,
    metadata JSONB DEFAULT '{}',
    version INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(aggregate_id, version)
);

CREATE INDEX IF NOT EXISTS idx_event_store_aggregate
    ON public.event_store(aggregate_id, version);

CREATE INDEX IF NOT EXISTS idx_event_store_type
    ON public.event_store(event_type, created_at);

-- Tabela de templates nutricionais com suporte a embeddings
CREATE TABLE IF NOT EXISTS knowledge_base.nutritional_templates (
    id VARCHAR(10) PRIMARY KEY,  -- CP_001 a CP_011
    name VARCHAR(255) NOT NULL,
    description TEXT,
    health_conditions JSONB DEFAULT '[]',
    caloric_range JSONB,  -- {"min": 1200, "max": 2500}
    dietary_restrictions JSONB DEFAULT '[]',
    goals JSONB DEFAULT '[]',
    meal_plan JSONB NOT NULL,
    embedding vector(1536),  -- pgvector para similarity search
    validated_by VARCHAR(255) DEFAULT 'nutricionista',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_templates_embedding
    ON knowledge_base.nutritional_templates
    USING ivfflat (embedding vector_cosine_ops);
