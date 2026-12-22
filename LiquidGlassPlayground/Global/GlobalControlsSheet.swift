import SwiftUI

/// Drawer / Sheet rápido — troca instantaneamente entre:
///
/// Modo 1: Liquid Glass nativo total (iOS 26/27.2.1) — `.glassEffect()` e
///         `GlassEffectContainer` puros.
/// Modo 2: Modo seguro Vulkan / iDroid (fallback) — `.ultraThinMaterial`
///         leve com borda especular de 0.5pt, para GPUs Android que "engasgam"
///         nos testes pesados.
struct GlobalControlsSheet: View {
    @Environment(PlaygroundState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                modePicker
                hardwareCard
                noteCard
                doneButton
                footerTip
            }
            .padding(20)
            .padding(.bottom, 40)
        }
        .background(Color(red: 0.045, green: 0.055, blue: 0.10).ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: "gearshape.2")
                .font(.title)
                .foregroundStyle(state.tintColor)
            Text("Compatibilidade iDroid")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("Troca o renderizador de todas as abas em tempo real — sem reiniciar o app.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }

    // MARK: Mode picker

    private var modePicker: some View {
        VStack(spacing: 10) {
            ModeCard(
                title: "Modo 1 — Liquid Glass Nativo",
                badge: "iOS 27.2.1",
                description: "Glass e containers puros: `.glassEffect`, `GlassEffectContainer`, morphing com `glassEffectID`.",
                selected: !state.droidMode,
                accent: .cyan
            ) {
                state.droidMode = false
            }

            ModeCard(
                title: "Modo 2 — Vulkan Seguro (iDroid)",
                badge: "Fallback",
                description: "`.ultraThinMaterial` leve + borda especular 0.5pt, sem GlassEffectContainer — consome GPU mínima.",
                selected: state.droidMode,
                accent: .orange
            ) {
                state.droidMode = true
            }

            HStack(spacing: 12) {
                Toggle("Modo iDroid seguro", isOn: Binding(
                    get: { state.droidMode },
                    set: { state.droidMode = $0 }
                ))
                .tint(.orange)
                .labelsHidden()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.08), in: .capsule)
                .frame(maxWidth: .infinity)
                Text(state.droidMode ? "Fallback ativo" : "Glass nativo")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    // MARK: Hardware requirements

    private var hardwareCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hardware & firmware iDroid (tiann/iDroid)").labSectionTitle()
            ForEach(HardwareReq.allCases, id: \.title) { req in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: req.icon)
                        .foregroundStyle(state.tintColor)
                        .frame(width: 18, height: 18)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(req.title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                        Text(req.detail)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.55))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.06), in: .rect(cornerRadius: 20))
    }

    // MARK: Notes

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Apple / firmware").labSectionTitle()
            Text("iDroid roda o iOS 27.2.1 em hardware Apple (binários não recompilados). Firmware ~11 GB baixado no setup. Apps com código criptografado não funcionam — apenas IPAs não criptografados (do GitHub Actions ou de builds locais) são instalados pelo iDroid.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.06), in: .rect(cornerRadius: 20))
    }

    private var doneButton: some View {
        Button { dismiss() } label: {
            Text("Concluir")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.glassProminent)
        .tint(state.tintColor)
    }

    private var footerTip: some View {
        Text("Modo 1 usa GPU Metal — o iDroid a traduz para Vulkan via reims-vgpu / metal2vulkan.")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.4))
            .multilineTextAlignment(.center)
    }

    struct HardwareReq: Identifiable {
        let title: String
        let detail: String
        let icon: String
        var id: String { title }

        static let allCases: [HardwareReq] = [
            .init(title: "CPU", detail: "arm64 com LSE atomics (Cortex-A55 costuma, A53/A73 não).", icon: "cpu"),
            .init(title: "Kernel Linux", detail: "4.19+ — sem proteção de ponteiro (PAC); ou ≥ 5.13 com controle de PAC (GKI 5.10+).", icon: "terminal"),
            .init(title: "Memória", detail: "6 GB mínimo (iOS 27 precisa) — 8 GB recomendado.", icon: "memorychip"),
            .init(title: "Armazenamento", detail: "50 GB livres (~39 GB com IPSW local).", icon: "externaldrive"),
            .init(title: "GPU", detail: "Adreno 740, Mali G715/Mali-G79 etc. — senão CPU lenta (Pixel 6).", icon: "paintbrush.pointed"),
            .init(title: "Firmware", detail: "iOS 27.2.1 · iPhone 14 (~11 GB, baixado no setup).", icon: "arrow.down.app"),
        ]
    }

    struct ModeCard: View {
        let title: String
        let badge: String
        let description: String
        let selected: Bool
        let accent: Color
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .stroke(selected ? accent : .white.opacity(0.3), lineWidth: 2)
                            .frame(width: 22, height: 22)
                        if selected {
                            Circle().fill(accent).frame(width: 12, height: 12)
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(badge)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(accent)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(accent.opacity(0.14), in: .capsule)
                        }
                        Text(description)
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(selected ? accent.opacity(0.12) : Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(selected ? accent : Color.white.opacity(0.12), lineWidth: selected ? 2.5 : 1)
                    )
            )
        }
    }
}
