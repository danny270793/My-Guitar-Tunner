import SwiftUI

/// Flat rounded surface for the note readout or a status message. Content
/// never gets glass; the controls around it do.
struct TunerCard<Content: View>: View {
  @ViewBuilder let content: Content

  var body: some View {
    content
      .frame(maxWidth: .infinity)
      .padding(.horizontal, 28)
      .padding(.vertical, 36)
      .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 32, style: .continuous))
      .frame(maxWidth: 400)
      .padding(.horizontal)
  }
}

/// Icon plus a centered message, e.g. "Play a note" or a permission error.
struct TunerMessage: View {
  let symbol: String
  let message: String
  var color: Color = .secondary

  var body: some View {
    VStack(spacing: 16) {
      Image(systemName: symbol).font(.system(size: 48)).foregroundStyle(color).accessibilityHidden(true)
      Text(message).font(.title3).multilineTextAlignment(.center).foregroundStyle(.secondary)
    }
  }
}

/// Large note name with its frequency underneath.
struct NoteReadout: View {
  let note: String
  let frequency: Double
  var highlight = false
  @ScaledMetric(relativeTo: .largeTitle) private var size = 96

  var body: some View {
    VStack(spacing: 8) {
      Text(note)
        .font(.system(size: size, weight: .bold, design: .rounded))
        .foregroundStyle(highlight ? Color.green : .primary)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .contentTransition(.interpolate)
      Text(L("hz", String(format: "%.1f", frequency)))
        .font(.title3)
        .monospacedDigit()
        .foregroundStyle(.secondary)
    }
    .animation(.smooth(duration: 0.2), value: highlight)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(note)
    .accessibilityValue(L("hz", String(format: "%.1f", frequency)))
  }
}
