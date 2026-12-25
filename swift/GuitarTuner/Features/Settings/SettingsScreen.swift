import StoreKit
import SwiftUI

struct SettingsScreen: View {
  @Environment(Preferences.self) private var prefs
  @Environment(\.requestReview) private var requestReview
  @State private var showUnavailable = false
  @State private var available = false

  var body: some View {
    @Bindable var prefs = prefs
    Form {
      Section {
        Toggle(isOn: biometricBinding) {
          Label(L("settingsBiometricUnlockTitle"), systemImage: prefs.biometricSymbol)
        }
        .disabled(!available)
      } header: {
        Text(L("settingsSecuritySection"))
      } footer: {
        Text(available ? L("settingsBiometricUnlockSubtitle") : L("settingsBiometricUnavailable"))
      }

      Section(L("settingsAppearance")) {
        Picker(selection: $prefs.language) {
          ForEach(AppLanguage.allCases) { Text($0.label).tag($0) }
        } label: {
          Label(L("settingsLanguage"), systemImage: "globe")
        }
        Picker(selection: $prefs.theme) {
          ForEach(AppTheme.allCases) { Text($0.label).tag($0) }
        } label: {
          Label(L("settingsTheme"), systemImage: "paintpalette")
        }
      }


      Section(L("settingsAboutSection")) {
        NavigationLink { InfoScreen(kind: .about) } label: {
          Label(L("settingsAboutApp"), systemImage: "info.circle")
        }
        Button { requestReview() } label: {
          Label(L("settingsRateApp"), systemImage: "star")
        }
        NavigationLink { InfoScreen(kind: .privacy) } label: {
          Label(L("settingsPrivacyPolicy"), systemImage: "hand.raised")
        }
        NavigationLink { InfoScreen(kind: .terms) } label: {
          Label(L("settingsTermsOfUse"), systemImage: "doc.text")
        }
      }
    }
    .navigationTitle(L("settings"))
    .navigationBarTitleDisplayMode(.large)
    .onAppear { available = prefs.biometricAvailable }
  }

  /// Turning it on must pass one biometric check first, so a user can't lock themselves out.
  private var biometricBinding: Binding<Bool> {
    Binding(
      get: { prefs.biometricUnlock },
      set: { enable in
        guard enable else {
          prefs.biometricUnlock = false
          return
        }
        Task {
          available = prefs.biometricAvailable
          guard available else { return }
          if await prefs.authenticate(reason: L("settingsBiometricAuthReason")) {
            prefs.biometricUnlock = true
          }
        }
      })
  }
}
