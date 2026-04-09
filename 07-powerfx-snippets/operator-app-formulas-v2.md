# Power Fx Snippets v2 — Operator Canvas App (Phone Layout)

Based on data model v2. PIN-based auth, no Azure AD for operators.

## App.OnStart — PIN login initialization
```powerfx
Set(varLoggedIn, false);
Set(varCurrentUser, Blank());
```

## ScreenLogin — PIN-based authentication

### BtnLogin.OnSelect
```powerfx
Set(
    varCurrentUser,
    LookUp(
        Usuarios,
        CodigoFuncionario = txtCodigo.Text
        And PIN = txtPIN.Text
        And Ativo = true
    )
);
If(
    IsBlank(varCurrentUser),
    Notify("Codigo ou PIN incorreto.", NotificationType.Error),
    Set(varLoggedIn, true);
    // Load worker's assigned stages
    ClearCollect(
        colMinhasEtapas,
        AddColumns(
            Filter(UsuarioEtapas, Usuario.Id = varCurrentUser.ID),
            "EtapaNome", Etapa.Title,
            "EtapaId", Etapa.Id
        )
    );
    Navigate(ScreenFila, ScreenTransition.Cover)
)
```

### txtCodigo — employee code input
```powerfx
// Properties
HintText: "Codigo do funcionario"
Mode: TextMode.SingleLine
```

### txtPIN — PIN input
```powerfx
// Properties
HintText: "PIN (4 digitos)"
Mode: TextMode.Password
Format: TextFormat.Number
MaxLength: 4
```

## ScreenFila — Task Queue (main screen after login)

### ScreenFila.OnVisible — load queue
```powerfx
ClearCollect(
    colMinhaFila,
    AddColumns(
        Filter(
            PecaEtapaHist,
            Etapa.Id in colMinhasEtapas.EtapaId,
            StatusHist.Value in ["AGUARDANDO", "EM_ANDAMENTO"]
        ),
        "EtapaNome", LookUp(Etapas, ID = Etapa.Id).Title,
        "OPRastreabilidade", LookUp(Pecas, ID = Peca.Id).OrdemProducao.Title,
        "StatusColor",
            Switch(
                StatusHist.Value,
                "AGUARDANDO", RGBA(255, 193, 7, 1),
                "EM_ANDAMENTO", RGBA(40, 167, 69, 1),
                RGBA(108, 117, 125, 1)
            )
    )
);
```

### GalleryFila.Items — sorted by priority then date
```powerfx
SortByColumns(colMinhaFila, "Created", SortOrder.Ascending)
```

### GalleryFila item template
```powerfx
// Label - OP number
Text: ThisItem.OPRastreabilidade

// Label - Stage name
Text: ThisItem.EtapaNome

// Label - Status
Text: ThisItem.StatusHist.Value

// Rectangle - Status color indicator
Fill: ThisItem.StatusColor
```

## GalleryItem.OnSelect — open detail
```powerfx
Set(varRegistroAtual, ThisItem);
Set(varPecaAtual, LookUp(Pecas, ID = ThisItem.Peca.Id));
Set(varOPAtual, LookUp(OrdemProducao, ID = varPecaAtual.OrdemProducao.Id));
Set(varEtapaAtual, LookUp(Etapas, ID = ThisItem.Etapa.Id));
Navigate(ScreenDetalhe, ScreenTransition.Cover)
```

## ScreenDetalhe — Task Detail

### Display fields
```powerfx
// OP Number
Text: varOPAtual.Rastreabilidade

// Description
Text: varOPAtual.Descricao

// Quantity
Text: "Qtd: " & Text(varOPAtual.Quantidade)

// Stage
Text: varEtapaAtual.Title

// Status
Text: varRegistroAtual.StatusHist.Value

// Motor info
Text: varOPAtual.Motor & " - " & varOPAtual.Modelo

// Prazo
Text: "Prazo: " & Text(varOPAtual.PrazoEntregaOP, "dd/mm/yyyy")
```

## BtnIniciar.OnSelect — start production (with guard)
```powerfx
// Guard: only one active task per worker
If(
    CountRows(
        Filter(
            PecaEtapaHist,
            UsuarioExecutor.Id = varCurrentUser.ID,
            StatusHist.Value = "EM_ANDAMENTO"
        )
    ) > 0,
    Notify("Voce ja tem uma tarefa em andamento. Conclua antes de iniciar outra.", NotificationType.Warning),
    // Patch to start
    IfError(
        Patch(
            PecaEtapaHist,
            varRegistroAtual,
            {
                StatusHist: { Value: "EM_ANDAMENTO" },
                InicioTimestamp: Now(),
                UsuarioExecutor: { Id: varCurrentUser.ID, Value: varCurrentUser.Nome }
            }
        );
        // Update Peca status
        Patch(
            Pecas,
            varPecaAtual,
            { StatusPeca: { Value: "EM_ANDAMENTO" } }
        );
        Notify("Producao iniciada!", NotificationType.Success);
        Set(varRegistroAtual, LookUp(PecaEtapaHist, ID = varRegistroAtual.ID));
        ,
        Notify("Erro: " & FirstError.Message, NotificationType.Error)
    )
)
```

### BtnIniciar.Visible — only show if AGUARDANDO
```powerfx
varRegistroAtual.StatusHist.Value = "AGUARDANDO"
```

