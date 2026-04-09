# Client Analysis — WOD Industria, Comercio e Servicos Ltda

## Company Profile
- **Name:** WOD Industria, Comercio e Servicos Ltda
- **Founded:** June 2001 (25 years)
- **Slogan:** "We are on another level"
- **Location:** Rua Cambai, 20 - Cond. Industrial Zeta - Sumare/SP - CEP: 13178-546
- **CNPJ:** 04.524.748/0001-44
- **Phone:** +55 (19) 3245-1500
- **Cell/WhatsApp:** +55 (19) 9 9318-6437
- **Email:** wod@wodonline.com.br
- **Website:** www.wodonline.com.br
- **Social:** @wodcomutadores
- **Contact person:** Leandro Dias (Gerente Comercial)
- **IT Contact:** Alessandro Kaplar — WhatsApp: +55 19 99716-2951 (third-party/outsourced)

## Product
- **Commutators (comutadores)** for DC electric motors (corrente continua)
- Industrial-grade, large copper+mica assemblies
- Each piece is custom-engineered per project (NOT mass production)
- Occasionally batch orders (e.g. 10 identical pieces) but mostly one-off
- Product photos show large cylindrical copper-segmented commutators with mica insulation, steel hardware (luva, anel, porca)

## Company Size
- ~30 employees total
- Corporate email only for admin staff
- Production floor: personal cell phones for app interaction
- 100+ active orders simultaneously

## Current State
- Microsoft 365 for basic Office + Outlook only
- Teams and SharePoint NOT currently used
- No inventory system needed (client explicitly said not to worry about it)
- No BOM structure (each piece is unique project)
- Orders arrive via WhatsApp and Email (sometimes verbal)
- Wi-Fi may need infrastructure upgrade (client will handle)

## Client Objectives (explicit from message)
1. Improve organization of production flow
2. Reduce delivery deadlines
3. Stop delaying deliveries to customers
4. Real-time tracking for Production Manager (apontamentos em tempo real)
5. Bottleneck visualization
6. Each worker knows their daily tasks
7. Customer inquiry: quick status + delivery date lookup
8. Commercial dept: real delivery dates in quotes and production orders
9. System-driven daily task assignment based on delivery priority
10. Professional, serious upgrade

## Key Design Implications
- App MUST work on personal cell phones (not tablets)
- App must be EXTREMELY simple — greasy hands, stress, hurry
- No corporate email for production workers = need alternative auth strategy (PIN, shared device login, or Microsoft personal account)
- No BOM = no material reservation logic needed (SIMPLIFIES scope significantly)
- No inventory module needed (client removed from scope)
- Custom engineering per piece = each order has unique technical specs and drawings


# ============================================================
# PRODUCTION FLOW ANALYSIS
# ============================================================

## Full Production Flow (from client response)

### Phase 1: COMMERCIAL (Pre-Production)
1. Solicitacao de Orcamento pelo Cliente (Customer quote request)
2. Envio de Ficha com Medidas e Imagens do Comutador Velho (Technical measurement form)
3. Envio de Proposta Comercial & Tecnica (Commercial & technical proposal — creates Proposta number = Rastreabilidade number)
4. Recebimento do Pedido de Compra / Aprovacao (Purchase order receipt / approval)
5. Abertura de Ordem de Producao (Production order opening)
   - Fields: Cliente, Desenho no, Pedido de Compra no, Rastreabilidade no, OS Cliente no, Descricao, Quantidade, Motor, Modelo, Potencia, Tensao, Prazo de Entrega
6. Detalhes Tecnicos da Peca (Technical details checklist — 10 yes/no decisions)
7. Escopo de Fornecimento (Supply scope definition)

### Phase 2: ENGINEERING
8. Solicitacao / Recebimento de Informacoes Tecnicas pelo Cliente
9. Desenvolvimento do Projeto (Project development)
10. Aprovacao do Projeto (Project approval)

### Phase 3: PROCUREMENT
11. Compra de Materia Prima (Raw material purchase)
    - Copper segments: bought per project
    - Mica: imported, keep minimum stock
    - Cones: manufactured in-house from imported stock
    - Insulation: imported, minimum stock
    - Copper flags: bought per project
    - Silver solder: minimum stock
    - Bandage: imported, minimum stock
    - Ring/Nut/Sleeve: raw material bought then machined per project
    - Rods/Screws: bought per project
    - Sealing: silicone, minimum stock
    - Sandblasting: outsourced service
    - Paint: minimum stock
    - Packaging: standard wooden boxes in stock, custom only if oversized

### Phase 4: PRODUCTION (Operational — the core tracking area)

#### 4A. Component Fabrication (parallel tracks)

