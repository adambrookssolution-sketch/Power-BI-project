# Power Fx Snippets — Operator Canvas App

Pronto para copiar-colar no Power Apps Studio.

## App.OnStart
```powerfx
Set(varCurrentUser, User());
Set(varUserEtapas,
    Filter(UsuariosEtapas, Usuario.Email = varCurrentUser.Email).Etapa
);
Set(varEtapaAtiva, First(varUserEtapas));
ClearCollect(colMinhaFila, Blank());
```

## ScreenFila.OnVisible — load queue for current operator's stage
```powerfx
ClearCollect(
    colMinhaFila,
    Filter(
        PecasEtapasHist,
        Etapa.Id = varEtapaAtiva.Id,
        StatusHist.Value = "AGUARDANDO"
    )
);
```

## GalleryFila.Items
```powerfx
SortByColumns(colMinhaFila, "Created", Ascending)
```

## BtnIniciar.OnSelect — start production with optimistic locking
```powerfx
// Prevent simultaneous INICIAR when another piece is already in progress
If(
    CountRows(
        Filter(PecasEtapasHist,
            UsuarioExecutor.Email = varCurrentUser.Email,
            StatusHist.Value = "EM_ANDAMENTO"
        )
    ) > 0,
    Notify("Voce ja tem uma peca em andamento. Conclua antes de iniciar outra.", NotificationType.Warning),
    // else: patch current record
    IfError(
        Patch(
            PecasEtapasHist,
            LookUp(PecasEtapasHist, ID = ThisItem.ID),
            {
                StatusHist: { Value: "EM_ANDAMENTO" },
                InicioTimestamp: Now(),
                UsuarioExecutor: { Claims: "i:0#.f|membership|" & varCurrentUser.Email, Department: "", DisplayName: varCurrentUser.FullName, Email: varCurrentUser.Email, JobTitle: "", Picture: "" }
            }
        );
        Notify("Producao iniciada.", NotificationType.Success);
        Navigate(ScreenProducao, ScreenTransition.Cover),
        Notify("Erro ao iniciar: " & FirstError.Message, NotificationType.Error)
    )
)
```

## BtnConcluir.OnSelect — complete current stage (triggers Flow)
```powerfx
IfError(
    Patch(
        PecasEtapasHist,
        varRegistroAtual,
        {
            StatusHist: { Value: "CONCLUIDO" },
            FimTimestamp: Now(),
            DuracaoMinutos: DateDiff(varRegistroAtual.InicioTimestamp, Now(), Minutes),
            Observacao: txtObservacao.Text
        }
    );
    Notify("Etapa concluida. Proxima etapa criada automaticamente.", NotificationType.Success);
    Reset(txtObservacao);
    ClearCollect(
        colMinhaFila,
        Filter(PecasEtapasHist, Etapa.Id = varEtapaAtiva.Id, StatusHist.Value = "AGUARDANDO")
    );
    Navigate(ScreenFila, ScreenTransition.UnCover),
    Notify("Erro: " & FirstError.Message, NotificationType.Error)
)
```

## BtnProblema.OnSelect
```powerfx
If(
    IsBlank(txtObservacao.Text),
    Notify("Descreva o problema no campo de observacao.", NotificationType.Warning),
    Patch(
        PecasEtapasHist,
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

## GalleryItem.OnSelect — open detail
```powerfx
Set(varRegistroAtual, ThisItem);
Set(varPecaAtual, LookUp(Pecas, ID = ThisItem.Peca.Id));
Set(varPedidoAtual, LookUp(Pedidos, ID = varPecaAtual.Pedido.Id));
Navigate(ScreenDetalhe, ScreenTransition.Cover)
```

## Offline pattern — SaveData on close, LoadData on start
```powerfx
// App.OnStart (after initial load)
If(
    Connection.Connected,
    ClearCollect(colMinhaFila, Filter(PecasEtapasHist, ...));
    SaveData(colMinhaFila, "minhaFilaCache"),
    LoadData(colMinhaFila, "minhaFilaCache", true)
);
```

## Color coding for status
```powerfx
// Label.Fill based on delay
Switch(
    ThisItem.StatusHist.Value,
    "AGUARDANDO", RGBA(255, 193, 7, 1),    // amber
    "EM_ANDAMENTO", RGBA(40, 167, 69, 1),  // green
    "PROBLEMA", RGBA(220, 53, 69, 1),      // red
    RGBA(108, 117, 125, 1)                 // gray default
)
```
