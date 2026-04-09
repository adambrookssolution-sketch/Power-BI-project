# =====================================================================
# SharePoint Lists Provisioning Script
# Project: Digitalizacao da Producao - Leandro Dias
# Requires: PnP.PowerShell module
#   Install-Module PnP.PowerShell -Scope CurrentUser
# Usage:
#   Connect-PnPOnline -Url "https://<tenant>.sharepoint.com/sites/Producao-Sistema" -Interactive
#   .\create-lists.ps1
# =====================================================================

Write-Host "Creating SharePoint Lists for Production System..." -ForegroundColor Cyan

# ---------- 1. Etapas (Master) ----------
Add-PnPList -Title "Etapas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Etapas" -DisplayName "Ordem" -InternalName "Ordem" -Type Number -AddToDefaultView
Add-PnPField -List "Etapas" -DisplayName "TempoMedioMin" -InternalName "TempoMedioMin" -Type Number
Add-PnPField -List "Etapas" -DisplayName "TempoMetaMin" -InternalName "TempoMetaMin" -Type Number
Add-PnPField -List "Etapas" -DisplayName "Ativo" -InternalName "Ativo" -Type Boolean

# ---------- 2. Clientes ----------
Add-PnPList -Title "Clientes" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Clientes" -DisplayName "Email" -InternalName "Email" -Type Text
Add-PnPField -List "Clientes" -DisplayName "Telefone" -InternalName "Telefone" -Type Text
Add-PnPField -List "Clientes" -DisplayName "CNPJ" -InternalName "CNPJ" -Type Text

# ---------- 3. Produtos ----------
Add-PnPList -Title "Produtos" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Produtos" -DisplayName "Codigo" -InternalName "Codigo" -Type Text -AddToDefaultView
Add-PnPField -List "Produtos" -DisplayName "Descricao" -InternalName "Descricao" -Type Note

# ---------- 4. Materiais ----------
Add-PnPList -Title "Materiais" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Materiais" -DisplayName "Codigo" -InternalName "Codigo" -Type Text -AddToDefaultView
Add-PnPField -List "Materiais" -DisplayName "Unidade" -InternalName "Unidade" -Type Text
Add-PnPField -List "Materiais" -DisplayName "QuantidadeAtual" -InternalName "QuantidadeAtual" -Type Number -AddToDefaultView
Add-PnPField -List "Materiais" -DisplayName "QuantidadeMinima" -InternalName "QuantidadeMinima" -Type Number

# ---------- 5. BOM ----------
Add-PnPList -Title "BOM" -Template GenericList -OnQuickLaunch
Add-PnPField -List "BOM" -DisplayName "Produto" -InternalName "Produto" -Type Lookup -AddToDefaultView
Add-PnPField -List "BOM" -DisplayName "Material" -InternalName "Material" -Type Lookup -AddToDefaultView
Add-PnPField -List "BOM" -DisplayName "QuantidadePorUnidade" -InternalName "QuantidadePorUnidade" -Type Number

# ---------- 6. Pedidos ----------
Add-PnPList -Title "Pedidos" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Pedidos" -DisplayName "NumeroPedido" -InternalName "NumeroPedido" -Type Text -AddToDefaultView
Add-PnPField -List "Pedidos" -DisplayName "Cliente" -InternalName "Cliente" -Type Lookup -AddToDefaultView
Add-PnPField -List "Pedidos" -DisplayName "DataRecebimento" -InternalName "DataRecebimento" -Type DateTime -AddToDefaultView
Add-PnPField -List "Pedidos" -DisplayName "PrazoEntrega" -InternalName "PrazoEntrega" -Type DateTime -AddToDefaultView
$statusXml = "<Field Type='Choice' Name='StatusPedido' DisplayName='StatusPedido' Format='Dropdown'><CHOICES><CHOICE>NOVO</CHOICE><CHOICE>PLANEJADO</CHOICE><CHOICE>EM_PRODUCAO</CHOICE><CHOICE>CONCLUIDO</CHOICE><CHOICE>EXPEDIDO</CHOICE><CHOICE>PAUSADO</CHOICE><CHOICE>CANCELADO</CHOICE></CHOICES><Default>NOVO</Default></Field>"
Add-PnPFieldFromXml -List "Pedidos" -FieldXml $statusXml
$priXml = "<Field Type='Choice' Name='Prioridade' DisplayName='Prioridade' Format='Dropdown'><CHOICES><CHOICE>BAIXA</CHOICE><CHOICE>NORMAL</CHOICE><CHOICE>ALTA</CHOICE><CHOICE>URGENTE</CHOICE></CHOICES><Default>NORMAL</Default></Field>"
Add-PnPFieldFromXml -List "Pedidos" -FieldXml $priXml
Add-PnPField -List "Pedidos" -DisplayName "Observacoes" -InternalName "Observacoes" -Type Note

