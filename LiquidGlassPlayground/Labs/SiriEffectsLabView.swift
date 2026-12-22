import SwiftUI

/// Aba 3 — Efeitos iOS 27 & Siri Glow.
///
/// Simulação interativa de bordas orgânicas e brilho reativo estilo Siri do
/// iOS 27 (inspirado no padrão `haplollc/SiriGlass`). **Importante:** a API
/// oficial do sistema Siri/Liquid Glass 27 não é pública — isto é uma
/// reconstrução Canvas focada no visual (brilhos, bordas orgânicas, onda),
/// não uma reprodução fidelizada.
struct SiriEffectsLabView: View {
    @Environment(PlaygroundState.self) private var state
    @State private var pulseEnergy: Double = 0.35
    @State private var touchPoint: CGPoint? = nil
    @State private var lastVelocity: Double = 0
    @State private var lastGestureDate: Date = .now

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    modeBadge
                    controlsCard
                    glowStage
                    noteCard
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 88)
            }
            .background(AmbientBackground(scene: .vibrantMesh))
            .navigationTitle("Siri Effects")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Mode badge

    private var modeBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(state.droidMode ? Color.orange : Color.cyan)
                .frame(width: 7, height: 7)
            Text(state.droidMode
                 ? "Fallback Vulkan — Canvas com matérias leves"
                 : "Nativo — render liquido com Metal")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .labGlass(state, shape: LabShape(kind: .capsule), interactive: false)
    }

    // MARK: - Controls

    private var controlsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Controles").labSectionTitle()

            GlassSegmentedControl(
                selection: Binding(
                    get: { state.siriMode },
                    set: { state.siriMode = $0 }
                ),
                options: PlaygroundState.SiriMode.allCases.map { (value: $0, title: $0.rawValue) }
            )

            labeledSlider(
                title: "Intensidade da refração",
                value: Binding(get: { state.siriIntensity }, set: { state.siriIntensity = $0 }),
                range: 0.05 ... 1.0, step: 0.01,
                format: { "\(Int($0 * 100))%" }
            )

            labeledSlider(
                title: "Velocidade da animação",
                value: Binding(get: { state.siriSpeed }, set: { state.siriSpeed = $0 }),
                range: 0.1 ... 3.0, step: 0.05,
                format: { "\($0, specifier: "%.2f")x" }
            )
        }
        .padding(16)
        .labGlass(state, shape: LabShape(kind: .rounded, radius: 22), interactive: false)
    }

    // MARK: - Glow stage

    private var glowStage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(.black.opacity(0.35))
                .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.10), lineWidth: 1))

            TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                Canvas { ctx, size in
                    let t = context.date.timeIntervalSinceReferenceDate
                    drawAurora(ctx: ctx, size: size, t: t)
                    drawSiriRing(ctx: ctx, size: size, t: t)
                    drawWaveform(ctx: ctx, size: size, t: t)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))

            // Status pill (non-interactive — gestures fall through)
            VStack {
                HStack {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().stroke(.white.opacity(0.25), lineWidth: 0.5))
                        .overlay(
                            Text(statusText)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                        )
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                Spacer()
            }
            .allowsHitTesting(false)
        }
        .frame(height: 340)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { gesture in
                    touchPoint = gesture.location
                    let speed = hypot(gesture.translation.width, gesture.translation.height)
                    lastVelocity = speed * 0.04
                    pulseEnergy = min(1.0, pulseEnergy + 0.14 + speed * 0.008)
                    lastGestureDate = .now
                }
                .onEnded { _ in
                    touchPoint = nil
                }
        )
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private var statusText: String {
        if pulseEnergy > 0.55 { return "Siri · Fala ampliada" }
        switch state.siriMode {
        case .waveform: return "Siri · ouvindo"
        case .touch:    return "Siri · reagindo ao toque"
        case .velocity: return "Siri · velocidade \(Int(lastVelocity * 100))%"
        }
    }

    // MARK: - Drawing

    private func drawAurora(ctx: GraphicsContext, size: CGSize, t: Double) {
        let speed = state.siriSpeed
        let intensity = state.siriIntensity
        let energy = currentEnergy(t: t)
        let cx = size.width / 2
        let cy = size.height * 0.44
        let blobs: [(color: Color, speed: Double, delay: Double, radiusRatio: CGFloat, orbit: CGFloat)] = [
            (.cyan,      0.42, 0.0, 0.62, 0.26),
            (.purple,    0.55, 2.0, 0.55, 0.32),
            (.pink,      0.38, 4.2, 0.50, 0.30),
            (.orange,    0.62, 1.1, 0.42, 0.34),
            (.indigo,    0.48, 3.3, 0.58, 0.24),
            (.teal,      0.50, 5.0, 0.40, 0.33),
        ]
        for b in blobs {
            let angle = t * b.speed * speed + b.delay
            let x = cx + CGFloat(cos(angle)) * size.width * b.orbit
            let y = cy + CGFloat(sin(angle * 1.4)) * size.height * b.orbit * 0.9
            let r = min(size.width, size.height) * b.radiusRatio * (0.55 + 0.45 * energy)
            let path = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            let unitCenter = UnitPoint(x: (x / size.width).clamped(min: 0, max: 1), y: (y / size.height).clamped(min: 0, max: 1))
            ctx.fill(
                path,
                with: .radialGradient(
                    Gradient(colors: [b.color.opacity(0.38 * intensity * (0.5 + energy * 0.5)), b.color.opacity(0.0)]),
                    center: unitCenter,
                    startRadius: 0,
                    endRadius: r
                )
            )
        }

        // Touch halo — bright spot near the finger (toque mode)
        if state.siriMode == .touch, let touchPoint {
            let r: CGFloat = 90 + 120 * energy
            let path = Path(ellipseIn: CGRect(x: touchPoint.x - r, y: touchPoint.y - r, width: r * 2, height: r * 2))
            ctx.fill(
                path,
                with: .radialGradient(
                    Gradient(colors: [state.tintColor.opacity(0.45 * energy), state.tintColor.opacity(0)]),
                    center: UnitPoint(x: (touchPoint.x / size.width).clamped(min: 0, max: 1), y: (touchPoint.y / size.height).clamped(min: 0, max: 1)),
                    startRadius: 0,
                    endRadius: r
                )
            )
        }

        // Velocity flash — sharp burst at center (velocidade mode)
        if state.siriMode == .velocity, lastVelocity > 0.05 {
            let r: CGFloat = 120 * min(1.0, lastVelocity)
            let path = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            ctx.fill(
                path,
                with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.35 * min(1, lastVelocity) * intensity), .clear]),
                    center: UnitPoint(x: 0.5, y: 0.44),
                    startRadius: 0,
                    endRadius: r
                )
            )
        }
    }

    private func drawSiriRing(ctx: GraphicsContext, size: CGSize, t: Double) {
        let speed = state.siriSpeed
        let intensity = state.siriIntensity
        let energy = currentEnergy(t: t)
        let cx = size.width / 2
        let cy = size.height * 0.44
        let baseRadius = min(size.width, size.height) * 0.30
        let j = 6.0 * intensity

        // Organic wavy outline (Siri-style glow halo)
        var path = Path()
        let points = 160
        for i in 0 ... points {
            let theta = Double(i) / Double(points) * .pi * 2
            let wobble1 = sin(theta * 3 + t * 1.35 * speed) * j
            let wobble2 = sin(theta * 5 - t * 2.2 * speed) * j * 0.55
            let r = baseRadius + wobble1 + wobble2
            let x = cx + CGFloat(cos(theta)) * r
            let y = cy + CGFloat(sin(theta)) * r
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()

        // Soft edge glow: thick translucent underlay + 1.5pt gradient rim
        ctx.stroke(path, with: .linearGradient(
            Gradient(colors: [
                state.tintColor.opacity(0.9 * energy),
                .white.opacity(0.55 * energy),
                state.tintColor.opacity(0.35 * energy),
            ]),
            startPoint: .top,
            endPoint: .bottom
        ), lineWidth: 5.5)
        ctx.stroke(path, with: .color(.white.opacity(0.55 * energy)), lineWidth: 1.5)

        // Rotating light arc (Siri scanning beam)
        let arcStart = t * 2.1 * speed
        var arcPath = Path()
        arcPath.addArc(
            center: CGPoint(x: cx, y: cy),
            radius: baseRadius,
            startAngle: .degrees(arcStart * 180 / .pi - 8),
            endAngle: .degrees(arcStart * 180 / .pi + 210),
            clockwise: false
        )
        ctx.stroke(arcPath, with: .color(.white.opacity(0.75 * energy)), lineWidth: 3.4, lineCap: .round)
    }

    private func drawWaveform(ctx: GraphicsContext, size: CGSize, t: Double) {
        let floorY = size.height * 0.78
        let bars = 40
        let spacing = (size.width - 40) / CGFloat(bars - 1)
        let energy = currentEnergy(t: t)
        for i in 0 ..< bars {
            let x = 20 + CGFloat(i) * spacing
            let phase = t * (1.4 + Double(i % 5) * 0.32) * state.siriSpeed
            let raw = 0.5 + 0.5 * sin(phase + Double(i) * 0.55)
            let h = (6 + raw * 30) * (0.45 + 0.55 * energy) * state.siriIntensity
            let amplitudeColor = mixBarsColor(index: i, count: bars, energy: energy)
            ctx.fill(
                RoundedRectangle(cornerRadius: 1.5).path(in: CGRect(x: x - 1.5, y: floorY - h, width: 3, height: h + 6)),
                with: .color(amplitudeColor)
            )
        }
    }

    private func mixBarsColor(index: Int, count: Int, energy: Double) -> Color {
        let progress = Double(index) / Double(max(1, count - 1))
        let color: Color = progress < 0.5
            ? Color(red: 0.35, green: 0.70, blue: 1.00)
            : Color(red: 0.95, green: 0.45, blue: 1.00)
        return color.opacity(0.35 + 0.55 * energy)
    }

    private func currentEnergy(t: Double) -> Double {
        // Energy decays toward baseline every ~1s, but in waveform mode the
        // baseline itself pulses so the organic halo breathes.
        let elapsed = Date.now.timeIntervalSince(lastGestureDate)
        let decayed = pulseEnergy * exp(-elapsed * 1.6)
        let waveformPulse = (state.siriMode == .waveform) ? 0.42 + 0.30 * sin(t * 1.7 * state.siriSpeed) : 0.30
        let base = max(waveformPulse, 0.22)
        return min(1.0, base + decayed * 0.75)
    }

    // MARK: - Helpers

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

    // MARK: - Notes & footer

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notas de fidelidade").labSectionTitle()
            Text("Siri Glow é uma reconstrução Canvas (inspirada em haplollc/SiriGlass). Bordas orgânicas, halo reativo ao toque, velocidade de gesto e onda sonora são simulados — não é a API oficial do sistema Siri do iOS 27.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .labGlass(state, shape: LabShape(kind: .rounded, radius: 18), interactive: false)
    }

    private var footer: some View {
        Text("Liquid Glass Playground · Siri Effects · iOS 27.2.1 (simulação)")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.top, 2)
    }
}
