# DAX Measures — Power BI Dashboard Produção

Copiar e colar no Power BI Desktop após conectar as listas SharePoint.

## Tabelas esperadas
- `Pedidos`, `Pecas`, `PecasEtapasHist`, `Etapas`, `Clientes`, `Produtos`, `Materiais`
- Tabela calendário: `dCalendar` (criar via DAX)

## Calendário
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

## KPIs Principais

```DAX
-- Pedidos em Andamento
Pedidos Em Andamento =
CALCULATE(
    DISTINCTCOUNT(Pedidos[ID]),
    Pedidos[StatusPedido] IN {"PLANEJADO", "EM_PRODUCAO"}
)

-- Pecas Concluidas Hoje
Pecas Concluidas Hoje =
CALCULATE(
    COUNTROWS(Pecas),
    Pecas[StatusPeca] = "CONCLUIDA",
    DATESBETWEEN(dCalendar[Date], TODAY(), TODAY())
)

-- Lead Time Medio (dias)
Lead Time Medio =
AVERAGEX(
    FILTER(Pedidos, Pedidos[StatusPedido] = "EXPEDIDO"),
    DATEDIFF(Pedidos[DataRecebimento], Pedidos[DataExpedicao], DAY)
)

-- Taxa de Atraso
Taxa de Atraso =
DIVIDE(
    CALCULATE(
        COUNTROWS(Pedidos),
        Pedidos[DataExpedicao] > Pedidos[PrazoEntrega]
    ),
    CALCULATE(COUNTROWS(Pedidos), Pedidos[StatusPedido] = "EXPEDIDO"),
    0
)

-- Pecas em Atraso (em andamento alem do prazo)
Pecas em Atraso =
CALCULATE(
    COUNTROWS(PecasEtapasHist),
    PecasEtapasHist[StatusHist] = "EM_ANDAMENTO",
    FILTER(
        PecasEtapasHist,
        DATEDIFF(PecasEtapasHist[InicioTimestamp], NOW(), MINUTE)
            > RELATED(Etapas[TempoMedioMin]) * 2
    )
)
```

## Tempo por Etapa

```DAX
-- Tempo Medio por Etapa (minutos)
Tempo Medio Etapa =
AVERAGEX(
    FILTER(PecasEtapasHist, PecasEtapasHist[StatusHist] = "CONCLUIDO"),
    PecasEtapasHist[DuracaoMinutos]
)

-- Desvio Padrao por Etapa
Desvio Padrao Etapa =
STDEV.P(
    FILTER(PecasEtapasHist, PecasEtapasHist[StatusHist] = "CONCLUIDO")[DuracaoMinutos]
)

-- Aderencia a Meta
Aderencia Meta =
DIVIDE(
    [Tempo Medio Etapa],
    SELECTEDVALUE(Etapas[TempoMetaMin]),
    0
)
```

## Gargalo

```DAX
-- Fila Atual por Etapa
Fila Atual =
CALCULATE(
    COUNTROWS(PecasEtapasHist),
    PecasEtapasHist[StatusHist] = "AGUARDANDO"
)

-- Fila Media Historica (ultimos 30 dias)
Fila Media Historica =
CALCULATE(
    AVERAGEX(
        VALUES(dCalendar[Date]),
        [Fila Atual]
    ),
    DATESINPERIOD(dCalendar[Date], TODAY(), -30, DAY)
)

-- Flag de Gargalo
Flag Gargalo =
IF([Fila Atual] > [Fila Media Historica] * 1.5, "🔴 GARGALO", "🟢 OK")
```

## Time Intelligence

```DAX
Pecas Concluidas MTD =
CALCULATE(
    COUNTROWS(Pecas),
    Pecas[StatusPeca] = "CONCLUIDA",
    DATESMTD(dCalendar[Date])
)

Pecas Concluidas Mes Anterior =
CALCULATE(
    COUNTROWS(Pecas),
    Pecas[StatusPeca] = "CONCLUIDA",
    DATEADD(dCalendar[Date], -1, MONTH)
)

Crescimento MoM =
DIVIDE(
    [Pecas Concluidas MTD] - [Pecas Concluidas Mes Anterior],
    [Pecas Concluidas Mes Anterior],
    0
)
```

## Row-Level Security

```DAX
-- Role: Operador (ve apenas sua etapa)
[UsuarioEmail] = USERPRINCIPALNAME()

-- Role: Gestor (ve tudo, sem filtro)
```

## Páginas sugeridas do relatório
1. **Visão Geral** — KPIs, pedidos ativos, lead time
2. **Fluxo de Produção** — fila por etapa, gargalos, heatmap
3. **Eficiência** — tempo médio vs meta, tendências, outliers
4. **Atrasos & Problemas** — lista de atrasos, pedidos fora do prazo
5. **Estoque** — níveis, alertas, consumo
