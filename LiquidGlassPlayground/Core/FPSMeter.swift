import SwiftUI

/// Real-time FPS meter built on `TimelineView` ("CADisplayLink-like").
///
/// Every frame computes the delta against the previous frame; the displayed
/// value is smoothed and only re-renders the label when it changes, so the
/// meter itself costs almost nothing.
struct FPSMeter: View {
    @State private var fps: Int = 60
    @State private var lastFrame: TimeInterval = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60)) { context in
            Text("\(fps) FPS")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(fps >= 50 ? Color.green.opacity(0.9) : fps >= 30 ? Color.yellow.opacity(0.95) : Color.red.opacity(0.95))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial, in: .capsule)
                .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 0.5))
                .onAppear {
                    lastFrame = context.date.timeIntervalSinceReferenceDate
                }
                .onChange(of: context.date) { newDate in
                    let now = newDate.timeIntervalSinceReferenceDate
                    let delta = now - lastFrame
                    lastFrame = now
                    guard delta > 0.001 else { return }
                    let instant = 1.0 / delta
                    let smoothed = Double(fps) * 0.90 + instant * 0.10
                    let rounded = Int(smoothed.rounded())
                    if rounded != fps { fps = rounded }
                }
        }
        .fixedSize()
    }
}
