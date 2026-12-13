# Critérios de Seleção e Exclusão do Donor Pool no Controle Sintético

**Projeto:** Iniciação Científica (IME-USP) — *Mudanças de Tendência da Produção Industrial no Brasil*  
**Pesquisador:** João Vitor Vasconcelos Lima  
**Orientadora:** Profª. Dra. Airlane Pereira Alencar  
**Data:** 31 de Outubro de 2026 *(atualizado em 10 de Dezembro de 2026 — padronização estrita `PRINTO01`, $J = 6$)*
**Situação:** Decisão Metodológica Confirmada  

---

## 1. Contexto

Para mensurar o impacto causal da **Grande Recessão Brasileira de 2014–2016** sobre a produção física industrial, adota-se o Método de Controle Sintético (SCM) com dados mensais harmonizados da OCDE via FRED (`PRINTO01GPSAM`, $2002–2019$). A quebra é datada em **Abril de 2014** ($t_0 = 148$), com $T_0 = 147$ meses pré-tratamento.

O banco do FRED disponibiliza 39 potenciais países doadores. Surge a questão metodológica central: **quais países devem compor o *donor pool* e quais devem ser excluídos, e sob quais justificativas econométricas formais?**

---

## 2. Decisão Metodológica

1. **Rejeição do *Donor Pool* Irrestrito:** Rejeita-se a inclusão indiscriminada de todos os países disponíveis, evitando sobreajuste (*overfitting*) de ruídos estocásticos no pré-tratamento e viés de interpolação no pós-tratamento (confirmado empiricamente no ajuste ingênuo com $J = 38$, que atribui >90% do peso a Holanda, Índia, Itália, Portugal, Irlanda e Indonésia).
2. **Homogeneidade Estrita de Mensuração (`PRINTO01GPSAM` = ISIC B+C+D):** O *Core Donor Pool* restringe-se exclusivamente a países com série mensal harmonizada de Indústria Geral ex-construção (`PRINTO01GPSAM`). Por simetria de critério, excluem-se da especificação principal **Costa Rica** (`CRIPRINTO02GPSAM`, inclui construção civil), **Indonésia** (`IDNPRMNTO01GPSAM`, apenas manufatura) e **África do Sul** (`ZAFPRMNTO01GPSAM`, apenas manufatura — omitindo justamente a indústria extrativa mineral, Seção B).
3. **Adoção do *Core Donor Pool* Estritamente `PRINTO01` ($J = 6$):**
   - **América Latina (Emergentes com Parque Fabril e Commodities):** Chile (`CHL`), México (`MEX`).
   - **Âncoras Industriais Globais:** Alemanha (`DEU`), Áustria (`AUT`), Bélgica (`BEL`), Estados Unidos (`USA`).
4. **Especificações de Sensibilidade e Robustez:**
   - *Pool Expandido `PRINTO01` ($J = 8$):* Inclusão de Coreia do Sul (`KOR`) e Japão (`JPN`), ambos com série `PRINTO01GPSAM`, incluindo inferência por placebos ($p_{\min} = 1/9 \approx 0{,}111$).
   - *Sensibilidade com África do Sul ($J = 7$):* Reintrodução de `ZAFPRMNTO01GPSAM` para verificar estabilidade da estimativa pontual ($w^*_{\text{ZAF}} = 0{,}0007$; diferença de apenas 0,28 ponto na perda média pós-2014).
   - *Análise Leave-One-Out:* Reestimação iterativa excluindo cada doador com peso relevante ($w_j^* > 0{,}01$) para atestar que o resultado não decorre de uma unidade específica.

---

## 3. Justificativa e Fundamentação Econométrica

Segundo Abadie et al. (2010), Abadie (2021) e Ferman & Pinto (2021), a validade causal do SCM baseia-se em:

1. **Homogeneidade da Variável Dependente ($Y_{jt}$):** Comparar séries com definições setoriais heterogêneas (misturar B+C+D com C ou com B+C+D+F) distorce tanto o contrafactual quanto os placebos no espaço.
2. **Prevenção de *Overfitting* e Viés de Interpolação:** Em amostras com $T_0$ extenso ($T_0 = 147$), incluir doadores sem similaridade estrutural permite ao algoritmo anular artificialmente ruídos transitórios ($\varepsilon_{jt}$) ou extremos opostos no pré-período (Abadie, 2021, pp. 401, 409). Manter $T_0 / J = 147 / 6 = 24{,}5$ preserva a parcimônia e a disciplina econométrica.
3. **Restrição ao Simplex Unitário ($\sum w_j = 1, w_j \ge 0$):** Garante interpolação transparente dentro da envoltória convexa (Abadie, 2021, pp. 411–412), superando o risco de extrapolação de regressões não restritas (OLS).
4. **Imunidade a Choques Concorrentes:** Unidades doadoras não podem ter sofrido grandes choques exógenos idiossincráticos não compartilhados pelo Brasil durante o horizonte da análise (Abadie, 2021, p. 409).
5. **Papel Auxiliar de $r_{\text{pré}}$:** A correlação linear pré-tratamento tem papel puramente descritivo/diagnóstico — nunca critério mecânico isolado de corte (como ilustra a Turquia, excluída por deslizamento institucional apesar de $r_{\text{pré}} = 0{,}891$).