# ---------- 7. Pecas ----------
Add-PnPList -Title "Pecas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Pecas" -DisplayName "Pedido" -InternalName "Pedido" -Type Lookup -AddToDefaultView
Add-PnPField -List "Pecas" -DisplayName "Produto" -InternalName "Produto" -Type Lookup -AddToDefaultView
Add-PnPField -List "Pecas" -DisplayName "Quantidade" -InternalName "Quantidade" -Type Number -AddToDefaultView
Add-PnPField -List "Pecas" -DisplayName "EtapaAtual" -InternalName "EtapaAtual" -Type Lookup -AddToDefaultView
$pecaStatusXml = "<Field Type='Choice' Name='StatusPeca' DisplayName='StatusPeca' Format='Dropdown'><CHOICES><CHOICE>AGUARDANDO_MATERIAL</CHOICE><CHOICE>AGUARDANDO</CHOICE><CHOICE>EM_ANDAMENTO</CHOICE><CHOICE>CONCLUIDA</CHOICE><CHOICE>PROBLEMA</CHOICE></CHOICES><Default>AGUARDANDO</Default></Field>"
Add-PnPFieldFromXml -List "Pecas" -FieldXml $pecaStatusXml
Add-PnPField -List "Pecas" -DisplayName "InicioProducao" -InternalName "InicioProducao" -Type DateTime
Add-PnPField -List "Pecas" -DisplayName "FimProducao" -InternalName "FimProducao" -Type DateTime

# ---------- 8. PecasEtapasHist (CORE) ----------
Add-PnPList -Title "PecasEtapasHist" -Template GenericList -OnQuickLaunch
Add-PnPField -List "PecasEtapasHist" -DisplayName "Peca" -InternalName "Peca" -Type Lookup -AddToDefaultView
Add-PnPField -List "PecasEtapasHist" -DisplayName "Etapa" -InternalName "Etapa" -Type Lookup -AddToDefaultView
Add-PnPField -List "PecasEtapasHist" -DisplayName "UsuarioExecutor" -InternalName "UsuarioExecutor" -Type User
Add-PnPField -List "PecasEtapasHist" -DisplayName "InicioTimestamp" -InternalName "InicioTimestamp" -Type DateTime -AddToDefaultView
Add-PnPField -List "PecasEtapasHist" -DisplayName "FimTimestamp" -InternalName "FimTimestamp" -Type DateTime -AddToDefaultView
Add-PnPField -List "PecasEtapasHist" -DisplayName "DuracaoMinutos" -InternalName "DuracaoMinutos" -Type Number
$histStatusXml = "<Field Type='Choice' Name='StatusHist' DisplayName='StatusHist' Format='Dropdown'><CHOICES><CHOICE>AGUARDANDO</CHOICE><CHOICE>EM_ANDAMENTO</CHOICE><CHOICE>CONCLUIDO</CHOICE><CHOICE>PROBLEMA</CHOICE></CHOICES><Default>AGUARDANDO</Default></Field>"
Add-PnPFieldFromXml -List "PecasEtapasHist" -FieldXml $histStatusXml
Add-PnPField -List "PecasEtapasHist" -DisplayName "Observacao" -InternalName "Observacao" -Type Note

# ---------- 9. UsuariosEtapas ----------
Add-PnPList -Title "UsuariosEtapas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "UsuariosEtapas" -DisplayName "Usuario" -InternalName "Usuario" -Type User -AddToDefaultView
Add-PnPField -List "UsuariosEtapas" -DisplayName "Etapa" -InternalName "Etapa" -Type Lookup -AddToDefaultView

# ---------- 10. MovimentoEstoque ----------
Add-PnPList -Title "MovimentoEstoque" -Template GenericList -OnQuickLaunch
Add-PnPField -List "MovimentoEstoque" -DisplayName "Material" -InternalName "Material" -Type Lookup -AddToDefaultView
Add-PnPField -List "MovimentoEstoque" -DisplayName "Quantidade" -InternalName "Quantidade" -Type Number -AddToDefaultView
$tipoXml = "<Field Type='Choice' Name='TipoMov' DisplayName='TipoMov' Format='Dropdown'><CHOICES><CHOICE>ENTRADA</CHOICE><CHOICE>SAIDA</CHOICE><CHOICE>RESERVA</CHOICE><CHOICE>AJUSTE</CHOICE></CHOICES></Field>"
Add-PnPFieldFromXml -List "MovimentoEstoque" -FieldXml $tipoXml
Add-PnPField -List "MovimentoEstoque" -DisplayName "Peca" -InternalName "Peca" -Type Lookup

Write-Host "`nAll lists created successfully!" -ForegroundColor Green
Write-Host "Next step: run seed-etapas.ps1 to populate stage master data." -ForegroundColor Yellow
