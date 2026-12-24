import SwiftUI

@main
struct GuitarTunerApp: App {
  @State private var prefs = Preferences()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environment(prefs)
        .environment(\.locale, L10n.locale)
        .preferredColorScheme(prefs.theme.colorScheme)
        // Rebuild every screen when the language changes so all strings refresh.
        .id(prefs.language)
    }
  }
}

struct RootView: View {
  @Environment(Preferences.self) private var prefs
  @Environment(\.scenePhase) private var scenePhase
  // There is no sign-in, so a cold start locks too when biometrics are on.
  @State private var locked = false
  @State private var didCheckColdStart = false

  var body: some View {
    HomeScreen()
      .overlay {
        if locked {
          BiometricLockView { locked = false }
            .transition(.opacity)
        }
      }
      .animation(.smooth, value: locked)
      .onAppear {
        guard !didCheckColdStart else { return }
        didCheckColdStart = true
        locked = prefs.biometricUnlock && prefs.biometricAvailable
      }
      .onChange(of: scenePhase) { _, phase in
        // Lock as the app leaves the screen so the app switcher never shows the timer.
        if phase == .background {
          if prefs.biometricUnlock, prefs.biometricAvailable { locked = true }
        }
      }
  }
}

/// Full-screen gate shown at launch and on resume while biometric unlock is on.
struct BiometricLockView: View {
  @Environment(Preferences.self) private var prefs
  let onUnlocked: () -> Void
  @State private var busy = false

  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: "lock.fill")
        .font(.system(size: 52))
        .foregroundStyle(.tint)
        .accessibilityHidden(true)
      Text(L("biometricLockTitle")).font(.title2.bold())
      Text(L("biometricLockBody"))
        .multilineTextAlignment(.center)
        .foregroundStyle(.secondary)
      Button {
        Task { await unlock() }
      } label: {
        Label(L("biometricLockUnlockButton"), systemImage: prefs.biometricSymbol)
          .padding(.horizontal, 8)
      }
      .buttonStyle(.glassProminent)
      .controlSize(.large)
      .disabled(busy)
    }
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.background)
    .task { await unlock() }
  }

  private func unlock() async {
    guard !busy else { return }
    busy = true
    defer { busy = false }
    // Nothing left to unlock with: let the user in rather than trap them.
    if !prefs.biometricUnlock || !prefs.biometricAvailable {
      onUnlocked()
      return
    }
    if await prefs.authenticate(reason: L("settingsBiometricResumeReason")) { onUnlocked() }
  }
}