**Track 1: Copper Segments**
12. Corte do comprimento (Length cutting) — 1 worker
13. Usinagem do comprimento (Length machining) — 1 worker
14. Rebarba (Deburring) — 1 worker
15. Usinagem do angulo (Angle machining) — 1 worker
16. Usinagem da bandeira (Flag machining) — 1 worker
17. Rebarba (Deburring) — 1 worker
18. Lavagem das Pecas (Part washing) — 1 worker

**Track 2: Copper Flags**
19. Fabricacao das Bandeiras de Cobre — 1 worker

**Track 3: Mica Segments**
20. Fabricacao dos Segmentos de Mica — 2 workers

**Track 4: Mica Cones**
21. Fabricacao dos Cones de Mica — 2 workers

**Track 5: Insulation**
22. Fabricacao da Isolacao — 1 worker

**Track 6: Hardware**
23. Envio das Ferragens para Jateamento (outsourced sandblasting)
24. Usinagem do Anel (Ring machining) — 1 worker
25. Usinagem da Porca (Nut machining) — 1 worker
26. Usinagem da Luva (Sleeve machining) — 1 worker

#### 4B. Sub-Assembly
27. Soldagem das Bandeiras nos Segmentos de Cobre (Flag soldering onto copper segments) — 1 worker
28. Aplicacao de Bandagem na Luva (Bandage on sleeve) — 1 worker

#### 4C. Main Assembly
29. Montagem do Barra e Mica (Bar & mica assembly) — 1 worker
30. Ciclos de sazonamento em estufa (Oven curing cycles: 6/8/10/12/14 cycles, temperature controlled) — 1 worker
31. Usinagem do barra e mica (Bar & mica machining) — 1 worker
32. Montagem do barra e mica na ferragem (Mount bar & mica on hardware) — 1 worker
33. Ciclos de sazonamento do comutador em estufa (Commutator oven curing: 6/8/10/12/14 cycles) — 1 worker

#### 4D. Finishing
34. Inspecao de qualidade inicial (Initial quality inspection) — 1 worker
35. Usinagem no torno (Lathe machining) — 1 worker
36. Fresagem dos rasgos nas bandeiras (Flag slot milling) — 1 worker
37. Reaperto (Re-tightening) — 1 worker
38. Aplicacao de Bandagem nos Canais (Channel bandaging) — 1 worker
39. Usinagem final (Final machining) — 1 worker
40. Acabamento (Finishing) — 1 worker

#### 4E. Quality & Shipping
41. Inspecao de qualidade final (Final quality inspection) — 1 worker
    - Tests: Hipot, Bar-Bar, Megger
42. Embalagem + Etiqueta + Documentos de Qualidade (Packaging + label + quality docs) — 1 worker
43. Emissao de Nota Fiscal (Invoice) — 1 worker
44. Email to customer — 1 worker
45. Delivery (own vehicle or carrier pickup) — 1 worker

## Important Notes from Client
- Many operations can be the same worker (multi-role)
- Oven curing cycles are variable (6/8/10/12/14) — needs configurable cycle count per order
- Need barrier/exception handling:
  - Power outage
  - Worker absent, another continues their task
  - Machine under maintenance
  - Etc.
- App MUST be very simple and intuitive, NOT complex

## Handwritten Flowcharts (doc1-doc4.pdf)
- Client provided hand-drawn process flowcharts showing the production flow
- Confirms the sequence described above
- Shows parallel tracks converging at assembly
- Key flow: recebimento → proteger → projeto aproveitamento/iter → compras cobre → compras ferragem → recebimento cobre → corte do material → etapa barra → corte bandeira → metaliza supe(rficie) → ... continues through assembly, curing, machining, finishing, quality, packaging


# ============================================================
# IMPACT ON SYSTEM DESIGN
# ============================================================

## Changes from Original Proposal

### REMOVED from scope (client explicit):
- Inventory/stock management module
- BOM structure and material reservation
- Teams integration (client doesn't use Teams)

### ADDED/CHANGED:
- Much more production stages than assumed (45+ vs original 6)
- Need to GROUP stages into logical phases for operator simplicity
- Parallel production tracks (not purely sequential)
- Oven curing cycles as special stage type (configurable duration/cycles)
- Exception/barrier tracking (power outage, absence, machine maintenance)
- Notifications via WhatsApp or Email instead of Teams
- Worker auth without corporate email (personal phone + PIN or similar)
- Custom project per piece (not repetitive manufacturing)
- Proposta number = Rastreabilidade number (traceability)

### CRITICAL DESIGN DECISIONS NEEDED:
1. Stage grouping strategy: 45 individual stages vs grouped into ~15 trackable stages
2. Parallel track handling: some stages run simultaneously, not sequentially
3. Worker authentication: no corporate email = can't use standard Azure AD
4. Notification channel: WhatsApp Business API or Email (not Teams)
5. Oven curing: time-based stage with configurable cycle count
6. Quote-to-order flow: include commercial phase or start tracking from production order?
