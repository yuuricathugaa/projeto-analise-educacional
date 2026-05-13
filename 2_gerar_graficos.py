import duckdb
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# 1. Conexão com o banco DuckDB
con = duckdb.connect('banco_escolas.duckdb')
df = con.execute("SELECT * FROM fct_formacao_gestao_mg").df()
con.close()

# Tratamento de dados para visualização
sns.set_theme(style="whitegrid", palette="muted")
ordem_complexidade = ['Baixa (1-2)', 'Média (3-4)', 'Alta (5-6)']

# --- GRÁFICO 1: H1 - Densidade de Formação (Violin Plot) ---
plt.figure(figsize=(10, 6))
# O Violin Plot mostra a distribuição/densidade dos dados
sns.violinplot(data=df.dropna(subset=['vl_imfg', 'fx_complexidade']), 
               x='fx_complexidade', y='vl_imfg', order=ordem_complexidade, 
               inner="quartile", palette="Blues", alpha=0.7)
plt.title('H1: Distribuição da Qualificação do Gestor por Complexidade', fontsize=14, pad=20)
plt.xlabel('Complexidade da Escola (ICG)', fontsize=12)
plt.ylabel('Índice de Formação (IMFG)', fontsize=12)
plt.tight_layout()
plt.savefig('grafico_h1_storytelling.png', dpi=300)

# --- GRÁFICO 2: H2 - Correlação e Tendência (Regplot) ---
plt.figure(figsize=(10, 6))
# Filtrando apenas onde temos dados de IED
df_ied = df[df['fl_tem_ied'] == 1].copy()
# Regplot mostra a linha de tendência. x_jitter ajuda a ver a densidade dos pontos.
sns.regplot(data=df_ied, x='vl_complexidade', y='pct_esforco_critico', 
            scatter_kws={'alpha':0.3, 's':10}, line_kws={'color':'red'}, x_jitter=0.2)
plt.title('H2: Tendência de Esforço Docente vs Complexidade Escolar', fontsize=14, pad=20)
plt.xlabel('Nível de Complexidade (1 a 6)', fontsize=12)
plt.ylabel('% de Docentes em Esforço Crítico', fontsize=12)
plt.tight_layout()
plt.savefig('grafico_h2_tendencia.png', dpi=300)

# --- GRÁFICO 3: H3 - Magnitude da Vulnerabilidade (Bubble Chart) ---
plt.figure(figsize=(12, 7))
# Agrupando para criar as bolhas (média de complexidade e contagem de escolas)
df_h3 = df.groupby(['tp_dependencia', 'tp_acesso_dominante']).agg(
    media_complexidade=('vl_complexidade', 'mean'),
    total_escolas=('id_escola', 'count')
).reset_index()

# Scatterplot onde o tamanho (size) é o número de escolas
sns.scatterplot(data=df_h3, x='tp_acesso_dominante', y='tp_dependencia', 
                size='total_escolas', hue='media_complexidade', 
                sizes=(100, 2000), palette='YlOrRd', alpha=0.8)

plt.legend(bbox_to_anchor=(1.05, 1), loc='upper left', title='Escolas / Complexidade')
plt.title('H3: Mapa de Vulnerabilidade por Gestão e Dependência', fontsize=14, pad=20)
plt.xlabel('Forma de Acesso do Gestor', fontsize=12)
plt.ylabel('Rede de Ensino', fontsize=12)
plt.grid(True, linestyle='--', alpha=0.6)
plt.tight_layout()
plt.savefig('grafico_h3_bolhas.png', dpi=300)

print("Gráficos de alta fidelidade gerados com sucesso!")