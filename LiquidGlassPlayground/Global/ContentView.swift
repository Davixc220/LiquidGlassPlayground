import SwiftUI

/// Raiz da UI: 4 abas com a Tab Bar flutuante em Liquid Glass do sistema +
/// Botão Flutuante de Controle Global (abre a Drawer/Sheet de Compatibilidade iDroid).
struct ContentView: View {
    @Environment(PlaygroundState.self) private var state
    @State private var showCompat = false

    var body: some View {
        TabView {
            Tab("Botões", systemImage: "rectangle.stack") {
                ButtonsLabView()
            }
            Tab("Física", systemImage: "water.waves") {
                PhysicsMorphLabView()
            }
            Tab("Siri", systemImage: "sparkles") {
                SiriEffectsLabView()
            }
            Tab("Stress", systemImage: "bolt.fill") {
                StressBackgroundLabView()
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            GlobalControlFAB(showCompat: $showCompat)
        }
        .sheet(isPresented: $showCompat) {
            GlobalControlsSheet()
        }
    }
}

// MARK: - Floating global control button

private struct GlobalControlFAB: View {
    @Environment(PlaygroundState.self) private var state
    @Binding var showCompat: Bool

    var body: some View {
        HStack {
            Spacer()
            Button {
                showCompat = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "slider.horizontal.3")
                    Text("iDroid")
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
            }
            .buttonStyle(.plain)
            .labGlass(state, shape: LabShape(kind: .capsule))
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .padding(.bottom, 8)
        .padding(.top, 4)
        .frame(maxHeight: 44, alignment: .trailing)
    }
}
