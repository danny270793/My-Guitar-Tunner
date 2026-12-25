import SwiftUI

/// Manual mode: the string row is the control. Tapping a string plays its
/// reference tone until it is tapped again or the screen closes.
struct ManualTunerScreen: View {
  @State private var model = ManualTunerModel()
  @Environment(\.scenePhase) private var scenePhase

  var body: some View {
    VStack {
      Spacer(minLength: 0)
      TunerCard {
        if let playing = model.playing {
          NoteReadout(note: playing.name, frequency: playing.frequency, highlight: true)
        } else {
          TunerMessage(symbol: "hand.tap", message: L("tapAStringToHear"))
        }
      }
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .safeAreaInset(edge: .bottom) {
      StringSelector(highlighted: model.playing, onSelect: model.toggle)
        .padding(.bottom, 8)
    }
    .navigationTitle(L("manualMode"))
    .navigationBarTitleDisplayMode(.inline)
    .onDisappear { model.stop() }
    .onChange(of: scenePhase) { _, phase in
      if phase == .background { model.stop() }
    }
    .sensoryFeedback(.selection, trigger: model.playing)
  }
}
