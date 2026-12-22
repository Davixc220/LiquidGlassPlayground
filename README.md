# Liquid Glass Playground

Laboratório visual e interativo para testar **todos os recursos do Liquid Glass** do iOS 26/27.2.1 (botões, físicas mecânicas, morphing elástico, efeitos Siri Glow e stress de GPU) — com suporte nativo ao **iPhone** e a um **iDroid** (Android via `ikernel` + `metal2vulkan`).

| | |
|---|---|
| Plataforma | iOS 26.0 → 27.2.1 · arm64 · iPhone (`iPhone` target) |
| Linguagem | Swift 6.x · strict concurrency (`@MainActor`, `@Observable`, `Sendable`) |
| Build | XcodeGen + GitHub Actions → IPA **não criptografado** |
| iDroid | Modo fallback Vulkan (`.ultraThinMaterial` + borda especular 0.5pt) |

---

## Estrutura

```
LiquidGlassPlayground/
├── project.yml                     ← XcodeGen (iOS 26, arm64, sem assinatura)
├── .github/workflows/build-ipa.yml ← build → IPA não criptografado → artifact
├── README.md
└── LiquidGlassPlayground/
    ├── LiquidGlassPlaygroundApp.swift       ← @main · @State + .environment
    ├── Global/
    │   ├── ContentView.swift               ← TabView (4 abas) + FAB global
    │   └── GlobalControlsSheet.swift       ← Drawer/Sheet de compatibilidade iDroid
    ├── Core/
    │   ├── PlaygroundState.swift           ← @Observable global (@MainActor)
    │   ├── GlassSystem.swift              ← LabShape · labGlass (nativo vs fallback)
    │   └── FPSMeter.swift                  ← FPS em tempo real (TimelineView)
    ├── Components/
    │   ├── AmbientBackground.swift         ← Mesh vibrante · grade BxW · texto denso
    │   └── GlassSegmentedControl.swift     ← Segmentores em vidro (real iOS 26)
    ├── Labs/
    │   ├── ButtonsLabView.swift            ← Aba 1: botões & controles nativos
    │   ├── PhysicsMorphLabView.swift       ← Aba 2: fusão líquida + morphing FAB
    │   ├── SiriEffectsLabView.swift        ← Aba 3: bordas orgânicas + Siri Glow
    │   └── StressBackgroundLabView.swift   ← Aba 4: cenários + stress GPU + FPS
    └── Assets.xcassets/AppIcon.appiconset/
```

## Aba a aba

1. **`ButtonsLabView` — Botões & Controles Nativos**
   - `.buttonStyle(.glass)` / `.glassProminent`, `.glassEffect(.regular.interactive())`, toggles (vidro no iOS 26+), sliders táteis (haptics via `UIImpactFeedbackGenerator`), pickers segmentados em vidro, menus contextuais em vidro.
   - Controles de **tint** (cor), **opacidade** do tint, **forme** (Capsule/Circle/RoundedRectangle) e **raio** ajustáveis em tempo real com sliders.
2. **`PhysicsMorphLabView` — Física Mecânica & Morphing**
   - Sandbox **GlassEffectContainer**: arraste esferas/pílulas com o dedo (`DragGesture`) — a tensão superficial funde as formas quando ficam a menos de `spacing` (slider 0–80pt).
   - **Menu expansível elástico** (`glassEffectID` + `@Namespace`): FAB que explode em sub-botões com spring configurável (`response`, `dampingFraction`, `bounce`) — gelatina → rígido.
3. **`SiriEffectsLabView` — Efeitos iOS 27 & Siri Glow**
   - Bordas orgânicas, aurora radial e halo reativo à **toque contínuo** e à **velocidade do gesto**, + **simulação de onda sonora** (waveform), com controle de **intensidade da refração** e **velocidade**. Inspirado no padrão `haplollc/SiriGlass` — reconstrução Canvas, **não** a API oficial (não pública) do sistema Siri.
4. **`StressBackgroundLabView` — Fundos & Teste de Stress**
   - Seletor de cenários: **gradiente mesh vibrante animado**, **grade BxW de alto contraste** e **texto denso rolando** sob o vidro.
   - **Stress de GPU**: slider de **1 a 30 bolhas** de Liquid Glass com física de colisão/mola + **FPS em tempo real** (`TimelineView`) — ideal para medir o limite do Vulkan no iDroid.
