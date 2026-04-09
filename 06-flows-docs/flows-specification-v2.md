# Power Automate Flows — Specification v2

All flows use SharePoint as data source. Notifications via Outlook Email (NOT Teams).
Client does not use Teams or SharePoint actively — notifications go to email only.

---

## Flow 1: `flw-nova-op-notificacao`
**Type:** Automated
**Trigger:** When an item is created — List `OrdemProducao`

**Actions:**
1. Get item: Pedido (via lookup) → get Cliente
2. Send email (V2) — Outlook connector
   - To: PCP email (from Usuarios where Papel = PCP)
   - Subject: `Nova OP #@{Rastreabilidade} - @{Descricao}`
   - Body:
     ```
     Nova Ordem de Producao registrada.

     Rastreabilidade: @{Rastreabilidade}
     Cliente: @{Cliente.Title}
     Descricao: @{Descricao}
     Quantidade: @{Quantidade}
     Prazo de Entrega: @{PrazoEntregaOP}
     Prioridade: @{Prioridade}

     Acesse o sistema para iniciar o planejamento.
     ```

---

## Flow 2: `flw-transicao-etapa` (CORE)
**Type:** Automated
**Trigger:** When an item is created or modified — List `PecaEtapaHist`
**Trigger condition:** `@equals(triggerOutputs()?['body/StatusHist/Value'], 'CONCLUIDO')`

**Actions:**
1. Get current Etapa → get FaseID, TrilhaID, OrdemDentroFase
2. **Check: is this a parallel Fase (Fase 4)?**

### Branch A: Non-parallel Fase (1,2,3,5,6,7,8)
3a. Get items from Etapas: filter `Fase eq currentFase AND OrdemDentroFase gt currentOrdem`, top 1, order by OrdemDentroFase asc
4a. **Next etapa exists in same Fase?**
   - YES: Create PecaEtapaHist (AGUARDANDO) for next etapa. Notify assigned workers.
   - NO: **Fase complete.** Get next Fase (Ordem + 1).
     - Next Fase exists?
       - YES and next Fase is FABRICACAO_COMPONENTES (parallel):
         → Create PecaEtapaHist for FIRST etapa of EACH Trilha (6 records, all AGUARDANDO)
       - YES and next Fase is NOT parallel:
         → Create PecaEtapaHist for first etapa of next Fase
       - NO (last Fase): Mark Peca as CONCLUIDA, check if all Pecas of OP are done → mark OP CONCLUIDA

### Branch B: Parallel Fase (Fase 4 — FABRICACAO_COMPONENTES)
3b. Get current Trilha → get last Etapa in this Trilha
4b. **Is the completed etapa the LAST in its Trilha?**
   - NO: Get next etapa in same Trilha → Create PecaEtapaHist (AGUARDANDO)
   - YES: **This Trilha is done.** Check ALL Trilhas:
     - Get all Trilhas for this Fase
     - For each Trilha: check if last Etapa has a CONCLUIDO PecaEtapaHist for this Peca
     - **ALL Trilhas done?**
       - NO: Do nothing (other tracks still in progress)
       - YES: → Advance to Fase 5 (SUBMONTAGEM) — create first PecaEtapaHist

5. Update Peca.FaseAtualID
6. Notify assigned workers for new etapa via email

---

## Flow 3: `flw-detector-atraso`
**Type:** Scheduled (Recurrence)
**Frequency:** Every 2 hours, business hours only (08:00-18:00 BRT, Mon-Fri)

**Actions:**
1. Get items from PecaEtapaHist: filter `StatusHist eq 'EM_ANDAMENTO'`
2. Apply to each:
   a. Calculate current duration: `div(sub(ticks(utcNow()), ticks(item.InicioTimestamp)), 600000000)` (minutes)
   b. Get Etapa → TempoMedioMin
   c. Condition: current duration > TempoMedioMin * 2
      - YES:
        - Get OrdemProducao via Peca
        - Send email to Gestor:
          ```
          ATRASO DETECTADO

          OP: @{Rastreabilidade}
          Etapa: @{Etapa.Title}
          Tempo atual: @{duracao} min (media: @{TempoMedioMin} min)
          Operador: @{UsuarioExecutor.Title}

          Verificar situacao.
          ```

