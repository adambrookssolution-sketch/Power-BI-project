# =====================================================================
# SharePoint Lists Provisioning Script — v2
# Project: WOD Producao — Leandro Dias
# Based on data model v2 (45+ stages, parallel tracks, no inventory)
# Requires: PnP.PowerShell module (run in PowerShell 7 / pwsh)
#   Install-Module PnP.PowerShell -Scope CurrentUser
# Usage:
#   Connect-PnPOnline -Url "https://<tenant>.sharepoint.com/sites/Producao-Sistema" -Interactive
#   .\create-lists-v2.ps1
# =====================================================================

Write-Host "`n=== WOD Production System — SharePoint Lists v2 ===" -ForegroundColor Cyan
Write-Host "Creating 11 lists...`n" -ForegroundColor Cyan

# ---------- 1. Fases (Phase Master) ----------
Write-Host "[1/11] Fases..." -ForegroundColor Yellow
Add-PnPList -Title "Fases" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Fases" -DisplayName "Ordem" -InternalName "Ordem" -Type Number -AddToDefaultView
Add-PnPField -List "Fases" -DisplayName "Descricao" -InternalName "Descricao" -Type Note
Add-PnPField -List "Fases" -DisplayName "Ativo" -InternalName "Ativo" -Type Boolean

# ---------- 2. Trilhas (Track Master) ----------
Write-Host "[2/11] Trilhas..." -ForegroundColor Yellow
Add-PnPList -Title "Trilhas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Trilhas" -DisplayName "Fase" -InternalName "Fase" -Type Lookup -AddToDefaultView
Set-PnPField -List "Trilhas" -Identity "Fase" -Values @{LookupList=(Get-PnPList "Fases").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Trilhas" -DisplayName "Descricao" -InternalName "Descricao" -Type Note

# ---------- 3. Etapas (Stage Master) ----------
Write-Host "[3/11] Etapas..." -ForegroundColor Yellow
Add-PnPList -Title "Etapas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Etapas" -DisplayName "Fase" -InternalName "Fase" -Type Lookup -AddToDefaultView
Set-PnPField -List "Etapas" -Identity "Fase" -Values @{LookupList=(Get-PnPList "Fases").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Etapas" -DisplayName "Trilha" -InternalName "Trilha" -Type Lookup
Set-PnPField -List "Etapas" -Identity "Trilha" -Values @{LookupList=(Get-PnPList "Trilhas").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Etapas" -DisplayName "OrdemDentroFase" -InternalName "OrdemDentroFase" -Type Number -AddToDefaultView
$tipoEtapaXml = "<Field Type='Choice' Name='TipoEtapa' DisplayName='TipoEtapa' Format='Dropdown'><CHOICES><CHOICE>MANUAL</CHOICE><CHOICE>OPERACIONAL</CHOICE><CHOICE>ESTUFA</CHOICE><CHOICE>INSPECAO</CHOICE><CHOICE>EXTERNO</CHOICE><CHOICE>ADMINISTRATIVO</CHOICE><CHOICE>LOGISTICA</CHOICE></CHOICES><Default>OPERACIONAL</Default></Field>"
Add-PnPFieldFromXml -List "Etapas" -FieldXml $tipoEtapaXml
Add-PnPField -List "Etapas" -DisplayName "TempoMedioMin" -InternalName "TempoMedioMin" -Type Number
Add-PnPField -List "Etapas" -DisplayName "TempoMetaMin" -InternalName "TempoMetaMin" -Type Number
Add-PnPField -List "Etapas" -DisplayName "Ativo" -InternalName "Ativo" -Type Boolean

# ---------- 4. Usuarios ----------
Write-Host "[4/11] Usuarios..." -ForegroundColor Yellow
Add-PnPList -Title "Usuarios" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Usuarios" -DisplayName "CodigoFuncionario" -InternalName "CodigoFuncionario" -Type Text -AddToDefaultView
Add-PnPField -List "Usuarios" -DisplayName "PIN" -InternalName "PIN" -Type Text
Add-PnPField -List "Usuarios" -DisplayName "Email" -InternalName "Email" -Type Text
Add-PnPField -List "Usuarios" -DisplayName "Telefone" -InternalName "Telefone" -Type Text
$papelXml = "<Field Type='Choice' Name='Papel' DisplayName='Papel' Format='Dropdown'><CHOICES><CHOICE>OPERADOR</CHOICE><CHOICE>PCP</CHOICE><CHOICE>ENGENHARIA</CHOICE><CHOICE>COMERCIAL</CHOICE><CHOICE>QUALIDADE</CHOICE><CHOICE>COMPRAS</CHOICE><CHOICE>LOGISTICA</CHOICE><CHOICE>GESTOR</CHOICE><CHOICE>ADMIN</CHOICE></CHOICES><Default>OPERADOR</Default></Field>"
Add-PnPFieldFromXml -List "Usuarios" -FieldXml $papelXml
Add-PnPField -List "Usuarios" -DisplayName "Ativo" -InternalName "Ativo" -Type Boolean

# ---------- 5. UsuarioEtapas ----------
Write-Host "[5/11] UsuarioEtapas..." -ForegroundColor Yellow
Add-PnPList -Title "UsuarioEtapas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "UsuarioEtapas" -DisplayName "Usuario" -InternalName "Usuario" -Type Lookup -AddToDefaultView
Set-PnPField -List "UsuarioEtapas" -Identity "Usuario" -Values @{LookupList=(Get-PnPList "Usuarios").Id.ToString(); LookupField="Title"}
Add-PnPField -List "UsuarioEtapas" -DisplayName "Etapa" -InternalName "Etapa" -Type Lookup -AddToDefaultView
Set-PnPField -List "UsuarioEtapas" -Identity "Etapa" -Values @{LookupList=(Get-PnPList "Etapas").Id.ToString(); LookupField="Title"}

# ---------- 6. Clientes ----------
Write-Host "[6/11] Clientes..." -ForegroundColor Yellow
Add-PnPList -Title "Clientes" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Clientes" -DisplayName "Email" -InternalName "Email" -Type Text
Add-PnPField -List "Clientes" -DisplayName "Telefone" -InternalName "Telefone" -Type Text
Add-PnPField -List "Clientes" -DisplayName "WhatsApp" -InternalName "WhatsApp" -Type Text
Add-PnPField -List "Clientes" -DisplayName "Contato" -InternalName "Contato" -Type Text
Add-PnPField -List "Clientes" -DisplayName "CNPJ" -InternalName "CNPJ" -Type Text

# ---------- 7. Pedidos ----------
Write-Host "[7/11] Pedidos..." -ForegroundColor Yellow
Add-PnPList -Title "Pedidos" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Pedidos" -DisplayName "NumeroPedido" -InternalName "NumeroPedido" -Type Text -AddToDefaultView
Add-PnPField -List "Pedidos" -DisplayName "Cliente" -InternalName "Cliente" -Type Lookup -AddToDefaultView
Set-PnPField -List "Pedidos" -Identity "Cliente" -Values @{LookupList=(Get-PnPList "Clientes").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Pedidos" -DisplayName "PedidoCompraCliente" -InternalName "PedidoCompraCliente" -Type Text
Add-PnPField -List "Pedidos" -DisplayName "DataRecebimento" -InternalName "DataRecebimento" -Type DateTime -AddToDefaultView
Add-PnPField -List "Pedidos" -DisplayName "PrazoEntrega" -InternalName "PrazoEntrega" -Type DateTime -AddToDefaultView
$statusPedXml = "<Field Type='Choice' Name='StatusPedido' DisplayName='StatusPedido' Format='Dropdown'><CHOICES><CHOICE>ORCAMENTO</CHOICE><CHOICE>PROPOSTA_ENVIADA</CHOICE><CHOICE>APROVADO</CHOICE><CHOICE>EM_PRODUCAO</CHOICE><CHOICE>CONCLUIDO</CHOICE><CHOICE>EXPEDIDO</CHOICE><CHOICE>ENTREGUE</CHOICE><CHOICE>CANCELADO</CHOICE></CHOICES><Default>ORCAMENTO</Default></Field>"
Add-PnPFieldFromXml -List "Pedidos" -FieldXml $statusPedXml
Add-PnPField -List "Pedidos" -DisplayName "Observacoes" -InternalName "Observacoes" -Type Note

# ---------- 8. OrdemProducao ----------
Write-Host "[8/11] OrdemProducao..." -ForegroundColor Yellow
Add-PnPList -Title "OrdemProducao" -Template GenericList -OnQuickLaunch
Add-PnPField -List "OrdemProducao" -DisplayName "Pedido" -InternalName "Pedido" -Type Lookup -AddToDefaultView
Set-PnPField -List "OrdemProducao" -Identity "Pedido" -Values @{LookupList=(Get-PnPList "Pedidos").Id.ToString(); LookupField="NumeroPedido"}
Add-PnPField -List "OrdemProducao" -DisplayName "Rastreabilidade" -InternalName "Rastreabilidade" -Type Text -AddToDefaultView
Add-PnPField -List "OrdemProducao" -DisplayName "OSCliente" -InternalName "OSCliente" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "DesenhoNumero" -InternalName "DesenhoNumero" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "Descricao" -InternalName "Descricao" -Type Note -AddToDefaultView
Add-PnPField -List "OrdemProducao" -DisplayName "Quantidade" -InternalName "Quantidade" -Type Number -AddToDefaultView
Add-PnPField -List "OrdemProducao" -DisplayName "Motor" -InternalName "Motor" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "Modelo" -InternalName "Modelo" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "Potencia" -InternalName "Potencia" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "Tensao" -InternalName "Tensao" -Type Text
Add-PnPField -List "OrdemProducao" -DisplayName "PrazoEntrega" -InternalName "PrazoEntregaOP" -Type DateTime -AddToDefaultView
$statusOPXml = "<Field Type='Choice' Name='StatusOP' DisplayName='StatusOP' Format='Dropdown'><CHOICES><CHOICE>ABERTA</CHOICE><CHOICE>EM_ENGENHARIA</CHOICE><CHOICE>EM_COMPRAS</CHOICE><CHOICE>EM_PRODUCAO</CHOICE><CHOICE>CONCLUIDA</CHOICE><CHOICE>EXPEDIDA</CHOICE><CHOICE>PAUSADA</CHOICE><CHOICE>CANCELADA</CHOICE></CHOICES><Default>ABERTA</Default></Field>"
Add-PnPFieldFromXml -List "OrdemProducao" -FieldXml $statusOPXml
$priXml = "<Field Type='Choice' Name='Prioridade' DisplayName='Prioridade' Format='Dropdown'><CHOICES><CHOICE>BAIXA</CHOICE><CHOICE>NORMAL</CHOICE><CHOICE>ALTA</CHOICE><CHOICE>URGENTE</CHOICE></CHOICES><Default>NORMAL</Default></Field>"
Add-PnPFieldFromXml -List "OrdemProducao" -FieldXml $priXml
Add-PnPField -List "OrdemProducao" -DisplayName "DataAbertura" -InternalName "DataAbertura" -Type DateTime
Add-PnPField -List "OrdemProducao" -DisplayName "DataConclusao" -InternalName "DataConclusao" -Type DateTime

# ---------- 9. DetalhesTecnicos ----------
Write-Host "[9/11] DetalhesTecnicos..." -ForegroundColor Yellow
Add-PnPList -Title "DetalhesTecnicos" -Template GenericList -OnQuickLaunch
Add-PnPField -List "DetalhesTecnicos" -DisplayName "OrdemProducao" -InternalName "OrdemProducao" -Type Lookup -AddToDefaultView
Set-PnPField -List "DetalhesTecnicos" -Identity "OrdemProducao" -Values @{LookupList=(Get-PnPList "OrdemProducao").Id.ToString(); LookupField="Rastreabilidade"}
Add-PnPField -List "DetalhesTecnicos" -DisplayName "BandeiraMacica" -InternalName "BandeiraMacica" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "AproveitamentoAnel" -InternalName "AproveitamentoAnel" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "AproveitamentoPorca" -InternalName "AproveitamentoPorca" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "AproveitamentoLuva" -InternalName "AproveitamentoLuva" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "AproveitamentoParafusos" -InternalName "AproveitamentoParafusos" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "AproveitamentoTirantes" -InternalName "AproveitamentoTirantes" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "Bandageado" -InternalName "Bandageado" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "ConeDeMica" -InternalName "ConeDeMica" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "SacarDaArmadura" -InternalName "SacarDaArmadura" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "MontarNaArmadura" -InternalName "MontarNaArmadura" -Type Boolean
Add-PnPField -List "DetalhesTecnicos" -DisplayName "EscopoFornecimento" -InternalName "EscopoFornecimento" -Type Note
Add-PnPField -List "DetalhesTecnicos" -DisplayName "ObservacoesEngenharia" -InternalName "ObservacoesEngenharia" -Type Note

# ---------- 10. Pecas ----------
Write-Host "[10/11] Pecas..." -ForegroundColor Yellow
Add-PnPList -Title "Pecas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Pecas" -DisplayName "OrdemProducao" -InternalName "OrdemProducao" -Type Lookup -AddToDefaultView
Set-PnPField -List "Pecas" -Identity "OrdemProducao" -Values @{LookupList=(Get-PnPList "OrdemProducao").Id.ToString(); LookupField="Rastreabilidade"}
Add-PnPField -List "Pecas" -DisplayName "Quantidade" -InternalName "Quantidade" -Type Number -AddToDefaultView
$statusPecaXml = "<Field Type='Choice' Name='StatusPeca' DisplayName='StatusPeca' Format='Dropdown'><CHOICES><CHOICE>AGUARDANDO</CHOICE><CHOICE>EM_ANDAMENTO</CHOICE><CHOICE>CONCLUIDA</CHOICE><CHOICE>PAUSADA</CHOICE><CHOICE>PROBLEMA</CHOICE></CHOICES><Default>AGUARDANDO</Default></Field>"
Add-PnPFieldFromXml -List "Pecas" -FieldXml $statusPecaXml
Add-PnPField -List "Pecas" -DisplayName "FaseAtual" -InternalName "FaseAtual" -Type Lookup -AddToDefaultView
Set-PnPField -List "Pecas" -Identity "FaseAtual" -Values @{LookupList=(Get-PnPList "Fases").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Pecas" -DisplayName "InicioProducao" -InternalName "InicioProducao" -Type DateTime
Add-PnPField -List "Pecas" -DisplayName "FimProducao" -InternalName "FimProducao" -Type DateTime

# ---------- 11. PecaEtapaHist (CORE) ----------
Write-Host "[11/11] PecaEtapaHist..." -ForegroundColor Yellow
Add-PnPList -Title "PecaEtapaHist" -Template GenericList -OnQuickLaunch
Add-PnPField -List "PecaEtapaHist" -DisplayName "Peca" -InternalName "Peca" -Type Lookup -AddToDefaultView
Set-PnPField -List "PecaEtapaHist" -Identity "Peca" -Values @{LookupList=(Get-PnPList "Pecas").Id.ToString(); LookupField="Title"}
Add-PnPField -List "PecaEtapaHist" -DisplayName "Etapa" -InternalName "Etapa" -Type Lookup -AddToDefaultView
Set-PnPField -List "PecaEtapaHist" -Identity "Etapa" -Values @{LookupList=(Get-PnPList "Etapas").Id.ToString(); LookupField="Title"}
Add-PnPField -List "PecaEtapaHist" -DisplayName "UsuarioExecutor" -InternalName "UsuarioExecutor" -Type Lookup
Set-PnPField -List "PecaEtapaHist" -Identity "UsuarioExecutor" -Values @{LookupList=(Get-PnPList "Usuarios").Id.ToString(); LookupField="Title"}
Add-PnPField -List "PecaEtapaHist" -DisplayName "InicioTimestamp" -InternalName "InicioTimestamp" -Type DateTime -AddToDefaultView
Add-PnPField -List "PecaEtapaHist" -DisplayName "FimTimestamp" -InternalName "FimTimestamp" -Type DateTime -AddToDefaultView
Add-PnPField -List "PecaEtapaHist" -DisplayName "DuracaoMinutos" -InternalName "DuracaoMinutos" -Type Number
$statusHistXml = "<Field Type='Choice' Name='StatusHist' DisplayName='StatusHist' Format='Dropdown'><CHOICES><CHOICE>AGUARDANDO</CHOICE><CHOICE>EM_ANDAMENTO</CHOICE><CHOICE>CONCLUIDO</CHOICE><CHOICE>PAUSADO</CHOICE><CHOICE>PROBLEMA</CHOICE></CHOICES><Default>AGUARDANDO</Default></Field>"
Add-PnPFieldFromXml -List "PecaEtapaHist" -FieldXml $statusHistXml
Add-PnPField -List "PecaEtapaHist" -DisplayName "Observacao" -InternalName "Observacao" -Type Note
Add-PnPField -List "PecaEtapaHist" -DisplayName "NumeroCiclos" -InternalName "NumeroCiclos" -Type Number

# ---------- 12. Pausas ----------
Write-Host "[BONUS] Pausas..." -ForegroundColor Yellow
Add-PnPList -Title "Pausas" -Template GenericList -OnQuickLaunch
Add-PnPField -List "Pausas" -DisplayName "PecaEtapaHist" -InternalName "PecaEtapaHist" -Type Lookup -AddToDefaultView
Set-PnPField -List "Pausas" -Identity "PecaEtapaHist" -Values @{LookupList=(Get-PnPList "PecaEtapaHist").Id.ToString(); LookupField="Title"}
Add-PnPField -List "Pausas" -DisplayName "InicioPausa" -InternalName "InicioPausa" -Type DateTime -AddToDefaultView
Add-PnPField -List "Pausas" -DisplayName "FimPausa" -InternalName "FimPausa" -Type DateTime
Add-PnPField -List "Pausas" -DisplayName "DuracaoMinutos" -InternalName "DuracaoMinutos" -Type Number
$motivoXml = "<Field Type='Choice' Name='Motivo' DisplayName='Motivo' Format='Dropdown'><CHOICES><CHOICE>ENERGIA</CHOICE><CHOICE>MANUTENCAO</CHOICE><CHOICE>AUSENCIA</CHOICE><CHOICE>MATERIAL</CHOICE><CHOICE>OUTRO</CHOICE></CHOICES></Field>"
Add-PnPFieldFromXml -List "Pausas" -FieldXml $motivoXml
Add-PnPField -List "Pausas" -DisplayName "Descricao" -InternalName "Descricao" -Type Note
Add-PnPField -List "Pausas" -DisplayName "UsuarioTransferido" -InternalName "UsuarioTransferido" -Type Lookup
Set-PnPField -List "Pausas" -Identity "UsuarioTransferido" -Values @{LookupList=(Get-PnPList "Usuarios").Id.ToString(); LookupField="Title"}

Write-Host "`n=== All 12 lists created successfully! ===" -ForegroundColor Green
Write-Host "Next: run seed-etapas-v2.ps1 to populate master data." -ForegroundColor Yellow
