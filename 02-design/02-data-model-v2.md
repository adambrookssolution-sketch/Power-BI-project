# Data Model v2 — WOD Production System

## Design Decisions

### 1. Two-tier stage structure (Fase > Etapa)
- **Fase** (Phase): ~8 high-level groups — visible to managers, used in Power BI dashboards
- **Etapa** (Stage): 45+ individual operations — visible to operators, tracked with timestamps
- This allows both granular tracking AND simplified overview

### 2. Parallel tracks via "Track" concept
- Some Fases contain parallel Etapas (e.g., copper segments, mica, hardware fabricated simultaneously)
- A Peca (piece) in a parallel Fase must complete ALL tracks before advancing to next Fase
- Tracked via `Trilha` (Track) field on Etapa

### 3. No inventory / No BOM
- Client explicitly removed from scope
- Tables Materiais, BOM, MovimentoEstoque REMOVED

### 4. Oven curing as configurable stage
- Etapa type = "ESTUFA" (oven)
- Has fields: numero_ciclos (6/8/10/12/14), temperatura
- Duration measured per cycle

### 5. Exception handling
- PecaEtapaHist gets pause/resume with reason codes
- Reasons: ENERGIA (power), MANUTENCAO (machine), AUSENCIA (worker absent), OUTRO (other)

### 6. Worker auth without corporate email
- Usuarios table with PIN field
- Login via employee code + 4-digit PIN on personal phone
- No Azure AD dependency for production workers


## ERD (Mermaid)

```mermaid
erDiagram
    CLIENTES ||--o{ PEDIDOS : "places"
    PEDIDOS ||--|{ ORDEM_PRODUCAO : "generates"
    ORDEM_PRODUCAO ||--|{ PECAS : "contains"
    PECAS ||--|{ PECA_ETAPA_HIST : "progresses through"
    FASES ||--|{ ETAPAS : "groups"
    TRILHAS ||--o{ ETAPAS : "belongs to"
    ETAPAS ||--o{ PECA_ETAPA_HIST : "tracked at"
    USUARIOS ||--o{ PECA_ETAPA_HIST : "executes"
    USUARIOS ||--o{ USUARIO_ETAPAS : "assigned to"
    ETAPAS ||--o{ USUARIO_ETAPAS : "performed by"
    PECA_ETAPA_HIST ||--o{ PAUSAS : "interrupted by"
    ORDEM_PRODUCAO ||--o| DETALHES_TECNICOS : "has"

    CLIENTES {
        int ID PK
        string Nome
        string Email
        string Telefone
        string WhatsApp
        string Contato
    }

    PEDIDOS {
        int ID PK
        int ClienteID FK
        string NumeroPedido
        string PedidoCompraCliente
        date DataRecebimento
        date PrazoEntrega
        choice Status
        string Observacoes
    }

    ORDEM_PRODUCAO {
        int ID PK
        int PedidoID FK
        string Rastreabilidade
        string OSCliente
        string DesenhoNumero
        string Descricao
        int Quantidade
        string Motor
        string Modelo
        string Potencia
        string Tensao
        date PrazoEntrega
        choice Status
        choice Prioridade
        datetime DataAbertura
        datetime DataConclusao
    }

    DETALHES_TECNICOS {
        int ID PK
        int OrdemProducaoID FK
        boolean BandeiraMacica
        boolean AproveitamentoAnel
        boolean AproveitamentoPorca
        boolean AproveitamentoLuva
        boolean AproveitamentoParafusos
        boolean AproveitamentoTirantes
        boolean Bandageado
        boolean ConeDeMica
        boolean SacarDaArmadura
        boolean MontarNaArmadura
        string EscopoFornecimento
        string ObservacoesEngenharia
    }

    FASES {
        int ID PK
        string Nome
        int Ordem
        string Descricao
        boolean Ativo
    }

    TRILHAS {
        int ID PK
        string Nome
        int FaseID FK
        string Descricao
    }

    ETAPAS {
        int ID PK
        string Nome
        int FaseID FK
        int TrilhaID FK
        int OrdemDentroFase
        choice TipoEtapa
        decimal TempoMedioMin
        decimal TempoMetaMin
        boolean Ativo
    }

    PECAS {
        int ID PK
        int OrdemProducaoID FK
        int Quantidade
        choice StatusAtual
        int FaseAtualID FK
        datetime InicioProducao
        datetime FimProducao
    }

    PECA_ETAPA_HIST {
        int ID PK
        int PecaID FK
        int EtapaID FK
        int UsuarioID FK
        datetime InicioTimestamp
        datetime FimTimestamp
        decimal DuracaoMinutos
        choice Status
        string Observacao
        int NumeroCiclos
    }

    PAUSAS {
        int ID PK
        int PecaEtapaHistID FK
        datetime InicioPausa
        datetime FimPausa
        decimal DuracaoMinutos
        choice Motivo
        string Descricao
        int UsuarioTransferidoID FK
    }

    USUARIOS {
        int ID PK
        string Nome
        string CodigoFuncionario
        string PIN
        string Email
        string Telefone
        choice Papel
        boolean Ativo
    }

    USUARIO_ETAPAS {
        int ID PK
        int UsuarioID FK
        int EtapaID FK
    }
```


