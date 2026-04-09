# Projeto: Digitalização da Produção — Leandro Dias

**Cliente:** Leandro Dias (Brasil) via Workana
**Valor:** USD 2,048.62 (R$ 10.000) — escrow funded
**Timeline:** 5 semanas
**Stack:** Power Apps + Power Automate + Power BI + SharePoint + Teams

## Estrutura de Pastas

| Pasta | Conteúdo |
|---|---|
| `01-requirements/` | Requisitos, perguntas abertas, checklist de kickoff |
| `02-design/` | Modelo de dados, ERD, diagramas de workflow |
| `03-sharepoint-schema/` | Scripts PnP PowerShell para criar as listas |
| `04-solutions/` | Soluções Power Platform exportadas (dev/prod) |
| `05-powerbi/` | .pbix + DAX measures |
| `06-flows-docs/` | Especificação dos Power Automate Flows |
| `07-powerfx-snippets/` | Fórmulas Power Fx reutilizáveis |
| `08-deliverables/` | Manuais, documentação de handover |
| `09-scripts/` | Scripts utilitários (setup, deploy) |
| `10-client-messages/` | Mensagens e templates para o cliente |

## Quick Start

1. Enviar mensagens ao cliente (pasta `10-client-messages/`)
2. Aguardar acesso ao tenant
3. Rodar `09-scripts/setup-environment.ps1`
4. Rodar `03-sharepoint-schema/create-lists.ps1`
5. Começar desenvolvimento no ambiente `Producao-DEV`
