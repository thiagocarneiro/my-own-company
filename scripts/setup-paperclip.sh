#!/usr/bin/env bash
# =============================================================================
# Nutrir — Paperclip Orchestrator Setup Script
# Plataforma de orquestração multi-agent para o ecossistema Nutrir/WiseOS
# Target: Linux Ubuntu
# =============================================================================
set -euo pipefail

PAPERCLIP_DIR="${PAPERCLIP_DIR:-$HOME/paperclip}"
PAPERCLIP_PORT="${PAPERCLIP_PORT:-3100}"
NODE_VERSION="20"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; }

# -----------------------------------------------------------------------------
# 1. System dependencies
# -----------------------------------------------------------------------------
install_system_deps() {
    log_info "Instalando dependências do sistema..."
    sudo apt-get update -qq
    sudo apt-get install -y -qq \
        curl \
        git \
        build-essential \
        ca-certificates \
        gnupg \
        lsb-release \
        > /dev/null 2>&1
    log_success "Dependências do sistema instaladas."
}

# -----------------------------------------------------------------------------
# 2. Node.js via nvm
# -----------------------------------------------------------------------------
install_node() {
    if command -v node &> /dev/null; then
        local current_version
        current_version=$(node -v | sed 's/v//' | cut -d. -f1)
        if [ "$current_version" -ge "$NODE_VERSION" ]; then
            log_success "Node.js $(node -v) já instalado (>= v${NODE_VERSION})."
            return
        fi
    fi

    log_info "Instalando Node.js v${NODE_VERSION} via nvm..."

    if [ ! -d "$HOME/.nvm" ]; then
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    fi

    export NVM_DIR="$HOME/.nvm"
    # shellcheck source=/dev/null
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    nvm install "$NODE_VERSION"
    nvm use "$NODE_VERSION"
    nvm alias default "$NODE_VERSION"

    log_success "Node.js $(node -v) instalado."
}

# -----------------------------------------------------------------------------
# 3. pnpm
# -----------------------------------------------------------------------------
install_pnpm() {
    if command -v pnpm &> /dev/null; then
        log_success "pnpm $(pnpm -v) já instalado."
        return
    fi

    log_info "Instalando pnpm..."
    npm install -g pnpm
    log_success "pnpm $(pnpm -v) instalado."
}

# -----------------------------------------------------------------------------
# 4. Clone and build Paperclip
# -----------------------------------------------------------------------------
setup_paperclip() {
    if [ -d "$PAPERCLIP_DIR" ] && [ -f "$PAPERCLIP_DIR/package.json" ]; then
        log_warn "Paperclip já existe em $PAPERCLIP_DIR. Atualizando..."
        cd "$PAPERCLIP_DIR"
        git pull origin main || git pull origin master || true
    else
        log_info "Clonando Paperclip em $PAPERCLIP_DIR..."
        git clone https://github.com/paperclipai/paperclip.git "$PAPERCLIP_DIR"
        cd "$PAPERCLIP_DIR"
    fi

    log_info "Instalando dependências do Paperclip..."
    pnpm install

    log_info "Executando migrations do banco de dados..."
    pnpm db:migrate || log_warn "Migration falhou — será executada no primeiro start."

    log_success "Paperclip configurado em $PAPERCLIP_DIR"
}

# -----------------------------------------------------------------------------
# 5. Create .env with defaults
# -----------------------------------------------------------------------------
create_env() {
    local env_file="$PAPERCLIP_DIR/.env"

    if [ -f "$env_file" ]; then
        log_warn ".env já existe. Pulando criação."
        return
    fi

    log_info "Criando .env com configurações padrão..."
    cat > "$env_file" << 'ENVEOF'
# =============================================================================
# Paperclip — Configuração para Nutrir
# =============================================================================

# Server
PORT=3100
NODE_ENV=development

# Anthropic (agentes Claude)
# ANTHROPIC_API_KEY=sk-ant-...

# OpenAI (agentes GPT — Planning, Monitoring, Support)
# OPENAI_API_KEY=sk-...

# Database (embedded por padrão — descomente para PostgreSQL externo)
# DATABASE_URL=postgresql://nutrir:nutrir_secret@localhost:5432/nutrir_paperclip

# Secrets
# PAPERCLIP_SECRETS_STRICT_MODE=true
ENVEOF

    log_success ".env criado em $env_file"
    log_warn "Configure suas API keys no .env antes de iniciar!"
}

# -----------------------------------------------------------------------------
# 6. Verify installation
# -----------------------------------------------------------------------------
verify_installation() {
    log_info "Verificando instalação..."

    echo ""
    echo "============================================="
    echo "  Paperclip — Setup Completo"
    echo "============================================="
    echo ""
    echo "  Diretório:  $PAPERCLIP_DIR"
    echo "  Node.js:    $(node -v)"
    echo "  pnpm:       $(pnpm -v)"
    echo "  Porta:      $PAPERCLIP_PORT"
    echo ""
    echo "  Próximos passos:"
    echo "  1. Configure as API keys em $PAPERCLIP_DIR/.env"
    echo "  2. Inicie o Paperclip:"
    echo "     cd $PAPERCLIP_DIR && pnpm dev"
    echo "  3. Acesse o dashboard: http://localhost:$PAPERCLIP_PORT"
    echo "  4. Configure a empresa Nutrir no dashboard"
    echo ""
    echo "  Comandos úteis:"
    echo "    pnpm dev          — Iniciar em modo desenvolvimento"
    echo "    pnpm build        — Build para produção"
    echo "    pnpm test:run     — Executar testes"
    echo "    pnpm dev:stop     — Parar instância"
    echo "============================================="
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------
main() {
    echo ""
    echo "==========================================="
    echo "  Nutrir — Setup do Paperclip Orchestrator"
    echo "==========================================="
    echo ""

    install_system_deps
    install_node
    install_pnpm
    setup_paperclip
    create_env
    verify_installation
}

main "$@"
