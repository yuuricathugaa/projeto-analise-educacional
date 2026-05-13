/*
  Intermediate: int_indicadores_mg
  Combina ICG + IED filtrados para MG.
  Calcula:
    - pct_esforco_critico: soma dos níveis 5 e 6 (docentes sobrecarregados)
    - fl_tem_ied: flag de presença no IED (evita distorção em médias)
  Pertence à intermediate porque:
    - cruza duas fontes distintas
    - aplica o filtro de UF (MG)
    - cria métricas derivadas que alimentam o serving
*/
with icg as (
    select *
    from {{ ref('stg_icg_escolas') }}
    where sg_uf = 'MG'
),

ied as (
    select *
    from {{ ref('stg_ied_escolas') }}
    where sg_uf = 'MG'
      and vl_soma_auditoria between 95.0 and 105.0
)

select
    icg.ano_censo,
    icg.id_escola,
    icg.id_municipio,
    icg.sg_uf,
    icg.no_regiao,
    icg.no_municipio,
    icg.no_escola,
    icg.tp_localizacao,
    icg.tp_dependencia,
    icg.vl_complexidade,

    -- níveis individuais para análise granular no serving
    coalesce(ied.pct_nivel_1, 0.0) as pct_nivel_1,
    coalesce(ied.pct_nivel_2, 0.0) as pct_nivel_2,
    coalesce(ied.pct_nivel_3, 0.0) as pct_nivel_3,
    coalesce(ied.pct_nivel_4, 0.0) as pct_nivel_4,
    coalesce(ied.pct_nivel_5, 0.0) as pct_nivel_5,
    coalesce(ied.pct_nivel_6, 0.0) as pct_nivel_6,

    -- métrica principal: esforço crítico
    coalesce(ied.pct_nivel_5, 0.0)
    + coalesce(ied.pct_nivel_6, 0.0)               as pct_esforco_critico,

    -- flag: NULL = escola sem registro no IED
    case when ied.id_escola is null then 0 else 1
    end                                             as fl_tem_ied

from icg
left join ied
    on icg.id_escola  = ied.id_escola
   and icg.ano_censo  = ied.ano_censo