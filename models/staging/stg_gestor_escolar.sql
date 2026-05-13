/*
  Staging: stg_gestor_escolar
  Fonte: Tabela_Gestor_Escolar_2025
  Seleciona apenas colunas relevantes para o IMFG
  (Índice de Maturidade Formativa do Gestor) e acesso ao cargo.
  Filtra escolas sem nenhum gestor registrado.
*/
select
    cast(NU_ANO_CENSO                    as integer) as ano_censo,
    cast(CO_ENTIDADE                     as bigint)  as id_escola,

    cast(QT_GEST_BAS                     as integer) as qt_gestores,

    -- Escolaridade
    cast(QT_GEST_BAS_ESCO_EF             as integer) as qt_esc_fundamental,
    cast(QT_GEST_BAS_ESCO_EM             as integer) as qt_esc_medio,
    cast(QT_GEST_BAS_ESCO_SUP_GRAD       as integer) as qt_graduacao,
    cast(QT_GEST_BAS_ESCO_SUP_POS_ESPEC  as integer) as qt_especializacao,
    cast(QT_GEST_BAS_ESCO_SUP_POS_MESTRA as integer) as qt_mestrado,
    cast(QT_GEST_BAS_ESCO_SUP_POS_DOUTO  as integer) as qt_doutorado,
    cast(QT_GEST_BAS_ESCO_SUP_POS_NENHUM as integer) as qt_sem_pos,

    -- Acesso ao cargo
    cast(QT_GEST_BAS_ACESSO_CARGO_INDIC  as integer) as qt_acesso_indicacao,
    cast(QT_GEST_BAS_ACESSO_CARGO_ELEIC  as integer) as qt_acesso_eleicao,
    cast(QT_GEST_BAS_ACESSO_CARGO_CONC   as integer) as qt_acesso_concurso,
    cast(QT_GEST_BAS_ACESSO_CARGO_SEL    as integer) as qt_acesso_selecao,
    cast(QT_GEST_BAS_ACESSO_CARGO_OUTRO  as integer) as qt_acesso_outro

from {{ source('raw_data', 'Tabela_Gestor_Escolar_2025') }}
where CO_ENTIDADE is not null
  and QT_GEST_BAS > 0