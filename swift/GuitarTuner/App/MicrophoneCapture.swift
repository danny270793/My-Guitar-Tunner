import AVFoundation
import GuitarTunerCore

/// Streams microphone audio through the pitch detector. Nonisolated on purpose:
/// the audio tap runs on a realtime thread, so nothing here may touch the main actor.
nonisolated final class MicrophoneCapture: @unchecked Sendable {
  private let engine = AVAudioEngine()
  private let queue = DispatchQueue(label: "guitartuner.pitch-analysis")
  // Only touched on `queue`.
  private var accumulator = FrameAccumulator()

  /// Calls `onPitch` once per analysis frame with the detected frequency, or nil for silence.
  func start(onPitch: @escaping @Sendable (Double?) -> Void) throws {
    stop()
    let input = engine.inputNode
    let format = input.outputFormat(forBus: 0)
    let sampleRate = format.sampleRate
    let detector = PitchDetector()
    input.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
      guard let self, let channel = buffer.floatChannelData?[0] else { return }
      let samples = Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
      queue.async {
        for frame in self.accumulator.append(samples) {
          onPitch(detector.detect(frame, sampleRate: sampleRate))
        }
      }
    }
    try engine.start()
  }

  func stop() {
    guard engine.isRunning else { return }
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    queue.async { self.accumulator.reset() }
  }
}