## Fases (Phases) — Manager View

| Ordem | Fase | Description | Type |
|---|---|---|---|
| 1 | COMERCIAL | Quote, proposal, PO, order opening | Sequential |
| 2 | ENGENHARIA | Technical info, project dev, approval | Sequential |
| 3 | COMPRAS | Raw material procurement | Sequential |
| 4 | FABRICACAO_COMPONENTES | All component fabrication | **PARALLEL** (6 tracks) |
| 5 | SUBMONTAGEM | Soldering flags, bandage on sleeve | Sequential (after all tracks done) |
| 6 | MONTAGEM | Bar+mica assembly, oven curing, mount on hardware, second oven curing | Sequential |
| 7 | ACABAMENTO | Initial QC, lathe, milling, re-tightening, bandage, final machining, finishing | Sequential |
| 8 | QUALIDADE_EXPEDICAO | Final QC, packaging, invoice, delivery | Sequential |


## Etapas (Stages) — Full List

### Fase 1: COMERCIAL
| # | Etapa | Track | Type |
|---|---|---|---|
| 1 | Solicitacao de Orcamento | - | MANUAL |
| 2 | Envio de Ficha Tecnica | - | MANUAL |
| 3 | Envio de Proposta | - | MANUAL |
| 4 | Recebimento PO / Aprovacao | - | MANUAL |
| 5 | Abertura Ordem de Producao | - | MANUAL |
| 6 | Detalhes Tecnicos | - | MANUAL |
| 7 | Escopo de Fornecimento | - | MANUAL |

### Fase 2: ENGENHARIA
| # | Etapa | Track | Type |
|---|---|---|---|
| 8 | Solicitacao Info Tecnica | - | MANUAL |
| 9 | Desenvolvimento Projeto | - | MANUAL |
| 10 | Aprovacao Projeto | - | MANUAL |

### Fase 3: COMPRAS
| # | Etapa | Track | Type |
|---|---|---|---|
| 11 | Compra Materia Prima | - | MANUAL |

### Fase 4: FABRICACAO_COMPONENTES (PARALLEL)
| # | Etapa | Track | Type |
|---|---|---|---|
| 12 | Corte comprimento | Cobre | OPERACIONAL |
| 13 | Usinagem comprimento | Cobre | OPERACIONAL |
| 14 | Rebarba 1 | Cobre | OPERACIONAL |
| 15 | Usinagem angulo | Cobre | OPERACIONAL |
| 16 | Usinagem bandeira | Cobre | OPERACIONAL |
| 17 | Rebarba 2 | Cobre | OPERACIONAL |
| 18 | Lavagem pecas | Cobre | OPERACIONAL |
| 19 | Fabricacao bandeiras cobre | Bandeiras | OPERACIONAL |
| 20 | Fabricacao segmentos mica | Mica | OPERACIONAL |
| 21 | Fabricacao cones mica | Cones | OPERACIONAL |
| 22 | Fabricacao isolacao | Isolacao | OPERACIONAL |
| 23 | Envio jateamento | Ferragens | EXTERNO |
| 24 | Usinagem anel | Ferragens | OPERACIONAL |
| 25 | Usinagem porca | Ferragens | OPERACIONAL |
| 26 | Usinagem luva | Ferragens | OPERACIONAL |

### Fase 5: SUBMONTAGEM
| # | Etapa | Track | Type |
|---|---|---|---|
| 27 | Soldagem bandeiras nos segmentos | - | OPERACIONAL |
| 28 | Aplicacao bandagem na luva | - | OPERACIONAL |

### Fase 6: MONTAGEM
| # | Etapa | Track | Type |
|---|---|---|---|
| 29 | Montagem barra e mica | - | OPERACIONAL |
| 30 | Sazonamento barra e mica (estufa) | - | ESTUFA |
| 31 | Usinagem barra e mica | - | OPERACIONAL |
| 32 | Montagem na ferragem | - | OPERACIONAL |
| 33 | Sazonamento comutador (estufa) | - | ESTUFA |

### Fase 7: ACABAMENTO
| # | Etapa | Track | Type |
|---|---|---|---|
| 34 | Inspecao qualidade inicial | - | INSPECAO |
| 35 | Usinagem torno | - | OPERACIONAL |
| 36 | Fresagem rasgos bandeiras | - | OPERACIONAL |
| 37 | Reaperto | - | OPERACIONAL |
| 38 | Aplicacao bandagem canais | - | OPERACIONAL |
| 39 | Usinagem final | - | OPERACIONAL |
| 40 | Acabamento | - | OPERACIONAL |

