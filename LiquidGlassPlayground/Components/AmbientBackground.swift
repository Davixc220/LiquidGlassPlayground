import SwiftUI

/// Full-bleed ambient background used by every lab.
///
/// Three scenes, all pure SwiftUI/Canvas (zero network, zero assets):
/// - `.vibrantMesh` — saturated animated blobs (mesh-like, no assets)
/// - `.grid`        — high-contrast black/white geometric grid
/// - `.denseText`   — dense monospaced text scrolling beneath the glass
struct AmbientBackground: View {
    let scene: PlaygroundState.BackgroundScene

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.05, blue: 0.10)
            switch scene {
            case .vibrantMesh: VibrantMeshScene()
            case .grid:        GridScene()
            case .denseText:   DenseTextScene()
            }
            // Subtle vignette so floating controls stay readable
            RadialGradient(
                colors: [.clear, .black.opacity(0.42)],
                center: .center,
                startRadius: 80,
                endRadius: 540
            )
        }
        .ignoresSafeArea()
    }
}

// MARK: - Vibrant mesh (animated blobs)

struct VibrantMeshScene: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60)) { context in
            Canvas { ctx, size in
                let t = context.date.timeIntervalSinceReferenceDate
                let blobs: [(color: Color, speed: CGFloat, delay: CGFloat, radiusRatio: CGFloat, orbit: CGFloat)] = [
                    (.indigo, 0.11, 0.0, 0.55, 0.28),
                    (.cyan,   0.16, 2.1, 0.45, 0.34),
                    (.pink,   0.14, 4.0, 0.50, 0.30),
                    (.orange, 0.19, 1.2, 0.42, 0.38),
                    (.purple, 0.09, 5.3, 0.60, 0.26),
                    (.teal,   0.15, 3.3, 0.44, 0.33),
                ]
                let cx = size.width / 2
                let cy = size.height / 2
                for b in blobs {
                    let angle = t * b.speed + b.delay
                    let x = cx + cos(angle) * size.width * b.orbit
                    let y = cy + sin(angle * 1.35) * size.height * b.orbit * 0.9
                    let r = min(size.width, size.height) * b.radiusRatio
                    let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                    let path = Path(ellipseIn: rect)
                    let unitCenter = UnitPoint(
                        x: (x / size.width).clamped(min: 0, max: 1),
                        y: (y / size.height).clamped(min: 0, max: 1)
                    )
                    ctx.fill(
                        path,
                        with: .radialGradient(
                            Gradient(colors: [b.color.opacity(0.50), b.color.opacity(0.0)]),
                            center: unitCenter,
                            startRadius: 0,
                            endRadius: r
                        )
                    )
                }
            }
        }
    }
}

// MARK: - High-contrast geometric grid

struct GridScene: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .color(Color(red: 0.03, green: 0.03, blue: 0.04)))

            let gridSize: CGFloat = 44
            var x: CGFloat = 0
            while x < size.width {
                var y: CGFloat = 0
                while y < size.height {
                    let isDark = (Int(x / gridSize) + Int(y / gridSize)) % 2 == 0
                    let rect = CGRect(x: x, y: y, width: gridSize, height: gridSize)
                    ctx.fill(
                        Path(rect),
                        with: .color(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.45))
                    )
                    y += gridSize
                }
                x += gridSize
            }

            var lines = Path()
            x = 0
            while x <= size.width {
                lines.move(to: CGPoint(x: x, y: 0))
                lines.addLine(to: CGPoint(x: x, y: size.height))
                x += gridSize
            }
            var y: CGFloat = 0
            while y <= size.height {
                lines.move(to: CGPoint(x: 0, y: y))
                lines.addLine(to: CGPoint(x: size.width, y: y))
                y += gridSize
            }
            ctx.stroke(lines, with: .color(.white.opacity(0.30)), lineWidth: 1.0)
        }
    }
}

// MARK: - Dense scrolling text

struct DenseTextScene: View {
    private static let samples: [String] = [
        "Liquid Glass — camada de navegação sobre o conteúdo, nunca o conteúdo em si.",
        "GlassEffectContainer: fusão visual de esferas (spacing 0–80pt).",
        "glassEffectID + @Namespace: morphing entre estados.",
        "Tint isolado para ações primárias, não decoração.",
        "Reduce Transparency: o vidro fica muito mais sólido.",
        "Interativo reage ao toque, shimmer e leve escala.",
        "iDroid: Metal -> Vulkan via reims-vgpu / metal2vulkan.",
        "iOS 27.2.1 firmware — iDroid instala IPAs não criptografados.",
        "Bolhas de stress: 1–30 vidros + FPS meter.",
        "Refração sugerida por gradientes, não simulada.",
        "Nunca empilhe vidro em cima de vidro sem container.",
        "Glass não amostra vidro de outro container.",
        "Glass cresce lateralmente durante interações.",
        "glassEffectUnion agrega esferas de mesmo ID e forma.",
        "glassEffectTransition: matchedGeometry / materialize / identity.",
        "The system glass ignores content behind — never use it for lists.",
    ]

    /// Approximate height of one text block copy (16 rows).
    private static let copyHeight: CGFloat = 560

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            VStack(spacing: 0) {
                ForEach(0 ..< 4, id: \.self) { _ in
                    VStack(spacing: 6) {
                        ForEach(Self.samples.indices, id: \.self) { i in
                            Text(Self.samples[i])
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.72))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 4)
                        }
                    }
                }
            }
            .offset(y: -(t * 26).truncatingRemainder(dividingBy: Self.copyHeight))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

// MARK: - Numeric helpers

extension CGFloat {
    func clamped(min lo: CGFloat, max hi: CGFloat) -> CGFloat {
        Swift.max(lo, Swift.min(hi, self))
    }
}
