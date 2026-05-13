import duckdb

# Cria o arquivo de banco de dados local chamado 'banco_escolas.duckdb'
con = duckdb.connect('banco_escolas.duckdb')

# Cria um schema para isolar os dados brutos
con.execute("CREATE SCHEMA IF NOT EXISTS raw_data;")

# Lê os CSVs que estão dentro da pasta 'data' e joga para o banco
con.execute("""
    CREATE TABLE raw_data.ICG_ESCOLAS_2025 AS 
    SELECT * FROM read_csv_auto('data/ICG_ESCOLAS_2025.csv', delim=';', header=True);
""")

con.execute("""
    CREATE TABLE raw_data.IED_ESCOLAS_2025 AS 
    SELECT * FROM read_csv_auto('data/IED_ESCOLAS_2025.csv', delim=';', header=True);
""")

con.execute("""
    CREATE TABLE raw_data.Tabela_Gestor_Escolar_2025 AS 
    SELECT * FROM read_csv_auto('data/Tabela_Gestor_Escolar_2025.csv', delim=';', header=True);
""")

print("Carga concluída! Arquivo banco_escolas.duckdb foi criado com sucesso.")
con.close()