5. **Painel Global — Botão flutuante + Sheet**
   - Alternância instantânea entre **Modo 1** (Liquid Glass nativo) e **Modo 2** (fallback Vulkan); requisitos de hardware iDroid; badge do modo ativo dentro de todas as abas.

---

## Requisitos

| | iPhone (nativo) | iDroid (Android) |
|---|---|---|
| iOS | iOS 26.0+ (27.2.1 recomendado) | iOS 27.2.1 (firmware iPhone 14, ~11 GB) |
| CPU | arm64 | arm64 com LSE atomics |
| RAM | — | 6 GB min · 8 GB rec. |
| Disco | — | 50 GB livres (~39 GB com IPSW local) |
| GPU | — | Adreno/Mali suportados → hardware; senão, CPU (lento) |
| Firmware | — | iOS 27.2.1 baixado pelo setup (em `tiann/iDroid`) |

> iDroid: app Android que boots o iOS 27.2.1 sem root/emulador, via `ikernel`
> (substituto do kernel XNU) + `reims-vgpu`/`metal2vulkan`. Apenas **IPAs
> não criptografados** são instalados. Confirmar/analisar o código-fonte e a
> licença Apple apropriada antes de distribuir.

---

## Como buildar e instalar no iDroid

### 1️⃣ Push para o GitHub

```bash
git init
git add .
git commit -m "feat: Liquid Glass Playground — 4 abas + fallback iDroid"
git branch -M main
git remote add origin https://github.com/<seu-usuario>/LiquidGlassPlayground.git
git push -u origin main
```

### 2️⃣ Rodar o workflow

No repositório: **Actions → Build IPA (Unencrypted) → Run workflow**
(o workflow também roda em cada `push` para `main`).

> O runner `macos-latest` precisa vir com o Xcode ≥ 26 (idearemente Xcode 27 para o iOS 27 SDK). Se seu runner não tiver Xcode 27, o projeto continua buildável contra o SDK do iOS 26 (deployment target `26.0`).

### 3️⃣ Baixar o `.ipa`

- Abra a execução do workflow → seção **Artifacts** → baixe
  `LiquidGlassPlayground.ipa` (duração de 30 dias).
- ⚠️ O `.ipa` é **não assinado** (sha-less / não criptografado) — é a saída do GitHub Actions para sideloading, **nunca** suba para a App Store.

### 4️⃣ Instalar no iDroid

1. Instale o app **iDroid** (`.apk`) do release `tiann/iDroid`.
2. No setup, permita que o iDroid baixie o firmware (~11 GB) ou escolha um IPSW local.
3. Com o iDroid aberto: **compartilhe o `.ipa` com o iDroid** ("Share" → iDroid) **ou** abra o arquivo com **"Install in iOS"**.
4. O app aparece no Home Screen; abra-o como qualquer app.

No iDroid, use o FAB **iDroid** (canto superior direito) para alternar entre o **Modo 1** (nativo) e o **Modo 2** (Fallback Vulkan leve) conforme a GPU ficar ou não aguentando o stress.

---

## Notas de arquitetura & honestidade

- **Ordem de modificadores:** `.glassEffect` aplica-se **após** `.padding()`, frame e afins; `glassEffectID`/union/transition vêm após o `.glassEffect` (regra oficial do Xcode).
- **Glass + Container:** elementos glass irmãos ficam dentro de um `GlassEffectContainer` — glass não amostra outro glass, e containers dão consistência de interpolação e morphing.
- **Modo iDroid (fallback):** `.ultraThinMaterial` + borda especular 0.5pt; sem `GlassEffectContainer` — consome GPU mínima e mantém o mínimo visual (legibilidade adaptativa).
- **iOS 27:** apenas `.glassEffect`/`.glassEffectID`/`GlassEffectContainer`/`.buttonStyle(.glass/.glassProminent)` são APIs reais e documentadas (iOS 26+). Os efeitos "Siri Glow" são **simulações Canvas** — a API real não é pública e não existe no SDK iOS público.
- O app **não** usa CloudKit, StoreKit, Sign in with Apple, APNs, HealthKit ou FaceID. Sem dependências além do SDK do iOS.

## Liabildagem e licença

Código de distribuição pessoal/uso próprio. O firmware iOS e os binários são propriedade da Apple — o iDroid não os distribui; apenas os baixa para o seu dispositivo, respeitando a licença Apple (verificar os termos antes de redistribuir).
