# Guitar Tuner — SwiftUI (iOS 26, Liquid Glass)

Native port of the [Flutter app](../flutter). Same features, strings and
`UserDefaults` keys (`language_code`, `theme_mode`, `biometric_unlock_enabled`).
No account, no network except the developer photo on the About screen. Audio is
analyzed on the device and never recorded.

Requires **Xcode 26** or later and the **iOS 26 SDK**. Auto mode needs a device
(or a simulator with a microphone) and asks for microphone access on first use.

## Quick start

```sh
open swift/GuitarTuner.xcodeproj
```

## Layout

| Path | What |
|---|---|
| `Packages/GuitarTunerCore` | Pure Swift: `GuitarString` (standard tuning, nearest string), `TunerReading` (note, octave, cents), `PitchDetector` (autocorrelation with parabolic interpolation, Accelerate), `FrameAccumulator`, `ToneGenerator` (looping reference-tone WAV). No UI. |
| `GuitarTuner/App` | App entry and Face ID lock, preferences, `MicrophoneCapture` (AVAudioEngine tap, analysis off the main thread), `TonePlayer`, `AutoTunerModel` and `ManualTunerModel`. |
| `GuitarTuner/Features` | `Home` (mode picker), `Tuner` (auto and manual), `Settings`, `Info` (About, Privacy, Terms). |
| `GuitarTuner/Components` | Cents meter, string selector, tuner card and note readout. |
| `GuitarTuner/Resources` | Assets, `Localizable.xcstrings`, `InfoPlist.xcstrings`. |

The project uses a synchronized folder, so new files under `GuitarTuner/` are
picked up by Xcode automatically.

## Tests

```sh
cd swift/Packages/GuitarTunerCore && swift test
```

## Strings

`Localizable.xcstrings` is generated from the Flutter `.arb` files (same keys)
plus `scripts/swift_only_strings.json`. After changing either:

```sh
python3 -I swift/scripts/arb_to_xcstrings.py
```

## Design (Liquid Glass)

- Standard navigation bar, toolbar and forms, so the system supplies the glass.
- Glass only on controls: the mode buttons on Home, the six string badges
  (grouped in a `GlassEffectContainer`, interactive in manual mode) and the
  cents-meter thumb. The note readout and status pill sit on a flat card, never
  glass on glass.
- Green means in tune, orange means adjust. Dynamic Type, VoiceOver labels on
  the readout, meter and strings, and haptics when the pitch locks in.
- The microphone and the reference tone stop when the screen closes or the app
  goes to the background. The Face ID lock covers the app as it leaves the
  screen. "Rate" uses the system review prompt.
