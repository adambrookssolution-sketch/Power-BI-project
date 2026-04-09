# DAX Measures v2 — Power BI Dashboard WOD Producao

Based on data model v2 (OrdemProducao, Fases, Etapas, parallel tracks, no inventory).

## Calendar Table
```DAX
dCalendar =
ADDCOLUMNS(
    CALENDAR(DATE(2025,1,1), DATE(2027,12,31)),
    "Ano", YEAR([Date]),
    "Mes", MONTH([Date]),
    "MesNome", FORMAT([Date], "mmm"),
    "AnoMes", FORMAT([Date], "yyyy-mm"),
    "DiaSemana", WEEKDAY([Date], 2),
    "Trimestre", "T" & QUARTER([Date])
)
```

## KPIs — Main Dashboard Cards

```DAX
-- Active Production Orders
OPs Ativas =
CALCULATE(
    DISTINCTCOUNT(OrdemProducao[ID]),
    OrdemProducao[StatusOP] IN {"ABERTA", "EM_ENGENHARIA", "EM_COMPRAS", "EM_PRODUCAO"}
)

-- Completed Today
Concluidas Hoje =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "CONCLUIDO",
    PecaEtapaHist[FimTimestamp].[Date] = TODAY()
)

-- Average Lead Time (days) — from OP opening to completion
Lead Time Medio =
AVERAGEX(
    FILTER(OrdemProducao, OrdemProducao[StatusOP] IN {"CONCLUIDA","EXPEDIDA"}),
    DATEDIFF(OrdemProducao[DataAbertura], OrdemProducao[DataConclusao], DAY)
)

-- Overdue Orders (past PrazoEntrega and not yet completed)
OPs Atrasadas =
CALCULATE(
    COUNTROWS(OrdemProducao),
    OrdemProducao[StatusOP] IN {"ABERTA","EM_ENGENHARIA","EM_COMPRAS","EM_PRODUCAO"},
    OrdemProducao[PrazoEntregaOP] < TODAY()
)

-- On-Time Delivery Rate
Taxa Pontualidade =
VAR _delivered =
    CALCULATE(
        COUNTROWS(OrdemProducao),
        OrdemProducao[StatusOP] IN {"CONCLUIDA","EXPEDIDA"}
    )
VAR _onTime =
    CALCULATE(
        COUNTROWS(OrdemProducao),
        OrdemProducao[StatusOP] IN {"CONCLUIDA","EXPEDIDA"},
        OrdemProducao[DataConclusao] <= OrdemProducao[PrazoEntregaOP]
    )
RETURN DIVIDE(_onTime, _delivered, 0)

-- Tasks with PROBLEMA status
Problemas Abertos =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "PROBLEMA"
)

-- Active Pauses
Pausas Ativas =
CALCULATE(
    COUNTROWS(Pausas),
    ISBLANK(Pausas[FimPausa])
)
```

## Stage Performance

```DAX
-- Average Time per Stage (minutes)
Tempo Medio Etapa =
AVERAGEX(
    FILTER(PecaEtapaHist, PecaEtapaHist[StatusHist] = "CONCLUIDO"),
    PecaEtapaHist[DuracaoMinutos]
)

-- Adherence to Target (lower is better, 1.0 = on target)
Aderencia Meta =
DIVIDE(
    [Tempo Medio Etapa],
    SELECTEDVALUE(Etapas[TempoMetaMin]),
    0
)

-- Stage Efficiency (target / actual)
Eficiencia Etapa =
DIVIDE(
    SELECTEDVALUE(Etapas[TempoMetaMin]),
    [Tempo Medio Etapa],
    0
)

-- Standard Deviation per Stage
Desvio Padrao Etapa =
STDEVX.P(
    FILTER(PecaEtapaHist, PecaEtapaHist[StatusHist] = "CONCLUIDO"),
    PecaEtapaHist[DuracaoMinutos]
)
```

## Bottleneck Detection

```DAX
-- Current Queue per Stage (AGUARDANDO items)
Fila Atual =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "AGUARDANDO"
)

-- Current In Progress per Stage
Em Andamento =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "EM_ANDAMENTO"
)

-- Bottleneck Flag
Flag Gargalo =
IF([Fila Atual] > 5, "GARGALO", "OK")

-- Bottleneck Severity
Severidade Gargalo =
SWITCH(
    TRUE(),
    [Fila Atual] > 10, "CRITICO",
    [Fila Atual] > 5, "ATENCAO",
    "NORMAL"
)
```

## Phase Overview (Fases)