### Fase 8: QUALIDADE_EXPEDICAO
| # | Etapa | Track | Type |
|---|---|---|---|
| 41 | Inspecao qualidade final | - | INSPECAO |
| 42 | Embalagem + Etiqueta + Docs | - | OPERACIONAL |
| 43 | Emissao Nota Fiscal | - | ADMINISTRATIVO |
| 44 | Comunicacao ao cliente | - | ADMINISTRATIVO |
| 45 | Entrega / Coleta | - | LOGISTICA |


## Etapa Types (TipoEtapa)
- **MANUAL**: done in PCP/planning app (commercial, engineering)
- **OPERACIONAL**: tracked via operator phone app (Iniciar/Concluir)
- **ESTUFA**: oven curing — configurable cycle count, auto-timer
- **INSPECAO**: quality inspection — requires pass/fail result
- **EXTERNO**: outsourced service (e.g. sandblasting) — track send/receive dates
- **ADMINISTRATIVO**: back-office tasks (invoice, customer communication)
- **LOGISTICA**: delivery tracking


## State Machines

### Pedido.Status
```
ORCAMENTO → PROPOSTA_ENVIADA → APROVADO → EM_PRODUCAO → CONCLUIDO → EXPEDIDO → ENTREGUE
                                                              ↓
                                                    CANCELADO / PAUSADO
```

### OrdemProducao.Status
```
ABERTA → EM_ENGENHARIA → EM_COMPRAS → EM_PRODUCAO → CONCLUIDA → EXPEDIDA
                                            ↓
                                    PAUSADA / CANCELADA
```

### Peca.StatusAtual
```
AGUARDANDO → EM_ANDAMENTO → CONCLUIDA
                  ↓
              PAUSADA / PROBLEMA
```

### PecaEtapaHist.Status
```
AGUARDANDO → EM_ANDAMENTO → CONCLUIDO
                  ↓              ↓
              PAUSADO        PROBLEMA (requer Observacao)
                  ↓
            EM_ANDAMENTO (retomada)
```

### Pausa.Motivo
```
ENERGIA | MANUTENCAO | AUSENCIA | MATERIAL | OUTRO
```


## Parallel Track Logic

### How Fase 4 (FABRICACAO_COMPONENTES) works:

When a Peca enters Fase 4, the system creates PecaEtapaHist records for the FIRST etapa of EACH track simultaneously:
- Track Cobre: Etapa 12 (Corte comprimento) = AGUARDANDO
- Track Bandeiras: Etapa 19 (Fabricacao bandeiras) = AGUARDANDO
- Track Mica: Etapa 20 (Fabricacao segmentos mica) = AGUARDANDO
- Track Cones: Etapa 21 (Fabricacao cones mica) = AGUARDANDO
- Track Isolacao: Etapa 22 (Fabricacao isolacao) = AGUARDANDO
- Track Ferragens: Etapa 23 (Envio jateamento) = AGUARDANDO

Each track progresses independently. When ALL tracks complete their LAST etapa, the Peca automatically advances to Fase 5 (SUBMONTAGEM).

### Completion check formula (Power Automate):
```
For each Trilha in Fase 4:
  Get last Etapa in Trilha (by OrdemDentroFase)
  Check if PecaEtapaHist for that Etapa has Status = CONCLUIDO

If ALL trilhas have last etapa CONCLUIDO:
  → Create first PecaEtapaHist record for Fase 5
  → Update Peca.FaseAtualID = 5
```


## Oven Curing (ESTUFA) Logic

- When operator starts an ESTUFA etapa, they select NumeroCiclos (6, 8, 10, 12, 14)
- Each cycle has a defined duration (to be confirmed with client)
- Total expected time = NumeroCiclos x DuracaoPorCiclo
- Operator marks CONCLUIDO when all cycles are done
- Power BI tracks: actual duration vs expected based on cycles


## Worker Authentication (PIN-based)

Since production workers have no corporate email:
1. Admin creates worker in Usuarios list (Nome, CodigoFuncionario, PIN)
2. Worker opens Canvas App on personal phone
3. Login screen: enter CodigoFuncionario + PIN (4 digits)
4. App filters: LookUp(Usuarios, CodigoFuncionario = input AND PIN = input)
5. If match → Set(varCurrentUser, result) → Navigate to queue
6. No Azure AD required for operators
7. Admin/PCP staff with corporate email can use standard Microsoft login


## Data Integrity Rules

1. A Peca can only have ONE PecaEtapaHist with Status = EM_ANDAMENTO at a time (except in parallel Fase 4 where one per track is allowed)
2. Cannot CONCLUIR without INICIAR (timestamp integrity)
3. Etapas follow OrdemDentroFase within their Fase (no skipping, except admin override)
4. Timestamps are server-side (Now() in Power Automate flow, not in app)
5. Status PROBLEMA requires Observacao
6. PAUSADO requires a Pausa record with Motivo
7. Completed PecaEtapaHist records are immutable (admin override with audit log only)
8. A worker can only have one active EM_ANDAMENTO task at a time
9. When worker is absent (AUSENCIA pause), another worker can resume via TRANSFERIDO
