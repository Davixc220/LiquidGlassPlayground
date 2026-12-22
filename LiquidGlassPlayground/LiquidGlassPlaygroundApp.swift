import SwiftUI

/// Liquid Glass Playground — um laboratório visual completo para testar os
/// recursos, físicas e efeitos do Liquid Glass do iOS 26/27.2.1 — nativo no
/// iPhone e com modo de fallback seguro para iDroid (Vulkan).
@main
struct LiquidGlassPlaygroundApp: App {

    @State private var state = PlaygroundState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(state)
        }
    }
}
