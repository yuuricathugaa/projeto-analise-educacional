/*
  Serving: fct_formacao_gestao_mg
  Tabela fato final — responde à pergunta de pesquisa:
  "Escolas de alta complexidade em MG têm gestores menos qualificados
   e docentes em maior esforço crítico?"

  Consolida por escola:
    - Complexidade de gestão (ICG)
    - Esforço docente crítico (IED níveis 5+6)
    - IMFG (formação do gestor)
    - Mecanismo de acesso ao cargo
    - Faixa de complexidade para agrupamento nos gráficos

  Consumida pelo notebook Python de visualização.
  Materializada como TABLE para evitar reprocessamento.
*/
with indicadores as (
    select *
    from {{ ref('int_indicadores_mg') }}
),

formacao as (
    select *
    from {{ ref('int_formacao_gestor_mg') }}
)

select

    -- Identificadores
    i.ano_censo,
    i.id_escola,
    i.id_municipio,
    i.sg_uf,
    i.no_municipio,
    i.no_escola,
    i.tp_localizacao,
    i.tp_dependencia,

    -- Dimensão 1: Complexidade de gestão
    i.vl_complexidade,

    -- Faixa de complexidade para agrupamento nos gráficos
    case
        when i.vl_complexidade in (1, 2) then 'Baixa (1-2)'
        when i.vl_complexidade in (3, 4) then 'Média (3-4)'
        when i.vl_complexidade in (5, 6) then 'Alta (5-6)'
        else 'Não Classificada'
    end                                         as fx_complexidade,

    -- Dimensão 2: Esforço docente crítico
    case
        when i.fl_tem_ied = 0 then null
        else i.pct_esforco_critico
    end                                         as pct_esforco_critico,

    i.pct_nivel_1,
    i.pct_nivel_2,
    i.pct_nivel_3,
    i.pct_nivel_4,
    i.pct_nivel_5,
    i.pct_nivel_6,
    i.fl_tem_ied,

    -- Dimensão 3: Formação do gestor
    coalesce(f.vl_imfg, 0.0)                   as vl_imfg,
    coalesce(f.pct_com_pos_graduacao, 0.0)      as pct_com_pos_graduacao,
    f.tp_acesso_dominante,
    coalesce(f.qt_gestores, 0)                  as qt_gestores,

    -- Flag de completude do registro (escola com dados nas 3 bases)
    case
        when i.fl_tem_ied = 1
         and f.id_escola is not null
        then 1 else 0
    end                                         as fl_registro_completo

from indicadores i
left join formacao f
    on i.id_escola = f.id_escola
   and i.ano_censo = f.ano_censo