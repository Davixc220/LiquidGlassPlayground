import SwiftUI
import UIKit

/// Aba 1 — Showcase interativo de botões e controles nativos Liquid Glass.
struct ButtonsLabView: View {
    @Environment(PlaygroundState.self) private var state

    @State private var tactileValue: Double = 0.4
    @State private var lastHapticStep: Int = -1
    @State private var lastAction: String = "—"
    @State private var segment: Int = 0
    @State private var demoSize: DemoControlSize = .regular

    // MARK: Demo sizes

    enum DemoControlSize: String, CaseIterable, Sendable {
        case mini, regular, large

        var controlSize: ControlSize {
            switch self {
            case .mini:    return .mini
            case .regular: return .regular
            case .large:   return .large
            }
        }

        var title: String { self.rawValue.capitalized }
    }

    // MARK: Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    modeBadge
                    lookSettingsSection
                    shapeAndRadiusSection
                    buttonsSection
                    controlsSection
                    tipsCard
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 88)
            }
            .background(AmbientBackground(scene: .vibrantMesh))
            .navigationTitle("Botões & Controles")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: Mode badge

    private var modeBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(state.droidMode ? Color.orange : Color.green)
                .frame(width: 7, height: 7)
            Text(state.droidMode
                 ? "Modo iDroid — ultraThinMaterial leve + borda especular"
                 : "Modo Nativo — Liquid Glass iOS 26/27.2.1")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .labGlass(state, shape: LabShape(kind: .capsule), interactive: false)
    }

    // MARK: Section 1 — tint & opacity

    private var lookSettingsSection: some View {
        SectionCard("Controle de tint & opacidade") {
            HStack(spacing: 10) {
                ForEach(PlaygroundState.TintOption.allCases, id: \.self) { opt in
                    Button {
                        state.tintOption = opt
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Circle()
                            .fill(opt.color)
                            .frame(width: 34, height: 34)
                            .overlay(Circle().stroke(.white.opacity(state.tintOption == opt ? 0.9 : 0), lineWidth: 3))
                            .shadow(color: opt.color.opacity(0.55), radius: 6)
                    }
                    .buttonStyle(.plain)
                }
            }

            labeledSlider(
                title: "Opacidade do tint",
                value: Binding(
                    get: { state.glassOpacity },
                    set: { state.glassOpacity = $0 }
                ),
                range: 0.1 ... 1.0,
                step: 0.01,
                format: { "\(Int($0 * 100))%" }
            )

            toggleRow(title: "Interativo (escala / shimmer)", isOn: Binding(
                get: { state.interactiveGlass },
                set: { state.interactiveGlass = $0 }
            ))

            toggleRow(title: "Variante clara (.clear)", isOn: Binding(
                get: { state.clearVariant },
                set: { state.clearVariant = $0 }
            ))
        }
    }

    // MARK: Section 2 — shape & corner radius

    private var shapeAndRadiusSection: some View {
        SectionCard("Forma & raio") {
            HStack(spacing: 8) {
                ForEach(LabShapeKind.allCases, id: \.self) { kind in
                    let selected = state.shapeKind == kind
                    Button {
                        state.shapeKind = kind
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Text(kind.rawValue.capitalized)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selected ? .white : .white.opacity(0.65))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selected ? state.tintColor : Color.white.opacity(0.10))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            if state.shapeKind == .rounded {
                labeledSlider(
                    title: "Raio da borda",
                    value: Binding(get: { state.cornerRadius }, set: { state.cornerRadius = $0 }),
                    range: 2 ... 60,
                    step: 1,
                    format: { "\(Int($0))pt" }
                )
            } else {
                Text(state.shapeKind == .circle
                     ? "Círculo — raio automático (min 100%)"
                     : "Capsula — sem raio ajustável")
                    .labSectionLabel()
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
    }

    // MARK: Section 3 — native buttons

    private var buttonsSection: some View {
        SectionCard("Botões nativos (.glass / .glassProminent)") {
            GlassSegmentedControl(
                selection: Binding(get: { demoSize }, set: { demoSize = $0 }),
                options: DemoControlSize.allCases.map { (value: $0, title: $0.title) }
            )

            HStack(spacing: 12) {
                Button { lastAction = "Primária" } label: {
                    Text("Primária")
                }
                .buttonStyle(.glassProminent)
                .tint(state.tintColor)
                .controlSize(demoSize.controlSize)

                Button { lastAction = "Secundária" } label: {
                    Text("Secundária")
                }
                .buttonStyle(.glass)
                .tint(state.tintColor)
                .controlSize(demoSize.controlSize)
            }

            HStack(spacing: 12) {
                Button { lastAction = "Desativada" } label: {
                    Text("Desativada")
                }
                .buttonStyle(.glass)
                .controlSize(demoSize.controlSize)
                .disabled(true)
            }
        }
    }

    // MARK: Section 4 — custom glass + system controls

    private var controlsSection: some View {
        SectionCard("Vidros custom + controles táteis") {
            // Custom circular glass button
            HStack(spacing: 16) {
                Button { lastAction = "Círculo" } label: {
                    Image(systemName: "star.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                }
                .buttonStyle(.plain)
                .labGlass(state, shape: LabShape(kind: .circle))

                Button { lastAction = "Capsula custom" } label: {
                    Label("Vidro Custom", systemImage: "sparkles")
                        .foregroundStyle(.white)
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .labGlass(state, shape: LabShape(kind: state.shapeKind, radius: state.cornerRadius))
            }

            // Rounded-rect variant (always rendered to demonstrate the radius)
            Button { lastAction = "Rounded" } label: {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.5), lineWidth: 1.2)
                    .frame(height: 72)
                    .overlay(
                        Text("Rounded · \(Int(state.cornerRadius))pt")
                            .foregroundStyle(.white)
                            .font(.subheadline.weight(.semibold))
                    )
            }
            .buttonStyle(.plain)
            .labGlass(state, shape: LabShape(kind: .rounded, radius: state.cornerRadius))

            // Toggles — native, glass thumb on iOS 26+
            toggleRow(title: "Toggle nativo (vidro no iOS 26+)", isOn: Binding(
                get: { state.interactiveGlass },
                set: { state.interactiveGlass = $0 }
            ))

            // Tactile slider
            VStack(alignment: .leading, spacing: 8) {
                Text("Slider tátil")
                    .labSectionLabel()
                    .foregroundStyle(.white.opacity(0.82))
                HStack(spacing: 12) {
                    Slider(value: $tactileValue, in: 0 ... 1, step: 0.1) {
                        Text("Valor")
                    }
                    .tint(state.tintColor)
                    .onChange(of: tactileValue) { newValue in
                        let step = Int(newValue * 10)
                        if step != lastHapticStep {
                            lastHapticStep = step
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                    }
                    Text("\(Int(tactileValue * 100))%")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 44, alignment: .trailing)
                }
            }

            // Glass segmented control
            VStack(alignment: .leading, spacing: 8) {
                Text("Picker segmentado em vidro")
                    .labSectionLabel()
                    .foregroundStyle(.white.opacity(0.82))
                GlassSegmentedControl(
                    selection: $segment,
                    options: [(0, "Dia"), (1, "Semana"), (2, "Mês")]
                )
            }

            // Glass context menu (menu bar glass automatically on iOS 26+)
            VStack(alignment: .leading, spacing: 10) {
                Text("Menu contextual")
                    .labSectionLabel()
                    .foregroundStyle(.white.opacity(0.82))
                Button("Abrir menu") {}
                    .buttonStyle(.glass)
                    .contextMenu {
                        Button("Renomear") { lastAction = "Renomear" }
                        Button("Compartilhar") { lastAction = "Compartilhar" }
                        Button("Excluir", role: .destructive) { lastAction = "Excluir" }
                    }
                Text("Última ação: \(lastAction)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
    }

    // MARK: Tips card

    private var tipsCard: some View {
        SectionCard("Conselhos") {
            tipsList([
                "Use glass apenas em elementos flutuantes (toolbars, tab bars, botões), nunca em listas ou conteúdo.",
                "Vidro não pode amostrar vidro — agrupe elementos irmãos no GlassEffectContainer.",
                "Tinting só em ações primárias: tintar tudo não destaca nada.",
                "Teste com Reduce Transparency (Acessibilidade) no iPhone — o vidro fica mais sólido.",
            ])
        }
    }

    private func tipsList(_ tips: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(state.tintColor)
                        .font(.caption)
                    Text(tip)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Footer

    private var footer: some View {
        Text("Liquid Glass Playground v1.0 · iOS 26.0 → 27.2.1 · iDroid fallback seguro")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }

    // MARK: Reusable building blocks

    @ViewBuilder
    func SectionCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).labSectionTitle()
            content()
        }
        .padding(16)
        .labGlass(
            state,
            shape: LabShape(kind: .rounded, radius: 22),
            interactive: false
        )
    }

    func toggleRow(title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
                .labSectionLabel()
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(state.tintColor)
        }
    }

    @ViewBuilder
    func labeledSlider(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double = 0.01,
        format: @escaping (Double) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .labSectionLabel()
                    .foregroundStyle(.white.opacity(0.82))
                Spacer()
                Text(format(value.wrappedValue))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.55))
            }
            Slider(value: value, in: range, step: step)
                .tint(state.tintColor)
        }
    }
}
