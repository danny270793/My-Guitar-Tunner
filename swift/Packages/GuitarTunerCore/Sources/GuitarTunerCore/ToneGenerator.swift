import Foundation

/// Builds a looping reference tone as an in-memory 16-bit mono WAV file.
///
/// Low strings (E2 82 Hz, A2 110 Hz) barely register as a bare sine on a phone
/// speaker, so harmonics with a sawtooth-like falloff are layered in to keep
/// the pitch audible where the fundamental itself is weak.
public struct ToneGenerator: Sendable {
  public var sampleRate: Int
  /// Length of one loop. The sample count is rounded to whole periods so the
  /// loop point lands on a zero crossing and does not click.
  public var seconds: Int

  public init(sampleRate: Int = 44100, seconds: Int = 2) {
    self.sampleRate = sampleRate
    self.seconds = seconds
  }

  private static let harmonicWeights = [1.0, 0.5, 0.33, 0.22]
  private static let masterGain = 0.9

  public func wav(frequency: Double) -> Data {
    let periods = (frequency * Double(seconds)).rounded()
    let sampleCount = Int((periods * Double(sampleRate) / frequency).rounded())
    let totalWeight = Self.harmonicWeights.reduce(0, +)
    var pcm = [Int16](repeating: 0, count: sampleCount)
    for i in 0..<sampleCount {
      let phase = 2 * Double.pi * frequency * Double(i) / Double(sampleRate)
      var sum = 0.0
      for (h, weight) in Self.harmonicWeights.enumerated() {
        sum += sin(phase * Double(h + 1)) * weight
      }
      pcm[i] = Int16((sum * Self.masterGain / totalWeight * 32767).rounded())
    }
    let data = pcm.withUnsafeBufferPointer { Data(buffer: $0) }
    return header(dataLength: data.count) + data
  }

  private func header(dataLength: Int) -> Data {
    var d = Data()
    func ascii(_ s: String) { d.append(contentsOf: Array(s.utf8)) }
    func u32(_ v: Int) { withUnsafeBytes(of: UInt32(v).littleEndian) { d.append(contentsOf: $0) } }
    func u16(_ v: Int) { withUnsafeBytes(of: UInt16(v).littleEndian) { d.append(contentsOf: $0) } }
    ascii("RIFF"); u32(36 + dataLength); ascii("WAVE")
    ascii("fmt "); u32(16); u16(1); u16(1); u32(sampleRate); u32(sampleRate * 2); u16(2); u16(16)
    ascii("data"); u32(dataLength)
    return d
  }
}
