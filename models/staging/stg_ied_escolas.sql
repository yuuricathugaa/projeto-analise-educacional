/*
  Staging: stg_ied_escolas
  Fonte: IED_ESCOLAS_2025
  Padroniza percentuais de esforço docente por nível (1 a 6).
  try_cast protege contra valores não numéricos na fonte.
  COALESCE garante 0.0 quando ausente — auditoria pela soma.
*/
select
    cast(NU_ANO_CENSO as integer)                        as ano_censo,
    cast(CO_ENTIDADE  as bigint)                         as id_escola,
    cast(CO_MUNICIPIO as integer)                        as id_municipio,
    upper(trim(SG_UF))                                   as sg_uf,
    trim(NO_REGIAO)                                      as no_regiao,
    trim(NO_MUNICIPIO)                                   as no_municipio,
    trim(NO_ENTIDADE)                                    as no_escola,
    trim(NO_DEPENDENCIA)                                 as tp_dependencia,

    coalesce(try_cast(FUN_CAT_1 as double), 0.0)         as pct_nivel_1,
    coalesce(try_cast(FUN_CAT_2 as double), 0.0)         as pct_nivel_2,
    coalesce(try_cast(FUN_CAT_3 as double), 0.0)         as pct_nivel_3,
    coalesce(try_cast(FUN_CAT_4 as double), 0.0)         as pct_nivel_4,
    coalesce(try_cast(FUN_CAT_5 as double), 0.0)         as pct_nivel_5,
    coalesce(try_cast(FUN_CAT_6 as double), 0.0)         as pct_nivel_6,

    coalesce(try_cast(FUN_CAT_1 as double), 0.0)
    + coalesce(try_cast(FUN_CAT_2 as double), 0.0)
    + coalesce(try_cast(FUN_CAT_3 as double), 0.0)
    + coalesce(try_cast(FUN_CAT_4 as double), 0.0)
    + coalesce(try_cast(FUN_CAT_5 as double), 0.0)
    + coalesce(try_cast(FUN_CAT_6 as double), 0.0)       as vl_soma_auditoria

from {{ source('raw_data', 'IED_ESCOLAS_2025') }}
where CO_ENTIDADE is not null