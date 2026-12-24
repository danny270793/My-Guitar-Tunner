import AVFoundation
import GuitarTunerCore

/// Plays a generated reference tone on loop until stopped.
final class TonePlayer {
  private var player: AVAudioPlayer?
  private var cache: [Double: Data] = [:]
  private let generator = ToneGenerator()

  func play(frequency: Double) throws {
    stop()
    let wav = cache[frequency] ?? generator.wav(frequency: frequency)
    cache[frequency] = wav
    let player = try AVAudioPlayer(data: wav, fileTypeHint: AVFileType.wav.rawValue)
    player.numberOfLoops = -1
    player.play()
    self.player = player
  }

  func stop() {
    player?.stop()
    player = nil
  }
}
