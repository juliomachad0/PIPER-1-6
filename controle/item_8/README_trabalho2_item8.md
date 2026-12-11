# Trabalho 2 (EA-291) — Item 8: Controle Embarcado e Simulação HIL (`controle/item_8`)

Esta pasta contém o firmware embarcado, a ponte serial e os scripts da **Seção 5.2 (Item 8)** para comparar:
- **Modelo Linearizado** vs. **Controle no MATLAB (MNL)** vs. **Controle HIL no ESP32-S3 / Arduino (MNL)**.

---

## 1. Preparação do Hardware (ESP32-S3-N16R8 ou Arduino Mega)

1. Caso altere ganhos ou taxa de amostragem (`Ts_hil = 0.02 s` / `50 Hz`), execute `discretizar_item8` no MATLAB para gerar as novas constantes C.
2. Abra `controle/item_8/arduino_hil_piper16/arduino_hil_piper16.ino` na Arduino IDE.
3. No **ESP32-S3-N16R8**, se usar a porta USB nativa, deixe `USB CDC On Boot: Enabled` em *Tools*.
4. Compile e grave o firmware na placa. Verifique a porta COM no Gerenciador de Dispositivos (ex.: `COM9`).
5. **Importante:** feche o Serial Monitor da Arduino IDE antes de iniciar a simulação no MATLAB para não bloquear a porta COM.

---

## 2. Como Executar via `inicializar_trabalho_2_26-2.m`

### Opção A — Passo a passo manual (Modo 1 e Modo 2)
1. **Rodar Modo 1 (Controle MATLAB no MNL):**
   Em `inicializar_trabalho_2_26-2.m`, configure:
   ```matlab
   HIL_MCUport = 'COM9';
   seletor_controle_mnl_item8 = 1;
   preparar_item8;
   ```
   Pressione **Run (F5)**, rode `controle/item_8/item8_malha_HIL.slx` (`Stop Time = 80`) e execute `plotar_e_salvar_item8` (salva `dados_item8_controle_matlab.mat`).

2. **Rodar Modo 2 (Controle HIL no ESP32-S3):**
   Altere `seletor_controle_mnl_item8 = 2;`, pressione **F5**, rode `item8_malha_HIL.slx` (`Stop Time = 80`) e execute `plotar_e_salvar_item8` (salva `dados_item8_controle_HIL.mat` e `hil_item8_log.csv`).

3. **Comparar os dois resultados:**
   Descomente `item8_comparar_manual;` (ou digite na Command Window) para gerar os gráficos sobrepostos, erros comparativos e a tabela de degradação Max/RMS. *(Se algum `.mat` estiver faltando, o script exibe erro informativo sem sobrescrever nada.)*

### Opção B — Fluxo Automático Completo
Com o ESP32-S3 conectado na porta configurada em `HIL_MCUport`, descomente `item8_preparar_rodar_comparar_salvar;` em `inicializar_trabalho_2_26-2.m` e pressione **Run (F5)** para executar os Modos 1 e 2 em sequência e exportar as figuras em `figuras_item8/`.

