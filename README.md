# Projeto de Engenharia de Dados: Complexidade Escolar em MG

Este projeto aplica conceitos de **Engenharia e Modelagem de Dados** utilizando **dbt**, **DuckDB** e **Python** para processar bases de dados do Inep (Censo Escolar 2025) e extrair insights educacionais.

## Objetivo da Pesquisa
O foco deste projeto é investigar a seguinte questão:
> *"Escolas de alta complexidade em Minas Gerais têm gestores menos qualificados e docentes em maior esforço crítico?"*

Para responder a essa pergunta, testamos as seguintes hipóteses:
* **H1:** Escolas mais complexas concentram gestores com menor formação acadêmica (IMFG).
* **H2:** Maior complexidade reflete em uma maior proporção de docentes em esforço crítico (Níveis 5 e 6).
* **H3:** O cruzamento entre dependência administrativa e forma de acesso ao cargo revela as zonas de maior vulnerabilidade.

## Arquitetura e Modelagem
A arquitetura foi desenhada seguindo as melhores práticas de Analytics Engineering:
1. **Raw Data (Ingestão):** Script em Python para ingestão de arquivos CSV (`ICG`, `IED` e `Gestor`) diretamente para o DuckDB.
2. **Staging:** Modelos dbt para padronização de nomenclatura, tipagem e tratamento inicial.
3. **Intermediate:** Modelos dbt onde as regras de negócio foram aplicadas (Filtro UF = MG, cálculo do Índice de Formação do Gestor e soma do Esforço Crítico).
4. **Serving:** Tabela Fato (`One Big Table`) consolidando as dimensões para consumo direto.

### 1. Preparação do Ambiente

### 2. Execução da Pipeline

### 3. Visualização (Data Storytelling)

Principais Resultados
Abaixo estão as visualizações geradas a partir da tabela consolidada na camada Serving:

H1: Qualificação do Gestor vs. Complexidade
H2: Esforço Docente Crítico
H3: Mapa de Vulnerabilidade

Projeto desenvolvido como requisito prático acadêmico de Modelagem de Dados.
