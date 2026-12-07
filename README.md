# Análise de Variância (ANOVA) de Um Fator no Delineamento Inteiramente Casualizado (DIC)

> **Fundamentos Teóricos, Princípios da Experimentação e Aplicação Computacional em R com Dados da Fórmula 1 (GP do Brasil 2024)**

Este repositório contém o material desenvolvido para o seminário acadêmico sobre **Análise de Variância (ANOVA) de Um Fator**, abordando desde a motivação estatística e os princípios básicos da experimentação até a execução prática em **R** com dados reais de telemetria da Fórmula 1.

---

## Autores

* **Felipe Barbosa**
* **Ricardo Pedroso**
* **Vinícius Raniery**
* **Vitor Hugo**

---

## Sobre o Projeto

O objetivo é demonstrar como a **ANOVA de Um Fator** particiona a variabilidade total dos dados entre o **sinal sistemático** (efeito dos tratamentos) e o **ruído aleatório** (erro experimental), evitando a inflação do Erro Tipo I ($\alpha$) causada por múltiplos testes *t*.

### Contextualização do Estudo de Caso
Aplicamos o **Delineamento Inteiramente Casualizado (DIC)** ao ritmo de corrida dos três pilotos do pódio do **Grande Prêmio de São Paulo de 2024 (Etapa 21 — Interlagos)**:

* **Fator em Estudo (Tratamentos, $I = 3$):** Conjunto Piloto/Carro (`Max Verstappen`, `Esteban Ocon` e `Pierre Gasly`).
* **Variável Resposta ($Y$):** Tempo de volta em segundos (`time_sec`).
* **Tratamento de Dados:** Remoção dos 15% piores tempos de cada piloto (percentil 85) para eliminar distorções causadas por *Safety Car*, bandeira vermelha e *pit stops*.

### Principais Resultados

| Piloto | Média (s) |
| :--- | :---: |
| Max Verstappen | 83,644 |
| Esteban Ocon | 83,982 |
| Pierre Gasly | 84,309 |

* **ANOVA:** $F_{(2;\,171)} = 1,986$ e $p = 0,140$. **Não se rejeita $H_0$**: o ritmo limpo dos três pilotos é estatisticamente equivalente.
* **Tukey:** nenhum par difere significativamente (todos os $p_{\text{adj}} > 0,05$).
* **Pressupostos:** normalidade violada (Shapiro-Wilk, $p < 0,001$); homoscedasticidade mantida (Levene $p = 0,229$; Bartlett $p = 0,068$).
* **Kruskal-Wallis:** $p = 0,166$, mesma conclusão da ANOVA.

---

## Conteúdo do Repositório

```text
├── README.md
├── .gitignore
├── ANOVA-fator-F1-Brasil2024.Rmd      # Relatório completo (teoria + código + interpretação)
├── ANOVA-fator-F1-Brasil2024.R        # Script puro em R (apenas execução estatística e gráficos)
└── conteudo/
    ├── ANOVA-fator-F1-Brasil2024.pdf  # Relatório compilado
    ├── slides-ANOVA-F1.pptx           # Slides da apresentação (a ser adicionado)
    └── figuras/                       # Imagens (gráficos) geradas automaticamente ao compilar
```

* O **relatório em PDF** e os **slides** ficam em [`conteudo/`](conteudo/).
* O código-fonte (`.Rmd`) fica na raiz; ao compilar, o PDF é salvo automaticamente em `conteudo/`.
* Os gráficos (boxplot, intervalos de Tukey e painel de diagnóstico) são salvos como imagens PNG em [`conteudo/figuras/`](conteudo/figuras/), pasta criada automaticamente na primeira compilação.

---

## Estrutura da Análise (`ANOVA-fator-F1-Brasil2024.Rmd`)

1. **Introdução e Motivação Estatística:** O problema das comparações múltiplas e a decomposição da variância.
2. **Princípios da Experimentação e DIC:** Repetição, Casualização, Controle Local e adaptação ao estudo observacional.
3. **Modelo Matemático e Esquema ANOVA:** Modelo de efeitos fixos ($y_{ij} = \mu + \tau_i + e_{ij}$), hipóteses e Tabela ANOVA.
4. **Coleta e Análise Exploratória:** Extração via API (`f1dataR`), estatísticas descritivas e *boxplot* (`ggplot2`).
5. **Modelagem ANOVA e $R^2$:** Ajuste via `aov()` e coeficiente de explicação.
6. **Teste de Tukey HSD:** Pares que diferem e intervalos de confiança de 95%.
7. **Diagnóstico de Pressupostos:** Shapiro-Wilk, Levene, Bartlett, painel de resíduos e validação não paramétrica (Kruskal-Wallis).

---

## Pré-requisitos

* **[R](https://cran.r-project.org/)** (versão 4.1 ou superior recomendada)
* **[RStudio](https://posit.co/download/rstudio-desktop/)** (recomendado) ou **[VS Code](https://code.visualstudio.com/)** com extensão *R* e *Pandoc*
* **Conexão com a internet** (consulta dos tempos de volta via pacote `f1dataR`)
* **LaTeX** para gerar o PDF. Se você não tem, instale o TinyTeX no Console do R:
  ```r
  install.packages("tinytex")
  tinytex::install_tinytex()
  ```
* Conexão com a internet (consulta dos tempos de volta via pacote `f1dataR`)

---

## Como Executar

### Passo 1: Clonar o repositório
```bash
git clone https://github.com/VncsRaniery/anova-formula1-interlagos-2024.git
cd anova-formula1-interlagos-2024
```
*(Ou use **Code > Download ZIP** no GitHub e extraia a pasta.)*

### Passo 2: Instalar as dependências no R
Execute no **Console** (apenas na primeira vez):

```r
install.packages(c("f1dataR", "dplyr", "car", "ggplot2", "knitr", "rmarkdown"))
```

### Passo 3: Gerar o relatório

#### No RStudio (recomendado)
1. Abra `ANOVA-fator-F1-Brasil2024.Rmd`.
2. Clique em **Knit** (ou `Ctrl + Shift + K`; `Cmd + Shift + K` no macOS).
3. O PDF será gerado em `conteudo/ANOVA-fator-F1-Brasil2024.pdf` e os gráficos serão salvos em `conteudo/figuras/`.

#### No VS Code ou terminal R
```r
rmarkdown::render("ANOVA-fator-F1-Brasil2024.Rmd", output_dir = "conteudo")
```