## BtnConcluir.OnSelect — complete current stage (triggers Flow 2)
```powerfx
IfError(
    Patch(
        PecaEtapaHist,
        varRegistroAtual,
        {
            StatusHist: { Value: "CONCLUIDO" },
            FimTimestamp: Now(),
            DuracaoMinutos:
                DateDiff(varRegistroAtual.InicioTimestamp, Now(), TimeUnit.Minutes),
            Observacao: txtObservacao.Text
        }
    );
    Notify("Etapa concluida!", NotificationType.Success);
    Reset(txtObservacao);
    Navigate(ScreenFila, ScreenTransition.UnCover),
    Notify("Erro: " & FirstError.Message, NotificationType.Error)
)
```

### BtnConcluir.Visible — only show if EM_ANDAMENTO
```powerfx
varRegistroAtual.StatusHist.Value = "EM_ANDAMENTO"
```

## BtnPausa.OnSelect — pause with reason
```powerfx
If(
    IsBlank(drpMotivoPausa.Selected.Value),
    Notify("Selecione o motivo da pausa.", NotificationType.Warning),
    // Create Pausa record
    IfError(
        Patch(
            Pausas,
            Defaults(Pausas),
            {
                PecaEtapaHist: { Id: varRegistroAtual.ID, Value: Text(varRegistroAtual.ID) },
                InicioPausa: Now(),
                Motivo: drpMotivoPausa.Selected,
                Descricao: txtDescricaoPausa.Text
            }
        );
        // Update PecaEtapaHist status
        Patch(
            PecaEtapaHist,
            varRegistroAtual,
            { StatusHist: { Value: "PAUSADO" } }
        );
        Notify("Pausa registrada.", NotificationType.Information);
        Navigate(ScreenFila),
        Notify("Erro: " & FirstError.Message, NotificationType.Error)
    )
)
```

### drpMotivoPausa — reason dropdown
```powerfx
Items: ["ENERGIA", "MANUTENCAO", "AUSENCIA", "MATERIAL", "OUTRO"]
```

### BtnPausa.Visible
```powerfx
varRegistroAtual.StatusHist.Value = "EM_ANDAMENTO"
```

## BtnRetomar.OnSelect — resume from pause
```powerfx
// Close the pause record
With(
    { ultimaPausa:
        Last(
            SortByColumns(
                Filter(Pausas, PecaEtapaHist.Id = varRegistroAtual.ID, IsBlank(FimPausa)),
                "InicioPausa", SortOrder.Descending
            )
        )
    },
    IfError(
        Patch(
            Pausas,
            ultimaPausa,
            {
                FimPausa: Now(),
                DuracaoMinutos: DateDiff(ultimaPausa.InicioPausa, Now(), TimeUnit.Minutes)
            }
        );
        Patch(
            PecaEtapaHist,
            varRegistroAtual,
            { StatusHist: { Value: "EM_ANDAMENTO" } }
        );
        Notify("Producao retomada.", NotificationType.Success);
        Set(varRegistroAtual, LookUp(PecaEtapaHist, ID = varRegistroAtual.ID)),
        Notify("Erro: " & FirstError.Message, NotificationType.Error)
    )
)
```

### BtnRetomar.Visible
```powerfx
varRegistroAtual.StatusHist.Value = "PAUSADO"
```

## BtnProblema.OnSelect — report problem
```powerfx
If(
    IsBlank(txtObservacao.Text),
    Notify("Descreva o problema.", NotificationType.Warning),
    Patch(
        PecaEtapaHist,
        varRegistroAtual,
        {
            StatusHist: { Value: "PROBLEMA" },
            Observacao: txtObservacao.Text
        }
    );
    Notify("Problema reportado ao gestor.", NotificationType.Success);
    Navigate(ScreenFila)
)
```

## ESTUFA (oven curing) — special stage handling

### ScreenEstufa.OnVisible (when EtapaAtual.TipoEtapa = "ESTUFA")
```powerfx
// Show cycle selector instead of normal Iniciar/Concluir
Set(varIsEstufa, varEtapaAtual.TipoEtapa.Value = "ESTUFA")
```

### drpCiclos — cycle count selector
```powerfx
Items: [6, 8, 10, 12, 14]
Visible: varIsEstufa And varRegistroAtual.StatusHist.Value = "AGUARDANDO"
```

### BtnIniciarEstufa.OnSelect
```powerfx
Patch(
    PecaEtapaHist,
    varRegistroAtual,
    {
        StatusHist: { Value: "EM_ANDAMENTO" },
        InicioTimestamp: Now(),
        NumeroCiclos: drpCiclos.Selected.Value,
        UsuarioExecutor: { Id: varCurrentUser.ID, Value: varCurrentUser.Nome }
    }
);
Notify("Estufa iniciada — " & drpCiclos.Selected.Value & " ciclos.", NotificationType.Success)
```

## Logout
```powerfx
// BtnLogout.OnSelect
Set(varLoggedIn, false);
Set(varCurrentUser, Blank());
Clear(colMinhasEtapas);
Clear(colMinhaFila);
Navigate(ScreenLogin, ScreenTransition.Fade)
```

## Screen Navigation Summary
```
ScreenLogin → ScreenFila → ScreenDetalhe → ScreenFila (loop)
                                ↓
                          ScreenEstufa (if ESTUFA type)
```

## UI Design Notes
- Phone layout (vertical)
- Large buttons (minimum 60px height) — greasy hands
- High contrast colors: green (start), blue (complete), red (problem), yellow (pause)
- Font size minimum 16px for readability
- WOD logo (from client assets) in header
- Brand colors: black + red (#FF0000) from WOD logo
