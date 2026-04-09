# Power Automate Flows — Especificação

Todos os flows usam SharePoint como fonte de dados e Teams como canal de notificação.

---

## Flow 1: `flw-novo-pedido-notificacao`
**Tipo:** Automated
**Trigger:** `When an item is created` — Lista `Pedidos`

**Ações:**
1. `Get item` → Cliente (via lookup)
2. `Post message in a chat or channel` (Teams)
   - Canal: `#producao-alertas`
   - Mensagem:
     ```
     📦 Novo Pedido #@{triggerOutputs()?['body/NumeroPedido']}
     Cliente: @{outputs('Get_Cliente')?['body/Title']}
     Prazo: @{formatDateTime(triggerOutputs()?['body/PrazoEntrega'], 'dd/MM/yyyy')}
     Status: @{triggerOutputs()?['body/StatusPedido/Value']}
     ```
3. `Send email` → PCP (se configurado)

---

## Flow 2: `flw-peca-transicao-etapa` (CORE)
**Tipo:** Automated
**Trigger:** `When an item is created or modified` — Lista `PecasEtapasHist`
**Trigger condition:** `@equals(triggerOutputs()?['body/StatusHist/Value'], 'CONCLUIDO')`

**Ações:**
1. `Get item` — buscar Etapa atual (lookup) para obter `Ordem`
2. `Get items` — Lista `Etapas`, filter `Ordem gt @{etapa_atual.Ordem}`, top 1, order by `Ordem asc`
3. `Condition` — próxima etapa existe?
   - **YES (branch):**
     a. `Create item` em `PecasEtapasHist`:
        ```json
        {
          "Peca": { "Id": <peca_id> },
          "Etapa": { "Id": <proxima_etapa_id> },
          "StatusHist": { "Value": "AGUARDANDO" }
        }
        ```
     b. `Update item` em `Pecas`: `EtapaAtual = proxima_etapa`, `StatusPeca = AGUARDANDO`
     c. `Get items` em `UsuariosEtapas` para encontrar responsáveis pela próxima etapa
     d. `Apply to each usuario` → `Post message to user` no Teams:
        ```
        🔔 Nova peca na sua fila
        Pedido: #@{...}
        Produto: @{...}
        Etapa: @{proxima_etapa.Title}
        ```
   - **NO (branch — última etapa):**
     a. `Update item` em `Pecas`: `StatusPeca = CONCLUIDA`, `FimProducao = utcNow()`
     b. `Get items` em `Pecas` filter `Pedido eq <pedido_id>` → verificar se todas concluídas
     c. Se todas concluídas: `Update item` em `Pedidos` → `StatusPedido = CONCLUIDO`
     d. `Post message` no Teams para o comercial: `✅ Pedido #X pronto para expedicao`

---

## Flow 3: `flw-detector-atraso`
**Tipo:** Scheduled (Recurrence)
**Frequência:** a cada 1 hora, horário comercial (08h–18h BRT)

**Ações:**
1. `Get items` em `PecasEtapasHist`, filter `StatusHist eq 'EM_ANDAMENTO'`
2. `Apply to each`:
   a. Calcular duração atual: `div(sub(ticks(utcNow()), ticks(item.InicioTimestamp)), 600000000)` (em minutos)
   b. `Get item` Etapa → obter `TempoMedioMin`
   c. `Condition`: duração atual > TempoMedioMin * 2
      - YES: `Post message` Teams → gestor:
        ```
        ⚠️ ATRASO DETECTADO
        Peca: #@{item.Peca.Id}
        Etapa: @{etapa.Title}
        Tempo atual: @{duracao} min (media: @{TempoMedioMin})
        ```

---

## Flow 4: `flw-detector-gargalo`
**Tipo:** Scheduled
**Frequência:** a cada 2 horas

**Ações:**
1. `Get items` em `Etapas` (ativas)
2. `Apply to each etapa`:
   a. `Get items` em `PecasEtapasHist` filter `Etapa eq etapa.Id and StatusHist eq 'AGUARDANDO'` → count
   b. Calcular média histórica (últimos 30 dias) — usar `Compose` com expressão
   c. `Condition`: count atual > media * 1.5
      - YES: `Post message` Teams com alerta de gargalo

---

## Flow 5: `flw-estoque-baixo`
**Tipo:** Automated
**Trigger:** `When an item is created or modified` — Lista `Materiais`
**Trigger condition:** `@less(triggerOutputs()?['body/QuantidadeAtual'], triggerOutputs()?['body/QuantidadeMinima'])`

**Ações:**
1. `Send email` → comprador
2. `Post message` Teams → canal `#producao-alertas`
   ```
   📉 Estoque baixo: @{Material.Title}
   Atual: @{QuantidadeAtual} @{Unidade}
   Minimo: @{QuantidadeMinima}
   ```

---

## Flow 6: `flw-reserva-material-planejamento`
**Tipo:** Automated
**Trigger:** Quando Pedido muda de `NOVO` para `PLANEJADO`

**Ações:**
1. `Get items` Pecas do pedido
2. `Apply to each peca`:
   a. `Get items` BOM do produto
   b. `Apply to each material`:
      - Criar `MovimentoEstoque` tipo `RESERVA`
      - Atualizar `Materiais.QuantidadeAtual`

---

## Error Handling Pattern (aplicar em todos os flows)

Envolver ações críticas em `Scope`:
- **Try Scope** → ações principais
- **Catch Scope** → `Configure run after` = failed, skipped, timedout
  - `Post message` Teams para dev/admin com detalhes do erro
  - `Terminate` com status Failed
