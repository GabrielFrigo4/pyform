---
name: pyform-graphics-engine
description: >-
    Runbook cognitivo para o motor gráfico PyForm em Python moderno, ModernGL e OpenGL 4.2+,
    cobrindo shaders GLSL 4.20+, UBOs std140, FBOs, render loops 60/120 FPS, PyGLM, NumPy e POO didática.
---

# 🎮 PyForm Graphics Engine & Shaders

Diretrizes de engenharia, pipeline programável e arquitetura didática do motor gráfico PyForm em Python moderno, equilibrando POO clássica e baixa abstração gráfica.

---

## 🐍 Stack Tecnológica

1. **ModernGL (OpenGL 4.2+ Core Profile):** API direta sobre `ctx.buffer()` (VBO), `ctx.vertex_array()` (VAO), `ctx.program()` (Shaders), `ctx.framebuffer()` (FBO) e `ctx.clear()`, sem chamadas legadas (`glBegin`/`glEnd`), exigindo descarte explícito via `.release()`.
2. **GLFW:** Janela em Core Profile 4.2 (`CONTEXT_VERSION_MAJOR 4`, `CONTEXT_VERSION_MINOR 2`, `OPENGL_CORE_PROFILE`) e callbacks não-bloqueantes (`_on_resize`, `_on_key`) via `glfw.set_window_user_pointer()`.
3. **PyGLM & NumPy:** Álgebra linear (`vec2`–`vec4`, `mat4`, `translate`, `rotate`, `scale`, `ortho`, `perspective`) aliada a buffers contíguos intercalados com `dtype="f4"` (`vertices.tobytes()`).
4. **miniaudio:** Áudio nativo em C desacoplado da thread de renderização.

---

## 🌌 Pipeline de Shaders (`GLSL 4.20+`)

```text
[VBO / Atributos] -> Vertex Shader -> Rasterizador -> Fragment Shader (SDF / Pós) -> [Framebuffer]
                                                              ^
                                                     Compute Shader (SSBO / GPGPU)
```

- **Vertex Shader (`.vert`):** Converte vértices de _object space_ para _clip space_ (`gl_Position`) e repassa atributos interpolados (_varyings_).
- **Fragment Shader (`.frag`):** Calcula `out vec4 frag_color`, usando **SDFs** com antialiasing analítico via `smoothstep()` sobre _quads_ (sem malhas densas) e pós-processamento (vinheta, bloom, aberração cromática, sombras 2D).
- **Compute Shader (`.comp` / `GL_ARB_compute_shader`):** Grupos paralelos (`layout(local_size_x = 16, local_size_y = 16) in;`) operando sobre **SSBOs** ou `image2D` para partículas massivas (100k+), autômatos e fluidos.

---

## 📦 UBOs, Alinhamento `std140` & Framebuffers (FBOs)

1. **Bloco Global (`std140`):**

    ```glsl
    #version 420 core
    layout(std140, binding = 0) uniform GlobalFrameData {
        mat4  u_view;
        mat4  u_projection;
        vec2  u_resolution;
        float u_time;
    };
    ```

    Regras: escalar `4B`, `vec2` `8B`, `vec3`/`vec4` `16B`, `mat4` `64B` (nunca preceda um `vec3` por `float` sem considerar os 12 bytes de padding). Aloque `ubo = ctx.buffer(reserve=144)` (`64 + 64 + 8 + 4` arredondado a múltiplo de 16) e vincule com `ubo.bind_to_uniform_block(binding=0)`.

2. **Render Off-Screen (FBO):** Vincule `color_texture = ctx.texture((view_w, view_h), components=4)` e `depth_texture = ctx.depth_texture((view_w, view_h))` em `ctx.framebuffer(...)`. Redirecione com `fbo.use()` → `fbo.clear(0.05, 0.05, 0.08, 1.0)` → cena; restaure `ctx.screen.use()` → `color_texture.use(location=0)` → _screen quad_ de pós-processamento.

---

## ⏱️ Render Loop (60/120 FPS) & Temporização

Ative V-Sync (`glfw.swap_interval(1)`), limite picos de pausa via `dt_limit = 0.1` e adote passo fixo de física com acumulador (`fixed_dt = 1.0 / 60.0`) para determinismo em 60/120/144 Hz:

```python
last_time = glfw.get_time()
while not glfw.window_should_close(window):
    now = glfw.get_time()
    dt = min(now - last_time, 0.1)
    last_time = now
    glfw.poll_events()
    scene.update(dt)
    fbo.use()
    scene.render()
    ctx.screen.use()
    post_quad.render()
    glfw.swap_buffers(window)
```

---

## 🏛️ POO Didática & Construção Incremental

1. **Responsabilidade Única & Baixa Abstração:** `Window` (janela/eventos), `Engine` (`delta_time`/loop), `Mesh` (VBO/VAO), `ShaderProgram` (compilação/uniforms) e protocolo `Scene` (`update(dt)`, `render()`, `release()`). Nunca oculte alocações de buffer, envio de uniforms ou `vao.render()`.
2. **Construção Passo a Passo (Sem _One-Shot Dumping_):** O processo é o objetivo pedagógico. Construa, explique e valide cada vértice, shader, uniform, matriz e colisão incrementalmente em conjunto.
