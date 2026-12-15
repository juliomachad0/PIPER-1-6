# Trabalho 3 (EA-291) — Item 2: Simulação HIL com Piper 1/6 no X-Plane (`HIL/26_2_Trabalho_3_XPlane`)

Esta pasta reúne o modelo Simulink `GuidancePA_HIL_XPlane.slx`, o firmware dedicado do ESP32-S3 para o X-Plane, a interface visual de waypoints e os scripts de plotagem e comparação para simular as **três missões de voo** controlando o **Piper J-3 Cub 1/6 no X-Plane** tanto pelo **PA em MATLAB** quanto pelo **PA embarcado no ESP32-S3 (HIL)**.

---

## Pré-requisitos (X-Plane + Hardware ESP32-S3)

1. **X-Plane:** abra o simulador com a aeronave **Piper 1/6** carregada e o plugin **XPlaneConnect (XPC)** ativo (porta UDP padrão `49009`).
2. **ESP32-S3 (para rodar o Modo 2 — HIL):**
   - Abra [`esp32_pa_piper16_xplane/esp32_pa_piper16_xplane.ino`](esp32_pa_piper16_xplane/esp32_pa_piper16_xplane.ino) na **Arduino IDE** e grave no ESP32-S3 (`115200 baud`, `K_ARI = -0.371598`, `C_PSI = 0.25`, taxa sincronizada automaticamente via `CFG_UPLOAD` para `20 Hz` / `Ts_xplane = 0.05 s`).
   - **Feche o Serial Monitor** antes de simular.
3. **Configurações importantes já salvas em `GuidancePA_HIL_XPlane.slx`:**
   - Solver: `Fixed-step`, **`ode1 (Euler)`**, `Fixed-step size = auto`, **`Simulation Pacing = 1`** (sincronismo próximo de 1:1 com o tempo real do X-Plane);
   - `Stop Time = t3_xplane_262` (atualizado automaticamente pela caixa *Tempo simulacao* da GUI);
   - `Zero-Order Hold (Ts_xplane)` na saída do `Clock` dentro de `Xplane Interface`;
   - Proteção `wrap_e_psi = atan2(sin(e_in), cos(e_in))` na malha de proa do `PA_MATLAB` (para tratar o `wrapToPi` de `ins_read_xplane.m` ao cruzar `±180°`).

---

## Como Executar as Simulações no X-Plane (Passo a Passo)

1. Com o X-Plane aberto, abra na raiz do repositório o script [`inicializar_trabalho_3_XPlane_26_2.m`](../../inicializar_trabalho_3_XPlane_26_2.m) e pressione **Run (F5)**.
   - Ele inicializa a conexão com o X-Plane e o bloco de navegação via `config.m`, aplica os ganhos do Trabalho 2/3 via `preparar_t3_xplane.m` e abre automaticamente a janela **`gui_waypoints_t3_xplane`**.
2. Na janela da GUI:
   - Selecione a missão em **Missao Preset**:
     - **Missão 1 (6 WPs):** percurso em U com altitude (`85–110 m`) e velocidade (`15–17 m/s`) variáveis;
     - **Missão 2 (6 WPs):** percurso em U com altitude (`100 m`) e velocidade (`15 m/s`) constantes;
     - **Missão 3 (4 WPs):** triângulo estendido 3D (`125 m / 16 m/s` → `85 m / 15 m/s` → retorno `100 m`).
     - *(Também é possível clicar no mapa ou editar a tabela para criar qualquer missão personalizada.)*
   - Configure **R_accept** (`80 m`), **R_loiter** (`150 m`), **Tempo simulacao** (`200 s`) e **Porta COM** (`COM9`);
   - Escolha **Modo PA**: `1 - PA Completo MATLAB (X-Plane)` ou `2 - PA Completo HIL ESP32-S3 (X-Plane)` (controla automaticamente `Select_CTRL_T3_XP`);
   - Escolha **Modo Loiter**: `0 - LOS Unwrap + Rate Limiter (±6°/s)` ou `1 - Órbita Circular Campo Vetorial`;
   - Clique em **SIMULAR NO X-PLANE**.
3. Ao finalizar o tempo de simulação:
   - O X-Plane é pausado automaticamente;
   - A trajetória é desenhada no mapa da GUI;
   - `plotar_e_salvar_t3_xplane.m` gera os gráficos 2D/3D e de variáveis de voo e salva `dados_t3_xplane_m<M>_loiter<L>_<PA_matlab|PA_HIL>.mat`.

---

## Como Gerar as Comparações

- **PA MATLAB vs. PA HIL no X-Plane (para a missão e loiter selecionados):**
  Após rodar os modos `1` e `2` para a mesma missão, clique em **COMPARAR MATLAB vs HIL (X-Plane)** na GUI (ou execute `comparar_t3_xplane_manual` no Command Window).
- **Comparação dos Modos de Loiter (Modo 0 vs. Modo 1) no X-Plane:**
  Após salvar `dados_t3_xplane_m3_loiter0_PA_HIL.mat` e `dados_t3_xplane_m3_loiter1_PA_HIL.mat`, execute no Command Window:
  ```matlab
  comparar_t3_xplane_loiter
  ```
  O script gera os gráficos comparativos 2D/3D, imprime a tabela resumo dos últimos `80 s` em órbita e exporta as figuras em 300 dpi para `figuras_t3_xplane/`.
