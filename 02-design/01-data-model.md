# Modelo de Dados — Sistema de Produção

## ERD (Mermaid)

```mermaid
erDiagram
    CLIENTES ||--o{ PEDIDOS : "faz"
    PEDIDOS ||--|{ PECAS : "contém"
    PRODUTOS ||--o{ PECAS : "define"
    PRODUTOS ||--|{ BOM : "tem"
    MATERIAIS ||--o{ BOM : "compõe"
    PECAS ||--|{ PECAS_ETAPAS_HIST : "percorre"
    ETAPAS ||--o{ PECAS_ETAPAS_HIST : "registra"
    USUARIOS ||--o{ USUARIOS_ETAPAS : "atribuído"
    ETAPAS ||--o{ USUARIOS_ETAPAS : "possui"
    USUARIOS ||--o{ PECAS_ETAPAS_HIST : "executa"
    MATERIAIS ||--o{ MOVIMENTO_ESTOQUE : "movimenta"

    CLIENTES {
        int ID PK
        string Nome
        string Email
        string Telefone
    }
    PEDIDOS {
        int ID PK
        int ClienteID FK
        date DataRecebimento
        date PrazoEntrega
        string Status
        string Prioridade
        string Observacoes
    }
    PRODUTOS {
        int ID PK
        string Codigo
        string Nome
        string Descricao
    }
    PECAS {
        int ID PK
        int PedidoID FK
        int ProdutoID FK
        int Quantidade
        string StatusAtual
        int EtapaAtualID FK
        datetime InicioProducao
        datetime FimProducao
    }
    ETAPAS {
        int ID PK
        string Nome
        int Ordem
        decimal TempoMedioMinutos
        decimal TempoMetaMinutos
    }
    PECAS_ETAPAS_HIST {
        int ID PK
        int PecaID FK
        int EtapaID FK
        int UsuarioID FK
        datetime InicioTimestamp
        datetime FimTimestamp
        decimal DuracaoMinutos
        string Status
        string Observacao
    }
    MATERIAIS {
        int ID PK
        string Codigo
        string Nome
        string Unidade
        decimal QuantidadeAtual
        decimal QuantidadeMinima
    }
    BOM {
        int ID PK
        int ProdutoID FK
        int MaterialID FK
        decimal QuantidadePorUnidade
    }
    USUARIOS {
        int ID PK
        string Email
        string Nome
        string Papel
    }
    USUARIOS_ETAPAS {
        int ID PK
        int UsuarioID FK
        int EtapaID FK
    }
    MOVIMENTO_ESTOQUE {
        int ID PK
        int MaterialID FK
        decimal Quantidade
        string Tipo
        datetime Data
        int PecaID FK
    }
```

## Listas SharePoint (1:1 com entidades)

| Lista | Descrição | Tamanho estimado |
|---|---|---|
| `Clientes` | Cadastro de clientes | Pequeno |
| `Produtos` | Catálogo de produtos | Pequeno |
| `Materiais` | Estoque de materiais | Pequeno |
| `BOM` | Lista de materiais por produto | Médio |
| `Etapas` | Master de etapas de produção | Muito pequeno |
| `Pedidos` | Cabeçalho de pedidos | Médio |
| `Pecas` | Itens de pedido (linhas) | Grande |
| `PecasEtapasHist` | Histórico de cada peça em cada etapa (CORE) | Muito grande |
| `Usuarios` | Usuários do sistema | Pequeno |
| `UsuariosEtapas` | Mapping usuário ↔ etapa | Pequeno |
| `MovimentoEstoque` | Histórico de entrada/saída de materiais | Grande |

## State Machine

### Pedido.Status
```
NOVO → PLANEJADO → EM_PRODUCAO → CONCLUIDO → EXPEDIDO
                        ↓
              PAUSADO / CANCELADO
```

### Peca.StatusAtual
```
AGUARDANDO_MATERIAL → AGUARDANDO → EM_ANDAMENTO → CONCLUIDA
                                        ↓
                                    PROBLEMA
```

### PecasEtapasHist.Status
```
AGUARDANDO → EM_ANDAMENTO → CONCLUIDO
                  ↓
              PROBLEMA (requer Observacao)
```

## Regras de Integridade

1. Uma Peça existe em apenas uma Etapa "EM_ANDAMENTO" por vez
2. Não é possível CONCLUIR sem ter INICIADO (para garantir timestamp)
3. Etapas seguem a ordem definida em `Etapas.Ordem` (sem pular)
4. Timestamps são sempre do servidor (Now() avaliado no Flow, não no app)
5. Status PROBLEMA requer campo Observacao preenchido
6. Materiais são reservados no planejamento e baixados na conclusão da primeira etapa
7. Etapas concluídas são imutáveis (exceto override com auditoria)
