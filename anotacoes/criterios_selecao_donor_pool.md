# Critérios de Seleção e Exclusão do Donor Pool no Controle Sintético

**Projeto:** Iniciação Científica (IME-USP) — *Mudanças de Tendência da Produção Industrial no Brasil*  
**Pesquisador:** João Vitor Vasconcelos Lima  
**Orientadora:** Profª. Dra. Airlane Pereira Alencar  
**Data:** 31 de Outubro de 2026  
**Situação:** Decisão Metodológica Confirmada  

---

## 1. Contexto

Para mensurar o impacto causal da **Grande Recessão Brasileira de 2014–2016** sobre a produção física industrial, adota-se o Método de Controle Sintético (SCM) com dados mensais harmonizados da OCDE via FRED (`PRINTO01GPSAM`, $2002–2019$). A quebra é datada em **Abril de 2014** ($t_0 = 148$), com $T_0 = 147$ meses pré-tratamento.

O banco do FRED disponibiliza 39 potenciais países doadores. Surge a questão metodológica central: **quais países devem compor o *donor pool* e quais devem ser excluídos, e sob quais justificativas econométricas formais?**

---

## 2. Decisão Metodológica

1. **Rejeição do *Donor Pool* Irrestrito:** Rejeita-se a inclusão indiscriminada de todos os países disponíveis, evitando sobreajuste (*overfitting*) de ruídos estocásticos no pré-tratamento e viés de interpolação no pós-tratamento.
2. **Adoção do *Core Donor Pool* ($J = 7$):**
   - **Emergentes de Recursos Naturais:** Chile (`CHL`), México (`MEX`), África do Sul (`ZAF`).
   - **Âncoras Industriais Globais:** Alemanha (`DEU`), Áustria (`AUT`), Bélgica (`BEL`), Estados Unidos (`USA`).
3. **Especificações de Sensibilidade e Robustez:**
   - *Pool Expandido ($J = 9$):* Inclusão de Coreia do Sul (`KOR`) e Japão (`JPN`).
   - *Análise Leave-One-Out:* Reestimação iterativa excluindo cada doador com peso positivo ($w_j^* > 0$) para atestar que o resultado não decorre de uma unidade específica.

---

## 3. Justificativa e Fundamentação Econométrica

Segundo Abadie et al. (2010), Abadie (2021) e Ferman & Pinto (2021), a validade causal do SCM baseia-se em:

1. **Prevenção de *Overfitting*:** Em amostras com $T_0$ extenso ($T_0 = 147$), incluir doadores sem similaridade estrutural permite ao algoritmo anular artificialmente ruídos transitórios ($\varepsilon_{jt}$) no pré-período. No pós-tratamento, essa correspondência acidental cessa, gerando viés severo. Manter $T_0 / J \approx 147 / 7 = 21$ preserva a parcimônia e a disciplina econométrica.
2. **Restrição ao Simplex Unitário ($\sum w_j = 1, w_j \ge 0$):** Garante interpolação transparente dentro da envoltória convexa, superando o risco de extrapolação irrealista de regressões não restritas (OLS).
3. **Imunidade a Choques Concorrentes:** Unidades doadoras não podem ter sofrido choques exógenos não compartilhados pelo Brasil durante o horizonte da análise.

---

## 4. Veredito e Justificativa de Exclusão Bloco a Bloco

### Bloco 1: Exportadores Primários de Petróleo (Choque do Brent 2014–2015)
- **Países:** Canadá, Colômbia, Noruega, Rússia.
- **Motivo da Exclusão:** O barril de petróleo Brent colapsou de US\$ 115 para menos de US\$ 35 entre meados de 2014 e o início de 2016. Em petro-economias, o choque do petróleo reduziu drasticamente os investimentos extrativos pós-2014. A **Colômbia** tinha mais de 50% de sua pauta em petróleo; a **Rússia** sofreu adicionalmente severas sanções internacionais após a anexação da Crimeia em 2014; o **Canadá** teve paralisadas as areias betuminosas; e a **Noruega** apresenta declínio secular no Mar do Norte ($r_{\text{pré}} = -0,767$). Incluí-los misturaria o choque global de combustíveis fósseis com a recessão doméstica brasileira.

### Bloco 2: Epicentros da Crise da Dívida Soberana Europeia (2011–2013)
- **Países:** Grécia, Espanha, Portugal, Itália.
- **Motivo da Exclusão:** Enfrentaram austeridade extrema da Troika, crise bancária e depressão industrial no triênio pré-intervenção ($r_{\text{pré}} < -0,50$). Em 2014–2016, exatamente quando o Brasil entrou em recessão, esses países atingiram o piso cíclico e iniciaram forte recuperação técnica (+8,6% na Grécia, +6,6% na Espanha), violando o pressuposto de trajetórias paralelas prévias e introduzindo dinâmica invertida espúria.

### Bloco 3: Distorções Estatísticas, Paraísos Fiscais e Efeitos Regulatórios
- **Irlanda:** Caso notório de *"Leprechaun economics"* (Krugman, 2016). Em 2015, manobras de multinacionais com propriedade intelectual e *contract manufacturing* inflaram a produção em +36,2% ($\text{índice} > 210$), criando um *outlier* artificial.
- **Holanda:** Série da indústria geral distorcida por cortes compulsórios do parlamento holandês na extração de gás no campo de Groningen entre 2013 e 2015 devido a abalos sísmicos induzidos.
- **Luxemburgo:** Economia 85%+ financeira; parque fabril residual, errático e descorrelacionado ($r_{\text{pré}} = -0,127$).
- **Costa Rica:** Única série no FRED que inclui construção civil (`CRIPRINTO02`). Sofreu em Abril de 2014 o fechamento repentino da megafábrica de montagem da Intel.