```DAX
-- Pieces in each Fase
Pecas na Fase =
CALCULATE(
    DISTINCTCOUNT(Pecas[ID]),
    FILTER(Pecas, Pecas[FaseAtual] = SELECTEDVALUE(Fases[ID]))
)

-- Average time spent in Fase (sum of all etapas within)
Tempo Medio Fase =
CALCULATE(
    SUMX(
        FILTER(PecaEtapaHist, PecaEtapaHist[StatusHist] = "CONCLUIDO"),
        PecaEtapaHist[DuracaoMinutos]
    ) / DISTINCTCOUNT(PecaEtapaHist[Peca]),
    TREATAS(VALUES(Etapas[ID]), PecaEtapaHist[Etapa])
)
```

## Parallel Track Analysis (Fase 4)

```DAX
-- Track completion status for a given Peca
Track Concluida =
VAR _peca = SELECTEDVALUE(Pecas[ID])
VAR _trilha = SELECTEDVALUE(Trilhas[ID])
VAR _lastEtapa =
    MAXX(
        FILTER(Etapas, Etapas[Trilha] = _trilha),
        Etapas[OrdemDentroFase]
    )
VAR _lastEtapaId =
    MAXX(
        FILTER(Etapas, Etapas[Trilha] = _trilha && Etapas[OrdemDentroFase] = _lastEtapa),
        Etapas[ID]
    )
RETURN
IF(
    CALCULATE(
        COUNTROWS(PecaEtapaHist),
        PecaEtapaHist[Peca] = _peca,
        PecaEtapaHist[Etapa] = _lastEtapaId,
        PecaEtapaHist[StatusHist] = "CONCLUIDO"
    ) > 0,
    "CONCLUIDA",
    "EM_ANDAMENTO"
)
```

## Oven Curing Analysis

```DAX
-- Average cycles used
Media Ciclos =
AVERAGEX(
    FILTER(
        PecaEtapaHist,
        RELATED(Etapas[TipoEtapa]) = "ESTUFA"
        && PecaEtapaHist[StatusHist] = "CONCLUIDO"
    ),
    PecaEtapaHist[NumeroCiclos]
)

-- Average curing duration (minutes)
Tempo Medio Estufa =
AVERAGEX(
    FILTER(
        PecaEtapaHist,
        RELATED(Etapas[TipoEtapa]) = "ESTUFA"
        && PecaEtapaHist[StatusHist] = "CONCLUIDO"
    ),
    PecaEtapaHist[DuracaoMinutos]
)
```

## Pause Analysis

```DAX
-- Total pause time per stage
Tempo Total Pausas =
CALCULATE(
    SUMX(Pausas, Pausas[DuracaoMinutos]),
    TREATAS(VALUES(PecaEtapaHist[ID]), Pausas[PecaEtapaHist])
)

-- Pause count by reason
Pausas por Motivo =
COUNTROWS(Pausas)

-- Effective production time = Duration - Pauses
Tempo Efetivo =
[Tempo Medio Etapa] - [Tempo Total Pausas]
```

## Worker Productivity

```DAX
-- Tasks completed per worker (today)
Tarefas Concluidas Operador =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "CONCLUIDO",
    PecaEtapaHist[FimTimestamp].[Date] = TODAY()
)

-- Average task duration per worker
Tempo Medio Operador =
AVERAGEX(
    FILTER(PecaEtapaHist, PecaEtapaHist[StatusHist] = "CONCLUIDO"),
    PecaEtapaHist[DuracaoMinutos]
)
```

## Time Intelligence

```DAX
-- Completed MTD
Concluidas MTD =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "CONCLUIDO",
    DATESMTD(dCalendar[Date])
)

-- Completed Previous Month
Concluidas Mes Anterior =
CALCULATE(
    COUNTROWS(PecaEtapaHist),
    PecaEtapaHist[StatusHist] = "CONCLUIDO",
    DATEADD(dCalendar[Date], -1, MONTH)
)

-- MoM Growth
Crescimento MoM =
DIVIDE(
    [Concluidas MTD] - [Concluidas Mes Anterior],
    [Concluidas Mes Anterior],
    0
)
```

## Report Pages (suggested)
1. **Visao Geral** — KPI cards (OPs ativas, atrasadas, lead time, pontualidade)
2. **Fluxo de Producao** — Pipeline by Fase, queue per Etapa, bottleneck heatmap
3. **Trilhas Paralelas** — Fase 4 track status per OP (which tracks done, which pending)
4. **Eficiencia** — Time per stage vs target, trend charts, outliers
5. **Atrasos** — Overdue OPs, days overdue, approaching deadline
6. **Pausas & Problemas** — Pause reasons breakdown, problem log
7. **Operadores** — Tasks per worker, average time, productivity ranking
