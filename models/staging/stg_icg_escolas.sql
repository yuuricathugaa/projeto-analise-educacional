/*
  Staging: stg_icg_escolas
  Fonte: ICG_ESCOLAS_2025
  Padroniza a base de complexidade de gestão escolar.
  Sem filtro de UF aqui — responsabilidade da intermediate.
  CAST explícito em todas as colunas numéricas e textuais.
*/
select
    cast(NU_ANO_CENSO as integer)  as ano_censo,
    cast(CO_ENTIDADE  as bigint)   as id_escola,
    cast(CO_MUNICIPIO as integer)  as id_municipio,
    upper(trim(SG_UF))             as sg_uf,
    trim(NO_REGIAO)                as no_regiao,
    trim(NO_MUNICIPIO)             as no_municipio,
    trim(NO_ENTIDADE)              as no_escola,
    trim(NO_CATEGORIA)             as tp_localizacao,
    trim(NO_DEPENDENCIA)           as tp_dependencia,
    cast(COMPLEX as smallint)      as vl_complexidade

from {{ source('raw_data', 'ICG_ESCOLAS_2025') }}
where CO_ENTIDADE is not null
  and COMPLEX is not null