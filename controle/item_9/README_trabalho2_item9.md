# Trabalho 2 (EA-291) — Item 9: Piloto Automático Completo e Missão de Voo (`controle/item_9`)

Esta pasta reúne o modelo Simulink `NL_guidance_trabalho2_Item9.slx` (com o bloco `Guidance_Star` adaptado com *unwrap* de `psi_ref` e `Rate Limiter` de `±6 deg/s`), a interface gráfica de waypoints e os scripts de plotagem para o **Piper J-3 Cub 1/6**.

---

## Opção 1 — Interface Visual Interativa (`gui_waypoints_item9`)

1. Em `inicializar_trabalho_2_26-2.m`, descomente apenas:
   ```matlab
   gui_waypoints_item9;
   ```
2. Pressione **Run (F5)**.
3. Na janela aberta:
   - Clique no mapa para adicionar waypoints (ou edite diretamente a tabela `Norte`, `Leste`, `Alt`, `Vel`);
   - Ajuste o **Raio de aceitação** (`R_accept = 80 m` padrão) e o **Tempo de simulação** (ex.: `180` a `200 s`);
   - Clique em **SIMULAR (ITEM 9)**.
4. Ao concluir, a trajetória aparece sobreposta no mapa da GUI e `plotar_item9.m` gera automaticamente as 3 figuras (Trajetória 2D/3D, Variáveis de Voo e Atuadores) e salva `dados_item9_pa.mat`.

### Exemplos de Missão para Testar na GUI
- **Missão 1 (Altitude e Velocidade Constantes):** mantenha `Alt = 100 m` e `Vel = 15 m/s` em todos os waypoints para verificar curvas coordenadas sem perda de altitude.
- **Missão 2 (Altitude e Velocidade Variáveis):** altere trechos intermediários (ex.: `WP2: 85 m, 15 m/s`; `WP3: 110 m, 17 m/s`; `WP4: 100 m, 15 m/s`) para verificar o rastreamento 3D completo e o *loiter* estável sem estol no último waypoint.

---

## Opção 2 — Execução Manual ou Automática por Script

- **Manual:** descomente `preparar_item9;`, pressione **F5**, rode `NL_guidance_trabalho2_Item9.slx` (`200 s`) no Simulink e execute `plotar_item9`.
- **Automática:** descomente `item9_preparar_rodar_plotar_salvar;` e pressione **F5** para rodar a missão padrão e exportar as figuras em 300 dpi para `figuras_item9/`.

