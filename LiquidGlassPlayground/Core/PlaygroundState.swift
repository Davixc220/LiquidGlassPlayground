import SwiftUI
import Observation

/// Global, app-wide, observable state shared across all tabs.
///
/// Swift 6 strict concurrency: the type is @MainActor-isolated, the whole app
/// only touches it from the main actor, so no Sendable ceremony is needed.
@MainActor
@Observable
final class PlaygroundState {

    // MARK: Buttons Lab — look & controls

    var shapeKind: LabShapeKind = .capsule

    enum TintOption: String, CaseIterable, Sendable {
        case cyan = "Ciano"
        case violet = "Violeta"
        case coral = "Coral"
        case lime = "Limão"
        case pink = "Rosa"
        case amber = "Âmbar"

        var color: Color {
            switch self {
            case .cyan:   return Color(red: 0.24, green: 0.82, blue: 1.00)
            case .violet: return Color(red: 0.63, green: 0.45, blue: 1.00)
            case .coral:  return Color(red: 1.00, green: 0.44, blue: 0.32)
            case .lime:   return Color(red: 0.62, green: 0.94, blue: 0.42)
            case .pink:   return Color(red: 1.00, green: 0.50, blue: 0.72)
            case .amber:  return Color(red: 1.00, green: 0.68, blue: 0.22)
            }
        }
    }

    var tintOption: TintOption = .cyan

    /// Tint opacity used on custom glass (module-side approximation, the
    /// native glass renders its own interior alpha — we modulate the tint).
    var glassOpacity: Double = 0.85

    /// Radius for rounded-rectangle glass shapes (px).
    var cornerRadius: Double = 24

    /// Interactive glass reacts to touch (tap scale + shimmer + refraction).
    var interactiveGlass: Bool = true

    /// Clear variant on/off. `.clear` is more transparent and needs a dimming
    /// layer underneath; the labs always render one.
    var clearVariant: Bool = false

    // MARK: Physics — GlassEffectContainer merge + morphing menu

    /// Spacing between the merged glass shapes, 0–80pt (only meaningful in the
    /// non-iDroid mode).
    var morphSpacing: Double = 24

    /// FAB spring tuning
    var springResponse: Double = 0.30
    var springDampingFraction: Double = 0.72
    var springBounce: Double = 0.35

    // MARK: Siri Effects

    enum SiriMode: String, CaseIterable, Sendable {
        case waveform = "Onda"
        case touch   = "Toque"
        case velocity = "Velocidade"
    }

    var siriMode: SiriMode = .waveform
    var siriIntensity: Double = 0.65   // 0.0–1.0
    var siriSpeed: Double = 0.8        // 0.1–3.0

    // MARK: Stress Background Lab

    enum BackgroundScene: String, CaseIterable, Sendable {
        case vibrantMesh = "Mesh vibrante"
        case grid         = "Grade BxW"
        case denseText    = "Texto denso"
    }

    var backgroundScene: BackgroundScene = .vibrantMesh
    var stressBlobCount: Int = 6

    // MARK: iDroid compatibility

    /// `true` = Modo Seguro Vulkan / iDroid (fallback: ultraThinMaterial leve
    /// com borda especular de 0.5pt). `false` = Liquid Glass nativo (iOS 26/27).
    var droidMode: Bool = false

    // MARK: Helpers

    var tintColor: Color { tintOption.color }

    func resetPhysicsState() {
        morphSpacing = 24
        springResponse = 0.30
        springDampingFraction = 0.72
        springBounce = 0.35
    }
}
