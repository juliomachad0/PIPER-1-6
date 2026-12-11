# Trabalho 2 (EA-291) — Validação Metodológica com Piper 1/4 (`controle/Estudo_Malhas`)

Esta pasta contém os scripts e diagramas Simulink (`.slx`) parametrizados para as **Partes 1 e 2** do Trabalho 2: validação cruzada da metodologia de trimagem, linearização, análise modal, resposta a degraus e projeto de controle clássico contra a dissertação de Marcelo H. Santos (2018) (**Piper J-3 Cub escala 1/4**, `V_T0 = 20 m/s`, `H_0 = 400 m`).

> **Importante:** Os modelos Simulink `.slx` desta pasta (`item3_malha_aberta.slx`, `item4_malha_aberta_degrau.slx`, `item6_malha_fechada.slx`) são compartilhados também pela pasta `controle/Estudo_Malhas_1-6/`, pois leem dinamicamente todas as matrizes e ganhos do *workspace* do MATLAB.

---

## Como executar usando `inicializar_trabalho_2_26-2.m` (na raiz)

1. Abra o arquivo `inicializar_trabalho_2_26-2.m` na raiz do repositório.
2. Na seção de seleção de *path*, **descomente** `Estudo_Malhas` e **comente** `Estudo_Malhas_1-6`:
   ```matlab
   addpath(fullfile(pwd, 'controle', 'Estudo_Malhas')); % validação com 1/4
   % addpath(fullfile(pwd, 'controle', 'Estudo_Malhas_1-6'));
   ```
3. Descomente **um item por vez** (Itens 3 a 6) e pressione **Run (F5)** no Editor do MATLAB.
   *(Como o nome do arquivo possui hífen `-`, execute pelo botão **Run (F5)** do Editor em vez de digitá-lo na Command Window.)*

---

## Guia por Item (Exemplos e Variações)

### Item 2 — Trimagem e Linearização
- `trim_numerico_matlabfcn`: resolve o equilíbrio via `fsolve` e lineariza via `lin.m`.
- `trim_analitico_nelson`: calcula o equilíbrio longitudinal analiticamente.
- `matrizes_malhas`: compara as matrizes numéricas `A, B, C, D` com as equações analíticas de Robert Nelson.

### Item 3 — Modos Naturais em Malha Aberta (Linear vs. Não Linear)
1. Em `inicializar_trabalho_2_26-2.m`, escolha o modo (`1` = Short Period, `2` = Fugoide, `3` = Roll, `4` = Dutch Roll, `5` = Espiral):
   ```matlab
   modo_item3 = 4;
   assignin('base', 'modo_item3', modo_item3);
   item3_preparar;
   ```
2. Pressione **Run (F5)**.
3. Rode `controle/Estudo_Malhas/item3_malha_aberta.slx` no Simulink (ajuste o *Stop Time* sugerido no terminal) para ver os Scopes, **ou** execute `item3_plotar` na Command Window para gerar os gráficos comparativos completos.

### Item 4 — Resposta a Degraus em Malha Aberta
1. Escolha a superfície (`1` = Manete, `2` = Profundor, `3` = Aileron, `4` = Leme):
   ```matlab
   superficie_item4 = 1;
   assignin('base', 'superficie_item4', superficie_item4);
   item4_preparar;
   ```
2. Pressione **Run (F5)** e rode `item4_malha_aberta_degrau.slx` (ou execute `item4_plotar`).

### Item 5 — Projeto das Malhas de Controle (LGR + PID Tuner)
- Descomente `item5_projeto_controle;` e pressione **Run (F5)**.
- Imprime os autovalores abertos, ganhos (`Kq`, `Kp_sas`, `Kr`, `C_theta`, `C_vel`, `C_alt`, `C_phi`, `C_psi`), margens `GM`/`PM` e maior parte real MIMO.

### Item 6 — Simulação em Malha Fechada (Linear vs. Não Linear)
1. Descomente `item6_preparar;` e pressione **Run (F5)**.
2. Abra e execute `controle/Estudo_Malhas/item6_malha_fechada.slx` (`Stop Time = 60 s`).
3. Execute `item6_plotar;` na Command Window para gerar os gráficos sobrepostos, curvas de erro e salvar `dados_item6.mat`.
