import SwiftUI

/// Glass segmented picker following Apple's pattern: a single
/// `GlassEffectContainer` wraps the segments, so the selected pill and the
/// unselected buttons share one material region and morph together.
struct GlassSegmentedControl<Value: Hashable>: View {
    @Environment(PlaygroundState.self) private var state
    @Binding var selection: Value
    let options: [(value: Value, title: String)]

    var body: some View {
        if state.droidMode {
            // Fallback: native segmented picker (system glass would still
            // render, but we stay deterministic on weak-GPU Android builds).
            Picker("Selecionar", selection: $selection) {
                ForEach(options, id: \.value) { option in
                    Text(option.title).tag(option.value)
                }
            }
            .pickerStyle(.segmented)
        } else {
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 6) {
                    ForEach(options, id: \.value) { option in
                        Button {
                            withAnimation(.bouncy(duration: 0.35)) {
                                selection = option.value
                            }
                        } label: {
                            Text(option.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(selection == option.value ? .white : .white.opacity(0.62))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(
                            selection == option.value
                                ? .regular.tint(state.tintColor).interactive()
                                : .regular.interactive()
                        )
                    }
                }
            }
        }
    }
}
