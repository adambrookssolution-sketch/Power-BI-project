# =====================================================================
# Seed script v2: Populate Fases, Trilhas, and Etapas
# Based on WOD real production flow (45 stages, 6 parallel tracks)
# Adjust names/times after confirming with client
# =====================================================================

Write-Host "Seeding Fases..." -ForegroundColor Cyan

# --- FASES ---
$fases = @(
    @{ Title = "COMERCIAL";               Ordem = 1; Descricao = "Orcamento, proposta, PO, abertura OP"; Ativo = $true },
    @{ Title = "ENGENHARIA";              Ordem = 2; Descricao = "Info tecnica, projeto, aprovacao";      Ativo = $true },
    @{ Title = "COMPRAS";                 Ordem = 3; Descricao = "Compra de materia prima";               Ativo = $true },
    @{ Title = "FABRICACAO_COMPONENTES";  Ordem = 4; Descricao = "Fabricacao paralela de componentes";    Ativo = $true },
    @{ Title = "SUBMONTAGEM";             Ordem = 5; Descricao = "Soldagem e bandagem pre-montagem";     Ativo = $true },
    @{ Title = "MONTAGEM";                Ordem = 6; Descricao = "Montagem barra/mica, sazonamento";     Ativo = $true },
    @{ Title = "ACABAMENTO";              Ordem = 7; Descricao = "Usinagem final, inspecao, acabamento"; Ativo = $true },
    @{ Title = "QUALIDADE_EXPEDICAO";     Ordem = 8; Descricao = "QC final, embalagem, NF, entrega";    Ativo = $true }
)
foreach ($f in $fases) {
    Add-PnPListItem -List "Fases" -Values $f | Out-Null
    Write-Host "  + Fase: $($f.Title)" -ForegroundColor Green
}

# Get Fase IDs for reference
$faseItems = Get-PnPListItem -List "Fases" -Fields "Title","ID"
$faseMap = @{}
foreach ($fi in $faseItems) { $faseMap[$fi["Title"]] = $fi.Id }

Write-Host "`nSeeding Trilhas (parallel tracks for Fase 4)..." -ForegroundColor Cyan

