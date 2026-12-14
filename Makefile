.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: PyForm Graphics Engine & Procedural Forms
# ----------------------------------------------------------------

APP        = pyform
VERSION   != grep '^version = ' pyproject.toml | cut -d '"' -f 2 2> "/dev/null" || echo 0.1.0

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel all help run dev install test format prettier ruff-format lint hooks setup-desktop clean ci

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  PyForm Graphics Engine — Catálogo de Comandos (v%s)\n" "$(VERSION)"; \
	_ui_help_sec "Execução & Desenvolvimento:"; \
	_ui_help_cmd "run"            "Executa o motor gráfico com resolução padrão (960x540)"; \
	_ui_help_cmd "dev"            "Executa em alta resolução para desenvolvimento (1280x720)"; \
	_ui_help_cmd "install"        "Sincroniza dependências via uv ou pip"; \
	_ui_help_sec "Qualidade, Testes & CI:"; \
	_ui_help_cmd "test"           "Executa a suíte de testes unitários defensivos"; \
	_ui_help_cmd "lint"           "Executa análise estática de código com Ruff"; \
	_ui_help_cmd "format"         "Formata Markdown (Prettier) e código Python (Ruff)"; \
	_ui_help_cmd "prettier"       "Formata documentações Markdown com Prettier"; \
	_ui_help_cmd "ruff-format"    "Formata código Python com Ruff (organiza imports)"; \
	_ui_help_cmd "ci"             "Executa pipeline completa de quality gates locais"; \
	_ui_help_sec "Governança & Manutenção:"; \
	_ui_help_cmd "setup-desktop"  "Configura ícone XDG, desktop entry e cursor no sistema"; \
	_ui_help_cmd "hooks"          "Configura e valida os ganchos do Git (.githooks)"; \
	_ui_help_cmd "clean"          "Remove caches temporários, __pycache__ e artefatos"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### RUN & DEVELOPMENT
### ================================
run:
	if command -v uv > "/dev/null" 2>&1; then \
		uv run --no-sync python3 main.py 2> "/dev/null" || python3 main.py; \
	else \
		python3 main.py; \
	fi

dev:
	if command -v uv > "/dev/null" 2>&1; then \
		uv run --no-sync python3 main.py --width 1280 --height 720 2> "/dev/null" || python3 main.py --width 1280 --height 720; \
	else \
		python3 main.py --width 1280 --height 720; \
	fi

install:
	$(UI) step "Sincronizando dependências do PyForm..."
	if [ "$$(uname -s)" = "FreeBSD" ]; then \
		export C_INCLUDE_PATH="/usr/local/include$${C_INCLUDE_PATH:+:$$C_INCLUDE_PATH}"; \
		export CFLAGS="-I/usr/local/include $${CFLAGS:-}"; \
		export LDFLAGS="-L/usr/local/lib $${LDFLAGS:-}"; \
	fi; \
	if command -v uv > "/dev/null" 2>&1; then \
		uv sync; \
	else \
		pip install -e .; \
	fi
	$(UI) ok "Ambiente pronto!"
### ================================
### QUALITY & TESTING
### ================================
test:
	$(UI) step "Executando suíte de testes unitários..."
	if command -v uv > "/dev/null" 2>&1; then \
		uv run --no-sync python3 -m unittest discover tests 2> "/dev/null" || python3 -m unittest discover tests; \
	else \
		python3 -m unittest discover tests; \
	fi
	$(UI) ok "Testes concluídos com sucesso!"
lint:
	$(UI) step "Analisando sintaxe e estilo de código..."
	if command -v ruff > "/dev/null" 2>&1; then \
		ruff check .; \
	elif command -v uv > "/dev/null" 2>&1; then \
		uv run --no-sync ruff check . 2> "/dev/null" || python3 -m compileall -q main.py game tests; \
	else \
		python3 -m compileall -q main.py game tests; \
	fi
	$(UI) ok "Validação estática aprovada!"
format: prettier ruff-format
	$(UI) ok "Formatação concluída!"
prettier:
	$(UI) step "Formatando documentações e configurações com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	fi

ruff-format:
	$(UI) step "Formatando código Python com Ruff..."
	if command -v ruff > "/dev/null" 2>&1; then \
		ruff check --fix --select I . 2> "/dev/null" || true; \
		ruff format . 2> "/dev/null" || true; \
	elif command -v uv > "/dev/null" 2>&1; then \
		uv run --no-sync ruff check --fix --select I . 2> "/dev/null" || true; \
		uv run --no-sync ruff format . 2> "/dev/null" || true; \
	fi

hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "core.hooksPath -> .githooks"

setup-desktop:
	$(UI) step "Configurando integração XDG e ícone do ModernGL..."
	sh .scripts/moderngl.sh
	$(UI) ok "Integração de desktop configurada!"
clean:
	$(UI) step "Limpando artefatos, caches e ambientes virtuais..."
	rm -rf .venv dist build .eggs *.egg-info .coverage htmlcov
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Limpeza concluída!"
ci: test lint
	if [ -f .githooks/pre-commit ]; then \
		sh .githooks/pre-commit; \
	fi
	$(UI) step "PyForm pronto para produção e commits!"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
