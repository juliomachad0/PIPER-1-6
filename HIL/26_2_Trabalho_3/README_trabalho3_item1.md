# Trabalho 3 (EA-291) — Item 1: Piloto Automático Completo Embarcado (ESP32-S3), ARI e Estudo de Loiter (`HIL/26_2_Trabalho_3`)

Esta pasta reúne o firmware embarcado, o modelo Simulink `item1_HIl_with_guidance_embedded.slx` (planta não linear 6-DOF do Piper J-3 Cub 1/6), a interface gráfica de waypoints e os scripts de validação comparativa (**PA Completo MATLAB** vs. **PA Completo HIL no ESP32-S3**) para os dois modos de *loiter* no último waypoint.

---

## Pré-requisitos de Hardware (para rodar o Modo 2 — HIL ESP32-S3)

1. Conecte o **ESP32-S3** (ou Arduino compatível) via USB e verifique a porta COM no Gerenciador de Dispositivos (ex.: `COM9`).
2. Abra [`esp32_pa_piper16/esp32_pa_piper16.ino`](esp32_pa_piper16/esp32_pa_piper16.ino) na **Arduino IDE**, compile e faça o upload para a placa (`115200 baud`, `50 Hz`, `K_ARI = -0.371598`, `C_PSI = 0.15`).
3. **Feche o Serial Monitor** da Arduino IDE antes de iniciar a simulação no MATLAB.
4. *(Importante)* Nenhum waypoint é fixado no firmware: os waypoints (`WPs`) e a configuração (`R_accept`, `loiter_mode`, `R_loiter`, `Ts`) são enviados automaticamente pela Serial no início de cada simulação via pacotes `WP_UPLOAD (0xBB 0x66)` e `CFG_UPLOAD (0xCC 0x77)`.

---

## Opção 1 — Interface Visual Interativa (`gui_waypoints_t3_item1`) *(Recomendada)*

1. Na raiz do repositório, abra [`inicializar_trabalho_3_26_2.m`](../../inicializar_trabalho_3_26_2.m) e mantenha ativa a **Opção A**:
   ```matlab
   HIL_MCUport             = 'COM9';
   seletor_controle_mnl_t3 = 1;       % Pode trocar direto na janela da GUI (1=MATLAB | 2=HIL)
   missao_t3               = 1;
   loiter_mode_t3          = 1;
   preparar_t3_item1;
   gui_waypoints_t3_item1;
   ```
2. Pressione **Run (F5)**.
3. Na janela aberta:
   - Escolha um preset em **Missao Preset** (`Conjunto 1 - 6 WPs Alt/Vel variáveis`, `Conjunto 2 - 6 WPs Alt/Vel constantes` ou `Missão 3 - Triângulo 3D`), ou clique no mapa / edite a tabela para definir sua própria rota;
   - Ajuste **R_accept** (`80 m`), **R_loiter** (`150 m`), **Tempo simulacao** (`260 s`) e **Porta COM** (`COM9`);
   - Selecione **Modo PA**: `1 - PA Completo MATLAB` ou `2 - PA Completo HIL ESP32-S3`;
   - Selecione **Modo Loiter**: `0 - LOS Unwrap + Rate Limiter (±6°/s)` ou `1 - Órbita Circular Campo Vetorial`;
   - Clique em **SIMULAR (T3 ITEM 1)**.
4. Ao terminar, a trajetória é sobreposta no mapa da GUI, os gráficos completos são gerados e os dados são salvos automaticamente em `dados_t3_item1_m<M>_loiter<L>_<PA_matlab|PA_HIL>.mat`.
5. Após simular os **dois modos de PA (`1` e `2`)** para a mesma missão e modo de loiter, clique em **COMPARAR MATLAB vs HIL (Salvos)** para gerar os gráficos comparativos e a tabela de erros Máximo/RMS.

---

## Opção 2 — Execução Manual por Script

1. Em `inicializar_trabalho_3_26_2.m`, descomente a **Opção B** (`preparar_t3_item1;` sem GUI) com o modo desejado (`1` ou `2`) e pressione **F5**.
2. Rode `HIL/26_2_Trabalho_3/item1_HIl_with_guidance_embedded.slx` no Simulink (`Stop Time = 260`).
3. No Command Window, execute:
   ```matlab
   plotar_e_salvar_t3_item1
   ```
4. Repita trocando `seletor_controle_mnl_t3` entre `1` e `2` e depois execute:
   ```matlab
   comparar_t3_item1_manual
   ```

---

## Opção 3 — Fluxos Automáticos (Relatório e Estudo de Loiter Item 1.2)

- **Comparação automática PA MATLAB vs. PA HIL + exportação 300 dpi:**
  Descomente `t3_item1_preparar_rodar_comparar_salvar;` em `inicializar_trabalho_3_26_2.m` e pressione **F5** (exporta figuras para `figuras_t3_item1/`).
- **Comparação direta Modo 0 vs. Modo 1 em órbita prolongada (`280 s`):**
  Descomente `comparar_t3_item1_2_loiter;` em `inicializar_trabalho_3_26_2.m` e pressione **F5**.
