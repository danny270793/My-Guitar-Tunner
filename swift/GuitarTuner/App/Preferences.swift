import LocalAuthentication
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
  case system, en, es
  var id: String { rawValue }
  var code: String? { self == .system ? nil : rawValue }
  var label: String {
    switch self {
    case .system: L("settingsLanguageSystem")
    case .en: L("settingsLanguageEnglish")
    case .es: L("settingsLanguageSpanish")
    }
  }
}

enum AppTheme: String, CaseIterable, Identifiable {
  case system, light, dark
  var id: String { rawValue }
  var colorScheme: ColorScheme? {
    switch self {
    case .system: nil
    case .light: .light
    case .dark: .dark
    }
  }
  var label: String {
    switch self {
    case .system: L("settingsThemeSystem")
    case .light: L("settingsThemeLight")
    case .dark: L("settingsThemeDark")
    }
  }
}

/// Persisted preferences. Same `UserDefaults` keys as the Flutter app's.
@Observable
final class Preferences {
  private let defaults = UserDefaults.standard

  var language: AppLanguage {
    didSet {
      defaults.set(language.rawValue, forKey: "language_code")
      L10n.apply(language)
    }
  }

  var theme: AppTheme {
    didSet { defaults.set(theme.rawValue, forKey: "theme_mode") }
  }

  var biometricUnlock: Bool {
    didSet { defaults.set(biometricUnlock, forKey: "biometric_unlock_enabled") }
  }

  init() {
    language = AppLanguage(rawValue: defaults.string(forKey: "language_code") ?? "") ?? .system
    theme = AppTheme(rawValue: defaults.string(forKey: "theme_mode") ?? "") ?? .system
    biometricUnlock = defaults.bool(forKey: "biometric_unlock_enabled")
    L10n.apply(language)
  }

  var biometricAvailable: Bool {
    LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
  }

  /// SF Symbol for the device's biometry (Face ID, Touch ID, Optic ID).
  var biometricSymbol: String {
    let ctx = LAContext()
    _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    switch ctx.biometryType {
    case .touchID: return "touchid"
    case .opticID: return "opticid"
    default: return "faceid"
    }
  }

  func authenticate(reason: String) async -> Bool {
    let ctx = LAContext()
    return (try? await ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)) ?? false
  }
}
