# Trabalho 2 (EA-291) — Item 7: Acoplamentos entre Movimentos (`controle/item_7`)

Esta pasta reúne os modelos Simulink e scripts da **Seção 5.1 (Item 7)** para demonstrar os acoplamentos no modelo não linear de 6 GDL do Piper 1/6:
1. **Acoplamento Curva (Rolamento) -> Perda de Altitude:** comparação entre `item7_malha_onlylatero.slx` (sem malha longitudinal) e `item7_malha_completa.slx` (com malha longitudinal), aplicando rampa de guinada `psi_rate = 6 deg/s` (`T = 80 s`).
2. **Acoplamento Complementar (Bittar): Subida (H) <-> Velocidade (VT):** degrau isolado de `+10 m` em altitude mantendo `V_T,ref = 15 m/s` constante em `item7_malha_completa.slx`.

---

## Opção 1 — Execução Automática Completa (Recomendada)

1. No arquivo `inicializar_trabalho_2_26-2.m` (na raiz), descomente apenas:
   ```matlab
   item7_rodar_e_comparar;
   ```
2. Pressione **Run (F5)**.
3. O script executa automaticamente os 3 cenários, gera as figuras comparativas (**Trajetória horizontal `xE × xN` + `H(t)` com `H_lin`**, erros na curva e acoplamento Bittar `H <-> VT`), imprime as tabelas no terminal e salva `dados_item7_completo.mat`.

---

## Opção 2 — Execução Manual Passo a Passo (para inspecionar Scopes no Simulink)

Em `inicializar_trabalho_2_26-2.m`, descomente **apenas um** dos scripts abaixo e pressione **Run (F5)**:

- **Cenário A (Somente Látero-Direcional — perda de altitude na curva):**
  1. Descomente `item7preparar_lat;` e pressione **F5**.
  2. Abra e rode `controle/item_7/item7_malha_onlylatero.slx` (`Stop Time = 80`).
  3. Execute `item7_plotar` na Command Window.
- **Cenário B (Malha Completa — altitude mantida na curva):**
  1. Descomente `item7preparar_completo;` e pressione **F5**.
  2. Abra e rode `controle/item_7/item7_malha_completa.slx` (`Stop Time = 80`).
  3. Execute `item7_plotar` na Command Window.
- **Cenário C (Acoplamento Bittar H <-> VT):**
  1. Descomente `item7preparar_bittar_long;` e pressione **F5**.
  2. Abra e rode `controle/item_7/item7_malha_completa.slx` (`Stop Time = 80`).
  3. Execute `item7_plotar` na Command Window.

## Variações
Para alterar a taxa de curva ou o tempo de simulação, edite `psi_rate_deg` e `T_sim_item7` no bloco `%% 0` de `item7preparar_lat.m` / `item7preparar_completo.m`.
