# Solicitação de Acessos — Projeto Digitalização da Produção

**Para:** Time de TI / Administrador Microsoft 365
**De:** Gabriel Abaya (Consultor Power Platform)
**Projeto:** Digitalização do fluxo de produção com Power Platform

---

Prezados,

Para iniciar o desenvolvimento do sistema de digitalização da produção com Microsoft Power Platform, solicito os seguintes acessos e configurações no tenant Microsoft 365 da empresa:

## 1. Convite como Guest User (Azure AD B2B)

- E-mail a ser convidado: **rcruzz90@outlook.com**
- Nome: Gabriel Abaya
- Tipo: Guest User (B2B Collaboration)

## 2. Licenças a serem atribuídas

| Licença | Quantidade | Finalidade |
|---|---|---|
| Power Apps Premium (Per User Plan) | 1 | Desenvolvimento de Canvas Apps e uso de conectores premium |
| Power BI Pro | 1 | Publicação de relatórios no workspace |
| Microsoft 365 (qualquer plano com SharePoint e Teams) | 1 | Acesso às ferramentas integradas |

## 3. Ambiente Power Platform dedicado

Solicito a criação (ou me conceder permissão para criar) de um ambiente dedicado ao projeto:

- **Nome:** `Producao-DEV`
- **Região:** Brazil (São Paulo)
- **Tipo:** Production
- **Dataverse:** opcional (definiremos após análise de requisitos)
- **Minha função:** `Environment Admin` + `System Customizer`

> ⚠️ Importante: **não** utilizaremos o Default Environment. O ambiente dedicado é essencial para isolamento, versionamento e deployment futuro em produção.

Posteriormente (semana 4) solicitarei a criação de um segundo ambiente `Producao-PROD` para o deployment final.

## 4. Site SharePoint dedicado

- **Nome:** `Producao-Sistema`
- **Tipo:** Team Site (conectado a um grupo Microsoft 365)
- **Minha permissão:** `Site Owner`
- **Finalidade:** armazenamento dos dados do sistema via SharePoint Lists

## 5. Microsoft Teams

- Criar um canal dedicado, sugestão: `#producao-alertas`
- Meu acesso: membro do canal
- Finalidade: receber notificações automáticas de novos pedidos, atrasos e gargalos via Power Automate

## 6. Verificação de DLP Policies (Data Loss Prevention)

Por favor, confirmar que os seguintes conectores estão classificados como **Business** (não bloqueados) no ambiente `Producao-DEV`:

- SharePoint
- Microsoft Teams
- Office 365 Outlook
- Office 365 Users
- Approvals
- Notifications

Se houver política restritiva, solicito a liberação apenas para o ambiente `Producao-DEV`.

## 7. Contato técnico

Caso haja qualquer dúvida durante a configuração ou durante o desenvolvimento, gostaria de ter um contato direto do time de TI para resolução rápida de eventuais bloqueios de permissão.

---

**Tempo estimado de setup:** 30–60 minutos para um administrador com acesso ao Microsoft 365 Admin Center e Power Platform Admin Center.

**Prazo solicitado:** o mais breve possível — o projeto já está com pagamento aprovado e aguardando apenas esse setup para iniciar.

Fico à disposição para qualquer esclarecimento.

Atenciosamente,
Gabriel Abaya
