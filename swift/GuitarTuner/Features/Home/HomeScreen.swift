import SwiftUI

enum Route: Hashable { case auto, manual, settings }

/// Landing screen: pick auto (microphone) or manual (reference tone) mode.
struct HomeScreen: View {
  @State private var path: [Route] = []

  var body: some View {
    NavigationStack(path: $path) {
      ScrollView {
        VStack(spacing: 20) {
          Image("AppIconImage")
            .resizable()
            .frame(width: 88, height: 88)
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
            .accessibilityHidden(true)
          Text(L("appTitle")).font(.largeTitle.bold())
          GlassEffectContainer(spacing: 16) {
            VStack(spacing: 16) {
              modeCard(.auto, symbol: "waveform", title: L("autoMode"), subtitle: L("autoModeDescription"))
              modeCard(.manual, symbol: "hand.tap", title: L("manualMode"), subtitle: L("manualModeDescription"))
            }
          }
          .padding(.top, 16)
        }
        .frame(maxWidth: 400)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
      }
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button { path.append(.settings) } label: { Label(L("settings"), systemImage: "gearshape") }
        }
      }
      .navigationDestination(for: Route.self) { route in
        switch route {
        case .auto: AutoTunerScreen()
        case .manual: ManualTunerScreen()
        case .settings: SettingsScreen()
        }
      }
    }
  }

  private func modeCard(_ route: Route, symbol: String, title: String, subtitle: String) -> some View {
    Button { path.append(route) } label: {
      HStack(spacing: 16) {
        Image(systemName: symbol)
          .font(.title2)
          .foregroundStyle(.tint)
          .frame(width: 36)
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 4) {
          Text(title).font(.title3.bold()).foregroundStyle(.primary)
          Text(subtitle).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.leading)
        }
        Spacer(minLength: 0)
        Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.tertiary)
          .accessibilityHidden(true)
      }
      .padding(.vertical, 8)
      .frame(maxWidth: .infinity)
    }
    .buttonStyle(.glass)
    .buttonBorderShape(.roundedRectangle(radius: 28))
    .controlSize(.large)
  }
}
