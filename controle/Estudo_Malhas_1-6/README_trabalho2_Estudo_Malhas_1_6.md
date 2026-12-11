# Trabalho 2 (EA-291) — Aplicação ao Piper 1/6 (`controle/Estudo_Malhas_1-6`)

Esta pasta contém os scripts da **Parte 3** do Trabalho 2: reaplicação automática dos **Itens 1 a 6** com os parâmetros atualizados do **Piper J-3 Cub 1/6** (`Sato_longitudinal_Piper_1_6.mat`, condição de equilíbrio de Sato `V_T0 = 15 m/s`, `H_0 = 100 m`) e comparação direta com o Piper 1/4 recalculado na mesma condição.

> Os diagramas Simulink `.slx` da pasta `controle/Estudo_Malhas/` são reutilizados sem duplicação.

---

## Como executar usando `inicializar_trabalho_2_26-2.m` (na raiz)

1. Abra `inicializar_trabalho_2_26-2.m` na raiz do repositório.
2. Confirme que o *path* ativo aponta para `Estudo_Malhas_1-6`:
   ```matlab
   % addpath(fullfile(pwd, 'controle', 'Estudo_Malhas')); % validação com 1/4
   addpath(fullfile(pwd, 'controle', 'Estudo_Malhas_1-6')); % trabalho de fato
   ```
3. Descomente o item desejado e pressione **Run (F5)** no Editor do MATLAB.

---

## Guia dos Scripts (Itens 2 a 6 + Comparação)

- **Item 2 (`trim_numerico_matlabfcn.m`):** carrega `controle/Estudo_Malhas_1-6/Sato_longitudinal_Piper_1_6.mat` (importando apenas `CL` e `CD` ausentes de `modelos/Não Linear/Sato_longitudinal_Piper_1_6.mat`), resolve o equilíbrio via `fsolve` e lineariza via `lin.m`.
- **Item 3 (`item3_preparar.m` / `item3_plotar.m`):** selecione `modo_item3` (`1` a `5`) em `inicializar_trabalho_2_26-2.m`, pressione **F5**, rode `item3_malha_aberta.slx` (ou `item3_plotar`).
- **Item 4 (`item4_preparar.m` / `item4_plotar.m`):** selecione `superficie_item4` (`1` a `4`) em `inicializar_trabalho_2_26-2.m`, pressione **F5**, rode `item4_malha_aberta_degrau.slx` (ou `item4_plotar`).
- **Item 5 (`item5_projeto_controle.m`):** descomente `item5_projeto_controle;` e pressione **F5** para calcular `Kq = 0` (regra MIL-F-8785C para `Cm_alpha = 0`), `Kp_sas`, `Kr`, controladores PI e margens MIMO.
- **Item 6 (`item6_preparar.m` / `item6_plotar.m`):** descomente `item6_preparar;`, pressione **F5**, rode `controle/Estudo_Malhas/item6_malha_fechada.slx` (`60 s`) e execute `item6_plotar` para gerar os gráficos e salvar `dados_item6_piper16.mat`.
- **Comparação Automática 1/6 vs. 1/4 (`comparar_1_6_vs_1_4.m`):** após rodar o inicializador, execute `comparar_1_6_vs_1_4` na Command Window para imprimir todas as tabelas comparativas (parâmetros fundamentais, equilíbrio, autovalores abertos, ganhos, margens e polos fechados MIMO) a `15 m/s` e `100 m`.