---

## Flow 4: `flw-detector-gargalo`
**Type:** Scheduled
**Frequency:** Every 4 hours

**Actions:**
1. Get items from Etapas (Ativo = true, TipoEtapa = OPERACIONAL)
2. Apply to each etapa:
   a. Count PecaEtapaHist where Etapa = this AND StatusHist = AGUARDANDO
   b. Compare against threshold (configurable, default = 5 items in queue)
   c. If count > threshold:
      - Send email to Gestor:
        ```
        POSSIVEL GARGALO

        Etapa: @{etapa.Title}
        Fase: @{etapa.Fase.Title}
        Pecas em fila: @{count}
        Limite: @{threshold}

        Verificar alocacao de recursos.
        ```

---

## Flow 5: `flw-op-concluida-notificacao`
**Type:** Automated
**Trigger:** When OrdemProducao.StatusOP is modified to CONCLUIDA

**Actions:**
1. Get Pedido → get Cliente
2. Send email to Comercial role:
   ```
   OP CONCLUIDA

   Rastreabilidade: @{Rastreabilidade}
   Cliente: @{Cliente.Title}
   Descricao: @{Descricao}

   Pedido pronto para expedicao.
   ```
3. Optionally send email to Client (if client email configured):
   ```
   Prezado @{Cliente.Contato},

   Seu pedido @{Rastreabilidade} foi concluido e esta pronto para entrega.
   Prazo previsto de entrega: @{PrazoEntregaOP}

   Em caso de duvidas, entre em contato.

   Atenciosamente,
   WOD Industria
   ```

---

## Flow 6: `flw-pausa-notificacao`
**Type:** Automated
**Trigger:** When an item is created — List `Pausas`

**Actions:**
1. Get PecaEtapaHist → get Etapa, Peca → get OrdemProducao
2. Send email to Gestor:
   ```
   PAUSA REGISTRADA

   OP: @{Rastreabilidade}
   Etapa: @{Etapa.Title}
   Motivo: @{Motivo}
   Descricao: @{Descricao}
   Inicio da pausa: @{InicioPausa}

   @{if Motivo = AUSENCIA: "Operador ausente. Necessario transferir tarefa."}
   @{if Motivo = MANUTENCAO: "Maquina em manutencao. Verificar previsao de reparo."}
   ```

---

## Flow 7: `flw-prazo-alerta`
**Type:** Scheduled
**Frequency:** Daily at 08:00 BRT

**Actions:**
1. Get items from OrdemProducao: filter `StatusOP ne 'CONCLUIDA' AND StatusOP ne 'CANCELADA'`
2. Apply to each:
   a. Calculate days until PrazoEntregaOP
   b. Conditions:
      - <= 3 days and status still EM_PRODUCAO: send URGENT email
      - <= 7 days: send WARNING email
      - Past due: send OVERDUE email
   c. Send to Gestor + Comercial:
     ```
     ALERTA DE PRAZO

     OP: @{Rastreabilidade}
     Cliente: @{Cliente.Title}
     Prazo: @{PrazoEntregaOP}
     Status atual: @{StatusOP}
     Fase atual: @{FaseAtual}
     Dias restantes: @{daysLeft}

     @{if overdue: "PEDIDO ATRASADO — acao imediata necessaria."}
     ```

---

## Error Handling Pattern (apply to ALL flows)

Wrap critical actions in Scope:
- **Try Scope**: main actions
- **Catch Scope**: Configure run after = failed, skipped, timed out
  - Send email to admin/developer with error details
  - Terminate with status Failed


## Connector Summary

| Connector | Usage | License |
|---|---|---|
| SharePoint | All data operations | Included in M365 |
| Office 365 Outlook | Email notifications | Included in M365 |
| Office 365 Users | Get user profiles | Included in M365 |
| Schedule | Recurrence triggers | Included |

**NO premium connectors required** — all standard connectors, no additional cost.
