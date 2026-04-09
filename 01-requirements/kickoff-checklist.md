# Kickoff Checklist — Leandro Dias Project

## Antes de enviar mensagem ao cliente (HOJE)
- [x] Estrutura de pastas do projeto criada
- [x] Mensagem de kickoff em PT preparada → `10-client-messages/01-kickoff-message-PT.md`
- [x] Solicitação de TI em PT preparada → `10-client-messages/02-solicitacao-TI-PT.md`
- [x] Modelo de dados desenhado → `02-design/01-data-model.md`
- [x] Script SharePoint Lists pronto → `03-sharepoint-schema/create-lists.ps1`
- [x] Seed Etapas pronto → `03-sharepoint-schema/seed-etapas.ps1`
- [x] Power Fx snippets prontos → `07-powerfx-snippets/operator-app-formulas.md`
- [x] Especificação dos Flows pronta → `06-flows-docs/flows-specification.md`
- [x] DAX measures prontos → `05-powerbi/dax-measures.md`
- [x] Setup script pronto → `09-scripts/setup-environment.ps1`
- [ ] Instalar Power Platform CLI: `winget install Microsoft.PowerPlatformCLI`
- [ ] Instalar PnP.PowerShell: `Install-Module PnP.PowerShell -Scope CurrentUser`
- [ ] Verificar Power BI Desktop instalado e atualizado
- [ ] Preparar e-mail/ID pessoal para receber Guest invite
- [ ] Criar repositório Git privado do projeto

## Amanhã — Reunião com cliente
- [ ] Enviar mensagem de kickoff (arquivo 01)
- [ ] Enviar solicitação de TI (arquivo 02) com meu e-mail preenchido
- [ ] Coletar respostas das 8 perguntas de negócio
- [ ] Confirmar dia de início oficial (D-Day)
- [ ] Obter contato direto do TI do cliente

## Day 1 após acesso liberado
- [ ] Aceitar Guest invite
- [ ] Verificar licenças atribuídas (Power Apps Premium, Power BI Pro)
- [ ] Acessar Power Platform Admin Center, confirmar ambiente `Producao-DEV`
- [ ] Rodar `setup-environment.ps1` com URLs reais
- [ ] Conectar no site SharePoint via PnP
- [ ] Rodar `create-lists.ps1`
- [ ] Rodar `seed-etapas.ps1` (ajustar etapas reais antes)
- [ ] Criar solução no Power Platform: `pac solution init`
- [ ] Criar primeiro Canvas App vazio no ambiente DEV
- [ ] Commit inicial no Git

## Week 1 Deliverables
- [ ] Modelo de dados validado com cliente
- [ ] Todas as SharePoint Lists criadas e populadas com dados de teste
- [ ] Canvas App do operador — telas principais (Fila, Detalhe, Producao)
- [ ] Power Fx Iniciar/Concluir funcional
- [ ] Flow 2 (transicao de etapa) funcional
- [ ] Demo gravada para revisao do cliente
