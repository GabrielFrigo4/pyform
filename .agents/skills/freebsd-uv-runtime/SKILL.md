---
name: freebsd-uv-runtime
description: >-
    Runbook cognitivo para resolução de dependências e runtime antifrágil com uv no FreeBSD,
    cobrindo pacotes C/C++ sem wheels no PyPI, integração com pkg, flags de compilação e system-site-packages.
---

# 🐡 FreeBSD & uv Antifragile Runtime

Este runbook orienta a configuração, resolução de dependências e execução determinística de projetos Python com aceleração gráfica (ModernGL, GLFW, PyGLM) no FreeBSD utilizando `uv`.

---

## 🧭 O Desafio dos Pacotes Python no FreeBSD

No ecossistema Python padrão, a maioria dos pacotes no PyPI distribui binários pré-compilados (_wheels_) apenas para outros sistemas. No FreeBSD:

1. **Ausência de Wheels no PyPI:** Pacotes com extensões em C/C++ (`moderngl`, `glcontext`, `pyglm`, `cffi`, `ruff`) não possuem _wheels_ binárias no PyPI para arquitetura FreeBSD.
2. **Falha de Compilação dos Sources (sdist):** Ao compilar a partir do código-fonte bruto (`.tar.gz`), a compilação falha porque:
    - Cabeçalhos e bibliotecas do sistema no FreeBSD residem sob `/usr/local/include` e `/usr/local/lib`, enquanto o compilador busca por padrão em `/usr/include`.
    - Cabeçalhos de X11 (`X11/Xlib.h`) e Mesa OpenGL exigem flags explícitas.
    - Ferramentas como `ruff` ou `maturin` acionam o compilador Rust quando falta binário nativo.

---

## 🛡️ A Solução Canônica: `pkg` + `uv --system-site-packages`

Utilize os binários nativos empacotados pelo projeto FreeBSD Ports/Packages de acordo com a versão ativa do Python:

### 1. Instalar Dependências Nativas via `pkg`

```sh
PY="py$(python3 -c 'import sys; print(f"{sys.version_info.major}{sys.version_info.minor}")')"
sudo pkg install -y \
    libglvnd \
    mesa-libs \
    ruff \
    "${PY}-glfw" \
    "${PY}-moderngl" \
    "${PY}-numpy" \
    "${PY}-pyglm" \
    "${PY}-pillow"
```

### 2. Configurar o Virtualenv com Acesso ao Sistema

```sh
uv venv --system-site-packages .venv
```

Isso grava `include-system-site-packages = true` em `.venv/pyvenv.cfg`, permitindo acesso direto aos binários C nativos do FreeBSD.

### 3. Execução sem Sincronização Destrutiva

Evite que o `uv` tente sobrescrever o ambiente ou compilar fontes do PyPI a cada execução:

```sh
uv run --no-sync python3 main.py
```

---

## 🔧 Compilação Manual de Fontes C/C++ (Quando Necessário)

Se um pacote não estiver disponível no catálogo do `pkg` e exigir compilação via `sdist`, informe explicitamente os prefixos do FreeBSD:

```sh
CFLAGS="-I/usr/local/include" \
LDFLAGS="-L/usr/local/lib" \
CPATH="/usr/local/include" \
LIBRARY_PATH="/usr/local/lib" \
uv pip install --no-binary :all: <nome_do_pacote>
```
