import GuitarTunerCore
import SwiftUI

/// Row of the six strings, low E to high E. The highlighted string is green.
/// Pass `onSelect` to make the badges buttons; omit it for a display-only row.
struct StringSelector: View {
  let highlighted: GuitarString?
  var onSelect: ((GuitarString) -> Void)?

  var body: some View {
    GlassEffectContainer(spacing: 4) {
      HStack(spacing: 8) {
        ForEach(GuitarString.standardTuning) { string in
          badge(string)
        }
      }
    }
    .padding(.horizontal)
    .animation(.smooth, value: highlighted)
  }

  @ViewBuilder private func badge(_ string: GuitarString) -> some View {
    let on = string == highlighted
    let face = Text(string.name)
      .font(.title3.bold())
      .foregroundStyle(on ? .white : .primary)
      .frame(width: 48, height: 48)
      .glassEffect(.regular.tint(on ? .green : nil).interactive(onSelect != nil), in: .circle)
    if let onSelect {
      Button { onSelect(string) } label: { face }
        .buttonStyle(.plain)
        .accessibilityLabel(string.id)
        .accessibilityAddTraits(on ? .isSelected : [])
    } else {
      face
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(string.id)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
  }
}
