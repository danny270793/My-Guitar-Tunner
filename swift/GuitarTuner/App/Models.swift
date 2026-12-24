import AVFoundation
import GuitarTunerCore
import SwiftUI

enum AutoTunerStatus { case idle, listening, permissionDenied }

/// Auto mode: listens to the microphone and maps the detected pitch to the
/// nearest chromatic note and guitar string.
@Observable
final class AutoTunerModel {
  private(set) var status = AutoTunerStatus.idle
  private(set) var reading: TunerReading?
  private(set) var detectedString: GuitarString?

  @ObservationIgnored private let microphone = MicrophoneCapture()
  @ObservationIgnored private var starting = false

  func start() async {
    guard status != .listening, !starting else { return }
    starting = true
    defer { starting = false }
    guard await AVAudioApplication.requestRecordPermission() else {
      status = .permissionDenied
      return
    }
    do {
      let session = AVAudioSession.sharedInstance()
      // Measurement mode turns off automatic gain and noise processing, which would bend the pitch.
      try session.setCategory(.record, mode: .measurement)
      try session.setActive(true)
      try microphone.start { [weak self] frequency in
        Task { @MainActor in self?.handle(frequency) }
      }
      status = .listening
    } catch {
      status = .permissionDenied
    }
  }

  func stop() {
    microphone.stop()
    status = .idle
    reading = nil
    detectedString = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }

  private func handle(_ frequency: Double?) {
    guard status == .listening else { return }
    reading = frequency.flatMap { TunerReading.from(frequency: $0) }
    detectedString = frequency.flatMap { GuitarString.nearest(to: $0) }
  }
}

/// Manual mode: tapping a string plays its reference tone until it is tapped again.
@Observable
final class ManualTunerModel {
  private(set) var playing: GuitarString?
  @ObservationIgnored private let player = TonePlayer()

  func toggle(_ string: GuitarString) {
    if playing == string {
      stop()
      return
    }
    do {
      try AVAudioSession.sharedInstance().setCategory(.playback)
      try AVAudioSession.sharedInstance().setActive(true)
      try player.play(frequency: string.frequency)
      playing = string
    } catch {
      stop()
    }
  }

  func stop() {
    player.stop()
    playing = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}