---

## 4. Veredito e Justificativa de Exclusão Bloco a Bloco

### Bloco 1: Exportadores Primários de Petróleo (Choque do Brent 2014–2015)
- **Países:** Canadá, Colômbia, Noruega, Rússia.
- **Motivo da Exclusão:** Entre junho de 2014 e janeiro de 2015, o preço do barril de petróleo Brent caiu de US\$ 112 para US\$ 47 ([Baumeister & Kilian, 2016, p. 148](https://doi.org/10.1257/jep.30.1.139)). Conforme [Baffes et al. (2015, pp. 8, 13–14, 19–20)](https://doi.org/10.1596/94725), choques de oferta (expansão do *shale oil* nos EUA, *oil sands* no Canadá e decisão da OPEP em novembro de 2014 de manter a cota para defender *market share*) responderam por cerca do dobro dos choques de demanda, somando-se ao enfraquecimento global documentado por Baumeister & Kilian (2016, p. 148):
  * O **Canadá** tinha *oil sands* com custo marginal de longo prazo de US\$ 80–90/barril (Baffes et al., 2015, p. 13), com estimativas de corte de ~30% no investimento de óleo e gás, queda de 10% no investimento empresarial total e perda de −1,0% no PIB real em 2015 e −0,4% em 2016 (Baffes et al., 2015, p. 30);
  * A **Colômbia** tinha mais de 50% das exportações de mercadorias em combustíveis (Baffes et al., 2015, Fig. 7, p. 29), sofrendo forte depreciação do peso, saída de capitais e pressão fiscal (pp. 35–36);
  * A **Rússia** (~70% das exportações em combustíveis, Fig. 7, p. 29) apresentava contração estimada de 0,8% a 2,5% no produto por cada queda de 10% no preço médio anual do petróleo (Baffes et al., 2015, p. 30), somada às sanções internacionais pós-jun/2014 (p. 14) e depreciação aguda do rublo (p. 36);
  * A **Noruega** combina exposição a óleo/gás *offshore* no Mar do Norte com forte divergência pré-tratamento ($r_{\text{pré}} = -0{,}767$).
  Incluir esses países misturaria o choque global de combustíveis fósseis com a recessão doméstica do Brasil, violando a exigência de ausência de grandes choques idiossincráticos nos doadores ([Abadie, 2021, p. 409](https://doi.org/10.1257/jel.20191450)).

### Bloco 2: Epicentros da Crise da Dívida Soberana Europeia (2011–2013)
- **Países:** Grécia, Espanha, Portugal, Itália.
- **Motivo da Exclusão:** Conforme analisado por [Lane (2012, pp. 52–59, 61–62)](https://doi.org/10.1257/jep.26.3.49), essas economias acumularam forte expansão de crédito privado (1998–2007) e déficits externos sem câmbio próprio para absorver a parada súbita pós-2008, sofrendo nexo soberano-bancário agudo, resgates internacionais (Grécia em 2010/2012, Portugal em 2011, assistência bancária à Espanha em jun/2012), *spreads* >300 bps e severa austeridade fiscal. No painel da OCDE/FRED, mergulharam em depressão industrial pré-2014 ($r_{\text{pré}}$ entre $-0{,}498$ e $-0{,}685$) e iniciaram recuperação técnica exatamente em 2014–2016 (+8,6% na Grécia, +6,6% na Espanha, +5,5% em Portugal e +6,8% na Itália), introduzindo viés altista espúrio no contrafactual sintético.

### Bloco 3: Homogeneidade de Mensuração (`PRINTO01`), Distorções Estatísticas e Choques Regulatórios
- **Irlanda:** Caso paradigmático de *"Leprechaun economics"* (Krugman, 2016), detalhado por [FitzGerald (2018, pp. 9–11, 16–21)](http://www.tcd.ie/Economics/TEP_Papers/TEP0418.pdf). Sob SNA 2008 / ESA 2010, a realocação de € 250–300 bilhões em ativos de Propriedade Intelectual e operações de *contract manufacturing* na Ásia elevou o crescimento total do PIB irlandês em 2015 para 25,6% real (34,7% nominal; Tabela 4, p. 20), com contribuição direta estimada da realocação de **+25,7%** (€ 50,0 bilhões) no PIB nominal, **+30,1%** (€ 66,1 bilhões) nas exportações e **+80,9%** (€ 23,9 bilhões) na depreciação de capital (Tabela 5, p. 21), gerando salto artificial de **+36,2%** no índice FRED (índice 212,3).
- **Holanda:** Série da indústria total distorcida pela imposição de **cortes compulsórios de produção** de gás natural no megacampo de **Groningen** anunciados em 17 de janeiro de 2014 (reduzindo a extração prevista de 53,8–54 bilhões de $\text{m}^3$ em 2013 para cerca de 42 bilhões de $\text{m}^3$ em 2014), após o terremoto de Huizinge ($M_L = 3{,}6$ em ago/2012) e o relatório da agência SodM (jan/2013), conforme documentado por [van der Voort & Vanclay (2015, pp. 1–2, 4, 6, 12)](https://doi.org/10.1016/j.eiar.2014.08.008).
- **Luxemburgo:** Economia com mais de 85% do valor adicionado em serviços financeiros; parque industrial residual, altamente volátil e negativamente correlacionado com o Brasil ($r_{\text{pré}} = -0{,}127$).
- **Costa Rica:** Única série do painel no FRED (`CRIPRINTO02GPSAM`) contaminada metodologicamente pela inclusão de **construção civil** (ISIC Seção F), além de choque estrutural idiossincrático em 2014: segundo a [CEPAL (2015, pp. 46, 49)](https://hdl.handle.net/11362/38214), os fluxos de IED recuaram **−21% em 2014** (para US\$ 2.106 milhões), com a manufatura respondendo por apenas 20% do IED (atrás de serviços, 35%, e setor imobiliário, 36%), em conjuntura marcada pelo encerramento das operações fabris da Intel no país em 2014.
- **África do Sul (`ZAFPRMNTO01GPSAM`):** Excluída do *Core Pool* principal por critério simétrico de homogeneidade de mensuração — a série mensal disponível na OCDE/FRED cobre apenas a **indústria de transformação (ISIC Seção C)**, omitindo a indústria extrativa mineral (Seção B) e utilidades (Seção D). Mantida apenas em teste de sensibilidade adicional ($J = 7$), no qual recebe peso desprezível ($w^* = 0{,}0007$) e não altera o impacto estimado.

### Bloco 4: Leste Europeu e Bálticos (Convergência Rápida e Integração Germânica)
- **Países:** Polônia, República Tcheca, Eslováquia, Hungria, Eslovênia, Estônia, Letônia, Lituânia.
- **Motivo da Exclusão do Pool Principal:** Conforme documentado pelo relatório de cluster do [FMI (IMF, 2013, p. 3, 9–10)](https://www.imf.org/external/pubs/ft/scr/2013/cr13263.pdf), as economias do grupo **CE4** (República Tcheca, Hungria, Polônia e Eslováquia) foram estruturalmente transformadas pela integração na Cadeia de Suprimentos Germano-Centro-Europeia (**GCESC**) pós-adesão à UE em 2004. Entre 1995 e 2009, a Vantagem Comparativa Revelada (RCA) em manufatura intensiva em conhecimento saltou de 0,56 para 1,18 na Rep. Tcheca, de 0,50 para 1,18 na Hungria e de 0,60 para 1,11 na Eslováquia, impulsionada pelo complexo automotivo alemão. Rahman & Zhao (2013) comprovaram causalidade econométrica do Valor Adicionado Estrangeiro (FVA) impulsionando o Valor Adicionado Doméstico (DVA). O crescimento industrial acelerado (+13,0% na Polônia em 2014–2016) e a elevada volatilidade prévia ($\sigma_{\text{pré}} = 32,97$ na Eslováquia) representam um superciclo de *catching-up* que diverge radicalmente da desindustrialização precoce do Brasil.

### Bloco 5: Descarte de Economias Avançadas Descorrelacionadas ou com Choques Específicos
- **França ($r_{\text{pré}} = -0,423$):** Estagnação crônica pós-2008.
- **Reino Unido ($r_{\text{pré}} = -0,554$):** Tendência de desindustrialização madura compensada por serviços e **choque exógeno institucional do referendo do Brexit em junho de 2016**, documentado por [Sampson (2017, pp. 163, 168, 172)](https://doi.org/10.1257/jep.31.4.163). O referendo provocou depreciação de ~12% da libra esterlina, aceleração da inflação de 0,5% para 2,6% (+2,1 p.p.), queda no crescimento real dos salários para −0,5% e desaceleração do PIB para 1,0% no 1º sem/2017, com perdas dinâmicas de longo prazo projetadas entre −6,3% e −9,4% na renda per capita (Dhingra et al., 2017, citado em Sampson, 2017, p. 172), violando a premissa de ausência de intervenções idiossincráticas nos doadores no horizonte pós-tratamento ($t > T_0$).
- **Japão ($r_{\text{pré}} = 0,106$):** Deslocalização produtiva para a Ásia e estagnação secular.
- **Dinamarca ($r_{\text{pré}} = -0,506$):** Concentração em energia eólica e farmácia.
- **Finlândia ($r_{\text{pré}} = 0,357$):** Choque de transição prévia com o declínio da divisão de celulares da Nokia e crise da celulose nórdica.
- **Suécia ($r_{\text{pré}} = 0,124$):** Baixa aderência cíclica com o Brasil.

### Bloco 6 e 7: Tigres Asiáticos e Instabilidade Geopolítica
- **Coreia do Sul e Índia:** Especialização extrema em semicondutores de ponta ou forte expansão populacional/urbana doméstica.
- **Indonésia:** Série de manufatura restrita; choque regulatório da proibição de exportação de minérios não refinados (*raw mineral export ban*) em 2014.
- **Turquia ($r_{\text{pré}} = 0,891, \sigma_{\text{pré}} = 21,30$):** Apesar da alta correlação prévia, sofreu uma profunda inflexão institucional e macroeconômica. Conforme documentado por [Acemoglu & Ucer (2015, pp. 10–12, 15–17)](https://doi.org/10.3386/w21608), o país viveu uma reversão institucional (*institutional slide*) pós-2007 (afrouxamento da Lei de Compras Públicas, subordinação ministerial de agências reguladoras pelo Decreto nº 649/2011, pressões sobre o Banco Central, paralisação da adesão à UE e expansão creditícia financiada por capitais externos voláteis), seguida posteriormente por grave instabilidade política e crise cambial na lira turca, violando a hipótese de estabilidade contrafactual de Abadie (2021, p. 409).
- **Israel:** Setor pautado em alta tecnologia militar e eletrônica de defesa.

### Bloco 9: Unidades com Interrupção de Série
- **Islândia:** Coleta encerrada pela OCDE em Fev/2018 (apenas 194 meses válidos vs. 216 requeridos).

---

## 5. Caracterização do *Core Donor Pool* Estritamente `PRINTO01` ($J = 6$)

| País | Código FRED | Justificativa de Inclusão | Papel no Sintético |
| :--- | :--- | :--- | :--- |
| **Chile** | `CHLPRINTO01GPSAM` | Emergente mineral (cobre), metas de inflação, câmbio flutuante, $r_{\text{pré}} = 0,879$. | Âncora latino-americana de commodities. |
| **México** | `MEXPRINTO01GPSAM` | Maior parque fabril latino-americano além do Brasil, $r_{\text{pré}} = 0,816$. | Âncora da manufatura emergente regional. |
| **Alemanha** | `DEUPRINTO01GPSAM` | Maior potência industrial europeia, estabilidade pós-2014 (-0,6%). | Termômetro de demanda mundial por manufatura. |
| **Áustria** | `AUTPRINTO01GPSAM` | Alta aderência cíclica à indústria de transformação, $r_{\text{pré}} = 0,919$. | Estabilidade tecnológica e institucional. |
| **Bélgica** | `BELPRINTO01GPSAM` | Polo químico/farmacêutico global, alta correlação prévia ($r_{\text{pré}} = 0,949$). | Componente de estabilidade avançada. |
| **Estados Unidos** | `USAPRINTO01GPSAM` | Maior parque industrial avançado do Ocidente, liderança macroeconômica. | Referência do ciclo econômico global. |

*(Unidades avaliadas exclusivamente em exercícios de robustez: **Coreia do Sul** `KORPRINTO01GPSAM` e **Japão** `JPNPRINTO01GPSAM` no Pool Expandido `PRINTO01` $J = 8$; e **África do Sul** `ZAFPRMNTO01GPSAM` na sensibilidade com manufatura parcial $J = 7$.)*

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

