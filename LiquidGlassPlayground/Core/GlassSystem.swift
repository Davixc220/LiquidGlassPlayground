import SwiftUI

// MARK: - Lab shape

enum LabShapeKind: String, CaseIterable, Sendable {
    case capsule, circle, rounded
}

struct LabShape: Shape {
    var kind: LabShapeKind
    var radius: CGFloat = 24

    init(kind: LabShapeKind = .capsule, radius: CGFloat = 24) {
        self.kind = kind
        self.radius = radius
    }

    func path(in rect: CGRect) -> Path {
        switch kind {
        case .capsule:
            return Capsule().path(in: rect)
        case .circle:
            return Ellipse().path(in: rect)
        case .rounded:
            let clamped = min(radius, min(rect.width, rect.height) / 2)
            return RoundedRectangle(cornerRadius: clamped).path(in: rect)
        }
    }

    func specularStroke(lineWidth: CGFloat = 0.5) -> some View {
        self.stroke(
            LinearGradient(
                colors: [.white.opacity(0.85), .white.opacity(0.06)],
                startPoint: .top,
                endPoint: .bottom
            ),
            lineWidth: lineWidth
        )
    }
}

// MARK: - Glass construction

extension PlaygroundState {
    var labGlassStyle: Glass {
        var glass: Glass = clearVariant ? .clear : .regular
        glass = glass.tint(tintColor.opacity(glassOpacity))
        if interactiveGlass {
            glass = glass.interactive()
        }
        return glass
    }
}

extension View {
    @ViewBuilder
    func labGlass(
        _ state: PlaygroundState,
        shape: LabShape = LabShape(),
        interactive: Bool? = nil
    ) -> some View {
        if state.droidMode {
            self
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.specularStroke(lineWidth: 0.5))
                .overlay {
                    shape
                        .fill(state.tintColor.opacity(state.glassOpacity * 0.30))
                        .blendMode(.overlay)
                }
        } else {
            let effective = interactive ?? state.interactiveGlass
            self.glassEffect(
                labGlassStyle(state: state, interactive: effective),
                in: shape
            )
        }
    }
}

@MainActor
func labGlassStyle(state: PlaygroundState, interactive: Bool) -> Glass {
    var glass: Glass = state.clearVariant ? .clear : .regular
    glass = glass.tint(state.tintColor.opacity(state.glassOpacity))
    if interactive { glass = glass.interactive() }
    return glass
}

// MARK: - Lab text styles

extension Text {
    func labSectionTitle() -> some View {
        self
            .font(.caption.weight(.semibold))
            .tracking(1.6)
            .foregroundStyle(.white.opacity(0.55))
            .textCase(.uppercase)
    }

    func labSectionLabel() -> Text {
        self
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.white.opacity(0.82))
    }
}
