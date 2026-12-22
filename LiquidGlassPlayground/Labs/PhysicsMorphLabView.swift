import SwiftUI

/// Aba 2 — Física mecânica & morphing.
///
/// 1. Sandbox de fusão líquida (`GlassEffectContainer` + `DragGesture`)
///    com slider de `spacing` (0–80pt).
/// 2. Menu expansível elástico (`glassEffectID` + `@Namespace`) com física de
///    mola configurável (`response`, `dampingFraction`, `bounce`).
struct PhysicsMorphLabView: View {
    @Environment(PlaygroundState.self) private var state
    @Namespace private var namespace
    @State private var blobs = Blob.defaults
    @State private var containerSize = CGSize(width: 360, height: 300)
    @State private var expanded = false
    @State private var lastSub: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    fusionSection
                    morphedFabSection
                    footerNote
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 88)
            }
            .background(AmbientBackground(scene: .vibrantMesh))
            .navigationTitle("Física & Fusão")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Section 1 — Sandbox of liquid fusion

    private var fusionSection: some View {
        PhysicsSectionCard("Fusão líquida — GlassEffectContainer") {
            Text("Arraste as esferas/pílulas com o dedo. Quando ficam a menos de `spacing` de distância, a tensão superficial as funde.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            // ── Sandbox (draggable blobs)
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(.black.opacity(0.25))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.10), lineWidth: 1))

                GlassEffectContainer(spacing: state.morphSpacing) {
                    GeometryReader { proxy in
                        ZStack {
                            ForEach(Array(blobs.enumerated()), id: \.element.id) { index, blob in
                                BlobView(
                                    kind: blob.kind,
                                    position: Binding(
                                        get: { blob.position },
                                        set: { blobs[index].position = clamped($0, proxy: proxy) }
                                    ),
                                    state: state
                                )
                            }
                        }
                        .onAppear { containerSize = proxy.size }
                        .onChange(of: proxy.size) { containerSize = $0 }
                    }
                    .frame(height: 280)
                }

                Text(fusionStatus)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isFusing ? Color.green : Color.white.opacity(0.55))
                    .padding(.top, 250)
            }
            .frame(maxWidth: .infinity, height: 300)

            labeledSlider(
                title: "Espaçamento do container",
                value: Binding(get: { state.morphSpacing }, set: { state.morphSpacing = $0 }),
                range: 0 ... 80,
                step: 1,
                format: { "\(Int($0))pt" }
            )

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    blobs = Blob.defaults
                }
            } label: {
                Label("Repor posições", systemImage: "arrow.counterclockwise")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
            }
            .buttonStyle(.glass)
            .tint(state.tintColor)
        }
    }

    // MARK: - Section 2 — Morphing FAB

    private var morphedFabSection: some View {
        PhysicsSectionCard("Menu expansível elástico — glassEffectID") {
            Text("Abra o FAB para ejetar sub-botões com física de mola. Ajuste response, dampingFraction e bounce em tempo real.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            GlassEffectContainer(spacing: state.morphSpacing) {
                VStack(spacing: 26) {
                    // Sub-buttons enter/exit — the container morphs glass with IDs
                    ZStack {
                        if expanded {
                            VStack(spacing: 12) {
                                ForEach(MorphSub.allCases, id: \.id) { sub in
                                    Button {
                                        lastSub = sub.title
                                    } label: {
                                        Image(systemName: sub.icon)
                                            .font(.title3.weight(.semibold))
                                            .foregroundStyle(.white)
                                            .frame(width: 54, height: 54)
                                    }
                                    .buttonStyle(.plain)
                                    .labGlass(state, shape: LabShape(kind: .circle))
                                    .glassEffectID(sub.id, in: namespace)
                                }
                            }
                        }
                    }
                    .frame(height: 200)

                    // Central FAB (morphs with the container)
                    Button {
                        withAnimation(morphSpring) { expanded.toggle() }
                    } label: {
                        Image(systemName: expanded ? "xmark" : "plus")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                    }
                    .buttonStyle(.plain)
                    .labGlass(state, shape: LabShape(kind: .circle))
                    .glassEffectID("fab", in: namespace)
                    .animation(morphSpring, value: expanded)
                }
            }

            if let lastSub {
                Text("Último sub-botão: \(lastSub)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 2)
            }

            labeledSlider(
                title: "response (mola)",
                value: Binding(get: { state.springResponse }, set: { state.springResponse = $0 }),
                range: 0.15 ... 1.0, step: 0.01,
                format: { "\($0, specifier: "%.2f")" }
            )

            labeledSlider(
                title: "dampingFraction (gelatina → rígido)",
                value: Binding(get: { state.springDampingFraction }, set: { state.springDampingFraction = $0 }),
                range: 0.35 ... 1.0, step: 0.01,
                format: { "\($0, specifier: "%.2f")" }
            )

            labeledSlider(
                title: "bounce (0 = rígido, 1 = elástico)",
                value: Binding(get: { state.springBounce }, set: { state.springBounce = $0 }),
                range: 0 ... 1.0, step: 0.01,
                format: { "\($0, specifier: "%.2f")" }
            )

            HStack {
                Text(expanded ? "Expandido" : "Contraído")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("response \(state.springResponse, specifier: "%.2f") · damping \(state.springDampingFraction, specifier: "%.2f") · bounce \(state.springBounce, specifier: "%.2f")")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
    }

    // MARK: - Helpers

    private var morphSpring: Animation {
        .spring(response: state.springResponse, dampingFraction: state.springDampingFraction, bounce: state.springBounce)
    }

    private var isFusing: Bool {
        minBlobDistance < state.morphSpacing
    }

    private var fusionStatus: String {
        isFusing ? "● FUSÃO — a tensão superficial puxa as formas" : "○ Separadas — aproxima as bolhas"
    }

    private var minBlobDistance: CGFloat {
        var minDistance: CGFloat = .greatestFiniteMagnitude
        for i in 0 ..< blobs.count {
            for j in (i + 1) ..< blobs.count {
                let d = hypot(
                    blobs[i].position.x - blobs[j].position.x,
                    blobs[i].position.y - blobs[j].position.y
                )
                minDistance = Swift.min(minDistance, d)
            }
        }
        return minDistance
    }

    private func clamped(_ p: CGPoint, proxy: GeometryProxy) -> CGPoint {
        let half = CGSize(width: proxy.size.width / 2, height: proxy.size.height / 2)
        let r: CGFloat = 46
        return CGPoint(
            x: CGFloat(Swift.min(Swift.max(p.x, -half.width + r), half.width - r)),
            y: CGFloat(Swift.min(Swift.max(p.y, -half.height + r), half.height - r))
        )
    }

    @ViewBuilder
    private func labeledSlider(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double = 0.01,
        format: @escaping (Double) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).labSectionLabel().foregroundStyle(.white.opacity(0.82))
                Spacer()
                Text(format(value.wrappedValue))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.55))
            }
            Slider(value: value, in: range, step: step)
                .tint(state.tintColor)
        }
    }

    // MARK: - Fusion blobs

    struct Blob: Identifiable, Equatable {
        enum Kind: Hashable, Sendable { case circle, pill }
        let id = UUID()
        var kind: Kind
        var position: CGPoint

        static let defaults: [Blob] = [
            Blob(kind: .circle, position: CGPoint(x: -95, y: -45)),
            Blob(kind: .circle, position: CGPoint(x: 95, y: -45)),
            Blob(kind: .pill,   position: CGPoint(x: 0, y: 62)),
        ]
    }

    struct MorphSub: Hashable {
        let id: String
        let icon: String
        let title: String

        static let allCases: [MorphSub] = [
            MorphSub(id: "sub-home",   icon: "house.fill",  title: "Início"),
            MorphSub(id: "sub-cam",    icon: "camera.fill", title: "Câmera"),
            MorphSub(id: "sub-notes",  icon: "doc.text.fill", title: "Notas"),
        ]
    }

    struct BlobView: View {
        let kind: Blob.Kind
        @Binding var position: CGPoint
        let state: PlaygroundState
        @State private var dragAnchor: CGPoint? = nil

        private var size: CGSize {
            kind == .pill ? CGSize(width: 116, height: 54) : CGSize(width: 68, height: 68)
        }

        private var glassShape: LabShape {
            kind == .pill ? LabShape(kind: .capsule) : LabShape(kind: .circle)
        }

        var body: some View {
            VStack(spacing: 0) {
                Image(systemName: kind == .pill ? "water.waves" : "sparkle")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: size.width, height: size.height)
            }
            .labGlass(state, shape: glassShape)
            .offset(x: position.x, y: position.y)
            .gesture(
                DragGesture()
                    .onChanged { g in
                        if dragAnchor == nil { dragAnchor = position }
                        if let anchor = dragAnchor {
                            position = CGPoint(
                                x: anchor.x + g.translation.width,
                                y: anchor.y + g.translation.height
                            )
                        }
                    }
                    .onEnded { _ in dragAnchor = nil }
            )
        }
    }

    @ViewBuilder
    func PhysicsSectionCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).labSectionTitle()
            content()
        }
        .padding(16)
        .labGlass(state, shape: LabShape(kind: .rounded, radius: 22), interactive: false)
    }

    // MARK: - Footer

    private var footerNote: some View {
        Text("Arraste até que as esferas fundem — o spacing é o parâmetro único que controla isso. Modo iDroid: usa ultraThinMaterial no lugar.")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}
