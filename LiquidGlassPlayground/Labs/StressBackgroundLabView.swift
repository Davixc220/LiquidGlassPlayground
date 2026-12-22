import SwiftUI

/// Aba 4 — Fundo & Teste de Stress.
///
/// Seletor de cenários (mesh, grade, texto denso) e, no topo, um contador de
/// FPS em tempo real. As bolhas de Liquid Glass flutuantes com mola/colisão
/// estromam a GPU (Vulkan no iDroid) para medir o limite — daí o FPS meter.
struct StressBackgroundLabView: View {
    @Environment(PlaygroundState.self) private var state

    @State private var blobs: [StressBlob] = []
    @State private var bounds = CGSize(width: 360, height: 620)
    @State private var lastTime: TimeInterval = 0

    struct StressBlob: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var vx: CGFloat
        var vy: CGFloat
        var radius: CGFloat
    }

    var body: some View {
        ZStack {
            AmbientBackground(scene: state.backgroundScene)

            // ── Physics & rendering layer
            TimelineView(.animation(minimumInterval: 1.0 / 60)) { context in
                GeometryReader { proxy in
                    ZStack {
                        ForEach(blobs) { b in
                            blobView(b)
                        }
                    }
                    .onAppear {
                        bounds = proxy.size
                        syncBlobsIfNeeded()
                    }
                    .onChange(of: proxy.size) { bounds = $0 }
                    .onChange(of: context.date) { newDate in
                        physicsTick(to: newDate.timeIntervalSinceReferenceDate)
                    }
                }
            }

            // ── UI overlay (non-blocking)
            VStack(spacing: 12) {
                headerRow
                Spacer()
                controlPanel
                footerNote
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 108)
        }
        .onChange(of: state.stressBlobCount) { _ in spawnBlobs() }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Stress & Fundo")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                Text("\(blobs.count) bolhas · \(state.droidMode ? "Fallback Vulkan (ultraThinMaterial)" : "Glass nativo (Metal)")")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            FPSMeter()
        }
    }

    // MARK: - Control panel

    private var controlPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cenário de fundo").labSectionTitle()
            GlassSegmentedControl(
                selection: Binding(
                    get: { state.backgroundScene },
                    set: { state.backgroundScene = $0 }
                ),
                options: PlaygroundState.BackgroundScene.allCases.map { (value: $0, title: $0.rawValue) }
            )

            Text("Bolhas de stress — \(state.stressBlobCount)").labSectionLabel()
                .foregroundStyle(.white.opacity(0.82))
            Slider(
                value: Binding(get: { Double(state.stressBlobCount) }, set: { state.stressBlobCount = Int($0) }),
                in: 1 ... 30, step: 1
            )
            .tint(state.tintColor)
        }
        .padding(16)
        .labGlass(state, shape: LabShape(kind: .rounded, radius: 22), interactive: false)
    }

    // MARK: - Blobs

    private func blobView(_ b: StressBlob) -> some View {
        Circle()
            .fill(state.tintColor.opacity(0.08))
            .frame(width: b.radius * 2, height: b.radius * 2)
            .labGlass(state, shape: LabShape(kind: .circle))
            .offset(x: b.x - bounds.width / 2, y: b.y - bounds.height / 2)
    }

    private func spawnBlobs() {
        let count = state.stressBlobCount
        let w = max(360, bounds.width)
        let h = max(620, bounds.height)
        blobs = (0 ..< count).map { i in
            let radius: CGFloat = 22 + 20 * CGFloat(pseudoRandom(seed: i * 3 + 1))
            let x = CGFloat(w) * (0.15 + 0.7 * pseudoRandom(seed: i * 2 + 11))
            let y = CGFloat(h) * (0.18 + 0.62 * pseudoRandom(seed: i * 2 + 12))
            return StressBlob(
                x: x,
                y: y,
                vx: CGFloat(Swift.sin(Double(i) * 1.7)) * 60,
                vy: CGFloat(Swift.cos(Double(i) * 1.3)) * 60,
                radius: radius
            )
        }
    }

    private func syncBlobsIfNeeded() {
        if blobs.count != state.stressBlobCount {
            spawnBlobs()
        }
    }

    private func pseudoRandom(seed: Int) -> Double {
        // Deterministic LCG (streaming, no UnpredictableRandom usage in body)
        let x = (UInt(seed) &* 1103515245 &+ 12345) % 2147483648
        return Double(x) / 2147483648.0
    }

    // MARK: - Physics

    private func physicsTick(to now: TimeInterval) {
        guard lastTime > 0 else { lastTime = now; return }
        let dt = min(0.033, Swift.max(0.001, now - lastTime))
        lastTime = now
        guard !blobs.isEmpty else { return }

        let w = bounds.width
        let h = bounds.height
        let t = now

        for i in blobs.indices {
            var b = blobs[i]
            // gentle drift so they never fully rest
            b.vx += CGFloat(sin(t * 0.9 + Double(i) * 2.1)) * 42 * CGFloat(dt)
            b.vy += CGFloat(cos(t * 0.7 + Double(i) * 1.3)) * 42 * CGFloat(dt)
            // velocity damping
            b.vx *= 1 - 0.06 * CGFloat(dt)
            b.vy *= 1 - 0.06 * CGFloat(dt)

            b.x += b.vx * CGFloat(dt)
            b.y += b.vy * CGFloat(dt)

            let r = b.radius
            if b.x < r {
                b.x = r
                b.vx = abs(b.vx) * 0.82
            } else if b.x > w - r {
                b.x = w - r
                b.vx = -abs(b.vx) * 0.82
            }
            if b.y < r {
                b.y = r
                b.vy = abs(b.vy) * 0.82
            } else if b.y > h - r {
                b.y = h - r
                b.vy = -abs(b.vy) * 0.82
            }
            blobs[i] = b
        }

        // Soft collisions — 1 pass
        for i in 0 ..< blobs.count {
            for j in (i + 1) ..< blobs.count {
                var a = blobs[i]
                var b2 = blobs[j]
                let dx = b2.x - a.x
                let dy = b2.y - a.y
                let d = hypot(dx, dy)
                let minD = a.radius + b2.radius + 4
                if d < minD && d > 0.001 {
                    let nx = dx / d
                    let ny = dy / d
                    let overlap = (minD - d) * 0.5
                    a.x -= nx * overlap
                    a.y -= ny * overlap
                    b2.x += nx * overlap
                    b2.y += ny * overlap
                    let relativeNormal = (b2.vx - a.vx) * nx + (b2.vy - a.vy) * ny
                    if relativeNormal < 0 {
                        let jImp = -(1.0 + 0.7) * relativeNormal / 2.0
                        a.vx -= nx * jImp
                        a.vy -= ny * jImp
                        b2.vx += nx * jImp
                        b2.vy += ny * jImp
                    }
                    blobs[i] = a
                    blobs[j] = b2
                }
            }
        }
    }

    private var footerNote: Text {
        Text("1–30 bolhas · Watch FPS no canto superior · iDroid/Vulkan: >40 FPS indica GPU forte")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.4))
    }
}
