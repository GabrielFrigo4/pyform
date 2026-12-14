# 🗺️ Roadmap & Status — PyForm

> **Status:** 🟡 **Em Evolução — 15 pendências abertas**

## 📌 Pendências

### Fase 2: Shaders Procedurais e Funções de Distância (SDFs)

- [ ] Implementação de shader analítico de fragmento para formas procedurais 2D via SDF (círculos, retângulos, anéis).
- [ ] Injeção de `u_resolution` para correção automática de aspect ratio no fragment shader.
- [ ] Antialiasing analítico de borda via `smoothstep`.
- [ ] Suporte a hot-reloading de arquivos GLSL em tempo de execução para prototipagem rápida.

### Fase 3: Uniform Buffer Objects (UBOs) & Álgebra Linear (PyGLM)

- [ ] Implementação de UBO com layout `std140` contendo matrizes de câmera (`u_view`, `u_projection`), tempo e resolução.
- [ ] Criação de módulo de transformação e câmera 2D (`OrthographicCamera`) com PyGLM.
- [ ] Compartilhamento do UBO entre diferentes materiais e shaders.

### Fase 4: Compute Shaders & GPGPU na Prática

- [ ] Alocação de Shader Storage Buffer Object (SSBO) para estado de partículas (posição, velocidade, vida).
- [ ] Shader de computação (`.comp`) para cálculo físico em paralelo na GPU via `GL_ARB_compute_shader`.
- [ ] Renderização direta dos buffers do Compute Shader sem tráfego de volta para a CPU.

### Fase 5: Tooling SPIR-V & Compilação Offline

- [ ] Automação no Makefile para compilação offline de GLSL/HLSL para `.spv` via `glslangValidator` e `glslc`.
- [ ] Suporte no carregador `ShaderProgram` para carregar binários SPIR-V pré-compilados.

### Fase 6: Mini-Game Procedural Didático & Áudio

- [ ] Cena de jogo 2D com entidade controlável pelo jogador via teclado.
- [ ] Geração procedural contínua de obstáculos e detecção analítica de colisão.
- [ ] Encapsulamento de efeitos sonoros com `miniaudio`.