### Bloco 4: Leste Europeu e Bálticos (Convergência Rápida e Integração Germânica)
- **Países:** Polônia, República Tcheca, Eslováquia, Hungria, Eslovênia, Estônia, Letônia, Lituânia.
- **Motivo da Exclusão do Pool Principal:** Economias de transição com dinâmica intensa de *catching-up* pós-adesão à UE (2004) e forte absorção de plantas automobilísticas alemãs. Cresceram a taxas elevadas durante a recessão brasileira (+13,0% na Polônia) e possuem variância prévia muito alta ($\sigma_{\text{pré}} = 32,96$ na Eslováquia), incompatíveis com o processo de desindustrialização precoce do Brasil.

### Bloco 5: Descarte de Economias Avançadas Descorrelacionadas ou com Choques Específicos
- **França ($r_{\text{pré}} = -0,423$):** Estagnação crônica pós-2008.
- **Reino Unido ($r_{\text{pré}} = -0,474$):** Desindustrialização madura e choque do referendo do **Brexit** em 2016.
- **Japão ($r_{\text{pré}} = 0,106$):** Deslocalização produtiva para a Ásia e estagnação secular.
- **Dinamarca ($r_{\text{pré}} = -0,506$):** Concentração em energia eólica e farmácia.
- **Finlândia ($r_{\text{pré}} = 0,357$):** Choque de transição prévia com o declínio da divisão de celulares da Nokia e crise da celulose nórdica.
- **Suécia ($r_{\text{pré}} = 0,124$):** Baixa aderência cíclica com o Brasil.

### Bloco 6 e 7: Tigres Asiáticos e Instabilidade Geopolítica
- **Coreia do Sul e Índia:** Especialização extrema em semicondutores de ponta ou forte expansão populacional/urbana doméstica.
- **Indonésia:** Série de manufatura restrita; choque regulatório da proibição de exportação de minérios não refinados (*raw mineral export ban*) em 2014.
- **Turquia:** Crises cambiais sucessivas na lira, hiperinflação, ciclo de crédito insustentável e tentativa de golpe de Estado em 2016 ($\sigma_{\text{pré}} = 21,30$).
- **Israel:** Setor pautado em alta tecnologia militar e eletrônica de defesa.

### Bloco 9: Unidades com Interrupção de Série
- **Islândia:** Coleta encerrada pela OCDE em Fev/2018 (apenas 194 meses válidos vs. 216 requeridos).

---

## 5. Caracterização do *Core Donor Pool* ($J = 7$)

| País | Código FRED | Justificativa de Inclusão | Papel no Sintético |
| :--- | :--- | :--- | :--- |
| **Chile** | `CHLPRINTO01GPSAM` | Emergente mineral (cobre), metas de inflação, câmbio flutuante, $r_{\text{pré}} = 0,879$. | Âncora latino-americana de commodities. |
| **México** | `MEXPRINTO01GPSAM` | Maior parque fabril latino-americano além do Brasil, $r_{\text{pré}} = 0,816$. | Âncora da manufatura emergente regional. |
| **África do Sul** | `ZAFPRMNTO01GPSAM` | BRICS, exportadora mineral, desindustrialização relativa, $r_{\text{pré}} = 0,596$. | Calibrador de economia de renda média. |
| **Alemanha** | `DEUPRINTO01GPSAM` | Maior potência industrial europeia, estabilidade pós-2014 (-0,6%). | Termômetro de demanda mundial por manufatura. |
| **Áustria** | `AUTPRINTO01GPSAM` | Alta aderência cíclica à indústria de transformação, $r_{\text{pré}} = 0,919$. | Estabilidade tecnológica e institucional. |
| **Bélgica** | `BELPRINTO01GPSAM` | Polo químico/farmacêutico global, alta correlação prévia ($r_{\text{pré}} = 0,949$). | Componente de estabilidade avançada. |
| **Estados Unidos** | `USAPRINTO01GPSAM` | Maior parque industrial avançado do Ocidente, liderança macroeconômica. | Referência do ciclo econômico global. |

---

## 6. Procedimento de Estimação e Inferência

1. **Normalização:** Índice encadeado com base $\bar{Y}_{j,\text{pré}} = 100$ (média 2002–Mar/2014).
2. **Preditores Ortogonais:** Médias plurianuais em janelas mutuamente exclusivas (2002–2004, 2005–2007, 2008–2009, 2010–2011, 2012, 2013–Mar/2014).
3. **Otimização:** Minimização de $\|\mathbf{X}_1 - \mathbf{X}_0 \mathbf{W}\|_{\mathbf{V}}$ com pesos não-negativos somando 1.
4. **Validação Causal:** Placebos espaciais (*in-space* em todos os doadores), cálculo do p-valor por razão de RMSPE pós/pré e placebos temporais (*in-time*).

---

## 7. Referências

- Abadie, A. (2021). Using synthetic controls: Feasibility, data requirements, and methodological aspects. *Journal of Economic Literature*, 59(2), 391-425.
- Abadie, A., Diamond, A., & Hainmueller, J. (2010). Synthetic control methods for comparative case studies: Estimating the effect of California’s tobacco control program. *Journal of the American Statistical Association*, 105(490), 493-505.
- Barbosa Filho, F. H. (2017). A crise econômica de 2014/2017. *Estudos Avançados*, 31(89), 51-60.
- Ferman, B., & Pinto, C. (2021). Synthetic controls with imperfect pre-treatment fit. *Quantitative Economics*, 12(4), 1197-1221.
- Krugman, P. (2016). Leprechaun economics. *The New York Times*, 13.

