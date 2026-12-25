import SwiftUI

/// A semicircular gauge. The needle swings across the arc from flat (left) to sharp (right),
/// and the green band in the middle is the in-tune zone.
struct TunerDial: View {
  let cents: Double
  let inTune: Bool

  /// Position along the arc: 0 is 50 cents flat, 0.5 is in tune, 1 is 50 cents sharp.
  private var position: Double { (min(max(cents, -50), 50) + 50) / 100 }

  var body: some View {
    ZStack {
      DialArc(from: 0, to: 1)
        .stroke(.primary.opacity(0.10), style: StrokeStyle(lineWidth: 12, lineCap: .round))
      DialArc(from: 0.45, to: 0.55)
        .stroke(Color.green.opacity(0.55), style: StrokeStyle(lineWidth: 12, lineCap: .round))
      Needle(position: position)
        .stroke(inTune ? Color.green : Color.orange, style: StrokeStyle(lineWidth: 4, lineCap: .round))
        .animation(.smooth(duration: 0.2), value: position)
      Circle()
        .fill(inTune ? Color.green : Color.orange)
        .frame(width: 14, height: 14)
        .offset(y: 0)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
    .frame(width: 280, height: 150)
    .overlay(alignment: .bottomLeading) { edgeLabel("♭") }
    .overlay(alignment: .bottomTrailing) { edgeLabel("♯") }
    .animation(.smooth(duration: 0.2), value: inTune)
    .accessibilityHidden(true)
  }

  private func edgeLabel(_ text: String) -> some View {
    Text(text)
      .font(.title3.weight(.semibold))
      .foregroundStyle(.secondary)
      .offset(y: 6)
  }
}

/// A piece of the dial's circle, from one position along the arc to another.
nonisolated private struct DialArc: Shape {
  var from: Double
  var to: Double

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.maxY)
    let radius = rect.width / 2 - 12
    var path = Path()
    let steps = 64
    for step in 0...steps {
      let t = from + (to - from) * Double(step) / Double(steps)
      let angle = Double.pi + Double.pi * t
      let point = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
      if step == 0 {
        path.move(to: point)
      } else {
        path.addLine(to: point)
      }
    }
    return path
  }
}

/// The needle from the hub to the arc. It is animatable, so it swings smoothly.
nonisolated private struct Needle: Shape {
  var position: Double

  var animatableData: Double {
    get { position }
    set { position = newValue }
  }

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.maxY)
    let length = rect.width / 2 - 24
    let angle = Double.pi + Double.pi * position
    var path = Path()
    path.move(to: center)
    path.addLine(to: CGPoint(x: center.x + length * cos(angle), y: center.y + length * sin(angle)))
    return path
  }
}
