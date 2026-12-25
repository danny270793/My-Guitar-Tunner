import SwiftUI

/// Horizontal meter showing how flat or sharp the pitch is, in cents (±50).
/// The track is content; only the moving thumb is glass, like a slider knob.
struct CentsMeter: View {
  let cents: Double
  let inTune: Bool
  let label: String

  private let range = 50.0
  private let thumb: CGFloat = 28

  var body: some View {
    let color: Color = inTune ? .green : .orange
    let position = (min(max(cents, -range), range) + range) / (2 * range)
    GeometryReader { geo in
      ZStack(alignment: .leading) {
        Capsule().fill(.primary.opacity(0.1)).frame(height: 8)
        Capsule().fill(.green.opacity(0.3)).frame(width: geo.size.width * 0.1, height: 8)
          .frame(maxWidth: .infinity)
        Circle()
          .fill(.clear)
          .frame(width: thumb, height: thumb)
          .glassEffect(.regular.tint(color), in: .circle)
          .offset(x: (geo.size.width - thumb) * position)
          .animation(.smooth(duration: 0.15), value: position)
      }
      .frame(maxHeight: .infinity)
    }
    .frame(height: thumb)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)
    .accessibilityValue(String(format: "%+.0f", cents))
  }
}
