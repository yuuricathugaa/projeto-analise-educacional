/*
  Intermediate: int_formacao_gestor_mg
  Calcula o IMFG (Índice de Maturidade Formativa do Gestor) por escola.

  IMFG: média ponderada do nível de escolaridade dos gestores.
  Pesos atribuídos por nível (escala crescente de qualificação):
    Ensino Fundamental = 1
    Ensino Médio       = 2
    Graduação          = 3
    Especialização     = 4
    Mestrado           = 5
    Doutorado          = 6

  Fórmula:
    IMFG = (1*qt_ef + 2*qt_em + 3*qt_grad + 4*qt_esp + 5*qt_mest + 6*qt_dout)
           / NULLIF(qt_gestores, 0)

  Pertence à intermediate porque:
    - cria métrica derivada original não presente no raw
    - classifica mecanismo de acesso dominante por escola
    - filtra MG via join com icg (que é a âncora geográfica)
*/
with gestor as (
    select *
    from {{ ref('stg_gestor_escolar') }}
),

icg_mg as (
    select id_escola, ano_censo
    from {{ ref('stg_icg_escolas') }}
    where sg_uf = 'MG'
),

formacao as (
    select
        g.ano_censo,
        g.id_escola,
        g.qt_gestores,

        -- IMFG: média ponderada de escolaridade
        cast(
            (
                1.0 * coalesce(g.qt_esc_fundamental, 0)
              + 2.0 * coalesce(g.qt_esc_medio,       0)
              + 3.0 * coalesce(g.qt_graduacao,        0)
              + 4.0 * coalesce(g.qt_especializacao,   0)
              + 5.0 * coalesce(g.qt_mestrado,         0)
              + 6.0 * coalesce(g.qt_doutorado,        0)
            )
            / nullif(g.qt_gestores, 0)
        as double)                              as vl_imfg,

        -- proporção com pós-graduação (especialização ou mais)
        cast(
            (
                coalesce(g.qt_especializacao, 0)
              + coalesce(g.qt_mestrado,       0)
              + coalesce(g.qt_doutorado,      0)
            ) * 1.0
            / nullif(g.qt_gestores, 0)
        as double)                              as pct_com_pos_graduacao,

        -- mecanismo de acesso dominante
        case
            when greatest(
                coalesce(g.qt_acesso_indicacao,   0),
                coalesce(g.qt_acesso_eleicao,     0),
                coalesce(g.qt_acesso_concurso,    0),
                coalesce(g.qt_acesso_selecao,     0),
                coalesce(g.qt_acesso_outro,       0)
            ) = 0
                then 'Não Informado'
            when coalesce(g.qt_acesso_indicacao, 0) = greatest(
                coalesce(g.qt_acesso_indicacao,   0),
                coalesce(g.qt_acesso_eleicao,     0),
                coalesce(g.qt_acesso_concurso,    0),
                coalesce(g.qt_acesso_selecao,     0),
                coalesce(g.qt_acesso_outro,       0)
            )
                then 'Indicação'
            when coalesce(g.qt_acesso_eleicao, 0) = greatest(
                coalesce(g.qt_acesso_indicacao,   0),
                coalesce(g.qt_acesso_eleicao,     0),
                coalesce(g.qt_acesso_concurso,    0),
                coalesce(g.qt_acesso_selecao,     0),
                coalesce(g.qt_acesso_outro,       0)
            )
                then 'Eleição'
            when coalesce(g.qt_acesso_concurso, 0) = greatest(
                coalesce(g.qt_acesso_indicacao,   0),
                coalesce(g.qt_acesso_eleicao,     0),
                coalesce(g.qt_acesso_concurso,    0),
                coalesce(g.qt_acesso_selecao,     0),
                coalesce(g.qt_acesso_outro,       0)
            )
                then 'Concurso'
            else 'Seleção/Outro'
        end                                     as tp_acesso_dominante

    from gestor g
    inner join icg_mg i
        on g.id_escola = i.id_escola
       and g.ano_censo = i.ano_censo
)

select * from formacao