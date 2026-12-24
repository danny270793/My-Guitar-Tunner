import GuitarTunerCore
import SwiftUI

/// Auto mode: listens to the microphone while the screen is open and the app is active.
struct AutoTunerScreen: View {
  @State private var model = AutoTunerModel()
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.openURL) private var openURL

  var body: some View {
    VStack {
      Spacer(minLength: 0)
      TunerCard { card }
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .safeAreaInset(edge: .bottom) {
      StringSelector(highlighted: model.detectedString)
        .padding(.bottom, 8)
    }
    .navigationTitle(L("autoMode"))
    .navigationBarTitleDisplayMode(.inline)
    .task { await model.start() }
    .onDisappear { model.stop() }
    .onChange(of: scenePhase) { _, phase in
      // Release the microphone while the app is in the background.
      if phase == .background { model.stop() } else if phase == .active { Task { await model.start() } }
    }
    .sensoryFeedback(.success, trigger: model.reading?.isInTune == true) { _, new in new }
  }

  @ViewBuilder private var card: some View {
    if let reading = model.reading {
      ReadingView(reading: reading)
    } else if model.status == .permissionDenied {
      VStack(spacing: 20) {
        TunerMessage(symbol: "mic.slash.fill", message: L("microphoneAccessRequired"), color: .red)
        if let url = URL(string: UIApplication.openSettingsURLString) {
          Button(L("openSettingsButton")) { openURL(url) }.buttonStyle(.glass)
        }
      }
    } else {
      TunerMessage(symbol: "waveform", message: L("playANote"))
    }
  }
}

private struct ReadingView: View {
  let reading: TunerReading

  var body: some View {
    let (label, symbol, color): (String, String, Color) =
      reading.isInTune
      ? (L("inTune"), "checkmark.circle.fill", .green)
      : reading.isFlat
        ? (L("tuneUp"), "arrow.up.circle.fill", .orange)
        : (L("tuneDown"), "arrow.down.circle.fill", .orange)

    VStack(spacing: 24) {
      NoteReadout(note: reading.noteName, frequency: reading.frequency, highlight: reading.isInTune)
      CentsMeter(cents: reading.cents, inTune: reading.isInTune, label: label)
      Label(label, systemImage: symbol)
        .font(.title3.bold())
        .foregroundStyle(color)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(color.opacity(0.18), in: .capsule)
        .contentTransition(.interpolate)
    }
    .animation(.smooth(duration: 0.2), value: reading.isInTune)
  }
}