# --- TRILHAS (only for FABRICACAO_COMPONENTES) ---
$trilhas = @(
    @{ Title = "Cobre";     FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Segmentos de cobre" },
    @{ Title = "Bandeiras"; FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Bandeiras de cobre" },
    @{ Title = "Mica";      FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Segmentos de mica" },
    @{ Title = "Cones";     FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Cones de mica" },
    @{ Title = "Isolacao";  FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Isolacao" },
    @{ Title = "Ferragens"; FaseId = $faseMap["FABRICACAO_COMPONENTES"]; Descricao = "Anel, porca, luva, jateamento" }
)
foreach ($t in $trilhas) {
    Add-PnPListItem -List "Trilhas" -Values @{ Title = $t.Title; Fase = $t.FaseId; Descricao = $t.Descricao } | Out-Null
    Write-Host "  + Trilha: $($t.Title)" -ForegroundColor Green
}

$trilhaItems = Get-PnPListItem -List "Trilhas" -Fields "Title","ID"
$trilhaMap = @{}
foreach ($ti in $trilhaItems) { $trilhaMap[$ti["Title"]] = $ti.Id }

Write-Host "`nSeeding Etapas (45 stages)..." -ForegroundColor Cyan

# --- ETAPAS ---
# Format: Title, FaseKey, TrilhaKey (or $null), OrdemDentroFase, TipoEtapa, TempoMedioMin, TempoMetaMin

$etapas = @(
    # Fase 1: COMERCIAL
    @("Solicitacao de Orcamento",       "COMERCIAL", $null, 1, "MANUAL", 0, 0),
    @("Envio de Ficha Tecnica",         "COMERCIAL", $null, 2, "MANUAL", 0, 0),
    @("Envio de Proposta",              "COMERCIAL", $null, 3, "MANUAL", 0, 0),
    @("Recebimento PO / Aprovacao",     "COMERCIAL", $null, 4, "MANUAL", 0, 0),
    @("Abertura Ordem de Producao",     "COMERCIAL", $null, 5, "MANUAL", 0, 0),
    @("Detalhes Tecnicos",              "COMERCIAL", $null, 6, "MANUAL", 0, 0),
    @("Escopo de Fornecimento",         "COMERCIAL", $null, 7, "MANUAL", 0, 0),

    # Fase 2: ENGENHARIA
    @("Solicitacao Info Tecnica",       "ENGENHARIA", $null, 1, "MANUAL", 0, 0),
    @("Desenvolvimento Projeto",        "ENGENHARIA", $null, 2, "MANUAL", 0, 0),
    @("Aprovacao Projeto",              "ENGENHARIA", $null, 3, "MANUAL", 0, 0),

    # Fase 3: COMPRAS
    @("Compra Materia Prima",           "COMPRAS", $null, 1, "MANUAL", 0, 0),

    # Fase 4: FABRICACAO_COMPONENTES (parallel)
    # Track: Cobre (7 stages)
    @("Corte comprimento",              "FABRICACAO_COMPONENTES", "Cobre", 1, "OPERACIONAL", 30, 25),
    @("Usinagem comprimento",           "FABRICACAO_COMPONENTES", "Cobre", 2, "OPERACIONAL", 60, 50),
    @("Rebarba 1",                      "FABRICACAO_COMPONENTES", "Cobre", 3, "OPERACIONAL", 20, 15),
    @("Usinagem angulo",                "FABRICACAO_COMPONENTES", "Cobre", 4, "OPERACIONAL", 45, 40),
    @("Usinagem bandeira",              "FABRICACAO_COMPONENTES", "Cobre", 5, "OPERACIONAL", 45, 40),
    @("Rebarba 2",                      "FABRICACAO_COMPONENTES", "Cobre", 6, "OPERACIONAL", 20, 15),
    @("Lavagem pecas",                  "FABRICACAO_COMPONENTES", "Cobre", 7, "OPERACIONAL", 15, 10),
    # Track: Bandeiras (1 stage)
    @("Fabricacao bandeiras cobre",     "FABRICACAO_COMPONENTES", "Bandeiras", 1, "OPERACIONAL", 60, 50),
    # Track: Mica (1 stage)
    @("Fabricacao segmentos mica",      "FABRICACAO_COMPONENTES", "Mica", 1, "OPERACIONAL", 90, 75),
    # Track: Cones (1 stage)
    @("Fabricacao cones mica",          "FABRICACAO_COMPONENTES", "Cones", 1, "OPERACIONAL", 90, 75),
    # Track: Isolacao (1 stage)
    @("Fabricacao isolacao",            "FABRICACAO_COMPONENTES", "Isolacao", 1, "OPERACIONAL", 60, 50),
    # Track: Ferragens (4 stages)
    @("Envio jateamento",              "FABRICACAO_COMPONENTES", "Ferragens", 1, "EXTERNO", 1440, 1200),
    @("Usinagem anel",                  "FABRICACAO_COMPONENTES", "Ferragens", 2, "OPERACIONAL", 60, 50),
    @("Usinagem porca",                 "FABRICACAO_COMPONENTES", "Ferragens", 3, "OPERACIONAL", 60, 50),
    @("Usinagem luva",                  "FABRICACAO_COMPONENTES", "Ferragens", 4, "OPERACIONAL", 60, 50),

    # Fase 5: SUBMONTAGEM
    @("Soldagem bandeiras nos segmentos", "SUBMONTAGEM", $null, 1, "OPERACIONAL", 120, 100),
    @("Aplicacao bandagem na luva",       "SUBMONTAGEM", $null, 2, "OPERACIONAL", 60, 50),

    # Fase 6: MONTAGEM
    @("Montagem barra e mica",          "MONTAGEM", $null, 1, "OPERACIONAL", 180, 150),
    @("Sazonamento barra e mica",       "MONTAGEM", $null, 2, "ESTUFA", 2880, 2400),
    @("Usinagem barra e mica",          "MONTAGEM", $null, 3, "OPERACIONAL", 120, 100),
    @("Montagem na ferragem",           "MONTAGEM", $null, 4, "OPERACIONAL", 120, 100),
    @("Sazonamento comutador",          "MONTAGEM", $null, 5, "ESTUFA", 2880, 2400),

    # Fase 7: ACABAMENTO
    @("Inspecao qualidade inicial",     "ACABAMENTO", $null, 1, "INSPECAO", 30, 25),
    @("Usinagem torno",                 "ACABAMENTO", $null, 2, "OPERACIONAL", 90, 75),
    @("Fresagem rasgos bandeiras",      "ACABAMENTO", $null, 3, "OPERACIONAL", 60, 50),
    @("Reaperto",                       "ACABAMENTO", $null, 4, "OPERACIONAL", 30, 25),
    @("Aplicacao bandagem canais",      "ACABAMENTO", $null, 5, "OPERACIONAL", 45, 40),
    @("Usinagem final",                 "ACABAMENTO", $null, 6, "OPERACIONAL", 90, 75),
    @("Acabamento",                     "ACABAMENTO", $null, 7, "OPERACIONAL", 60, 50),

    # Fase 8: QUALIDADE_EXPEDICAO
    @("Inspecao qualidade final",       "QUALIDADE_EXPEDICAO", $null, 1, "INSPECAO", 60, 45),
    @("Embalagem e Documentacao",       "QUALIDADE_EXPEDICAO", $null, 2, "OPERACIONAL", 60, 50),
    @("Emissao Nota Fiscal",            "QUALIDADE_EXPEDICAO", $null, 3, "ADMINISTRATIVO", 15, 10),
    @("Comunicacao ao cliente",         "QUALIDADE_EXPEDICAO", $null, 4, "ADMINISTRATIVO", 10, 5),
    @("Entrega ou Coleta",             "QUALIDADE_EXPEDICAO", $null, 5, "LOGISTICA", 0, 0)
)

$count = 0
foreach ($e in $etapas) {
    $values = @{
        Title           = $e[0]
        Fase            = $faseMap[$e[1]]
        OrdemDentroFase = $e[3]
        TipoEtapa       = $e[4]
        TempoMedioMin   = $e[5]
        TempoMetaMin    = $e[6]
        Ativo           = $true
    }
    if ($e[2]) { $values["Trilha"] = $trilhaMap[$e[2]] }
    Add-PnPListItem -List "Etapas" -Values $values | Out-Null
    $count++
    Write-Host "  [$count] $($e[0])  ($($e[1])$(if($e[2]){' / '+$e[2]}))" -ForegroundColor Green
}

Write-Host "`n=== Seeding complete ===" -ForegroundColor Cyan
Write-Host "  Fases: $($fases.Count)" -ForegroundColor White
Write-Host "  Trilhas: $($trilhas.Count)" -ForegroundColor White
Write-Host "  Etapas: $count" -ForegroundColor White
