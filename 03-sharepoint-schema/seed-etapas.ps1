# =====================================================================
# Seed script: Populate Etapas master
# Adjust $etapas array after confirming real stages with client
# =====================================================================

$etapas = @(
    @{ Title = "Corte";       Ordem = 1; TempoMedioMin = 30;  TempoMetaMin = 25;  Ativo = $true },
    @{ Title = "Usinagem";    Ordem = 2; TempoMedioMin = 120; TempoMetaMin = 100; Ativo = $true },
    @{ Title = "Montagem";    Ordem = 3; TempoMedioMin = 90;  TempoMetaMin = 75;  Ativo = $true },
    @{ Title = "Acabamento";  Ordem = 4; TempoMedioMin = 60;  TempoMetaMin = 50;  Ativo = $true },
    @{ Title = "Inspecao";    Ordem = 5; TempoMedioMin = 20;  TempoMetaMin = 15;  Ativo = $true },
    @{ Title = "Expedicao";   Ordem = 6; TempoMedioMin = 15;  TempoMetaMin = 10;  Ativo = $true }
)

foreach ($e in $etapas) {
    Add-PnPListItem -List "Etapas" -Values $e
    Write-Host "  + $($e.Title) (ordem $($e.Ordem))" -ForegroundColor Green
}

Write-Host "`nEtapas seeded. Total: $($etapas.Count)" -ForegroundColor Cyan
