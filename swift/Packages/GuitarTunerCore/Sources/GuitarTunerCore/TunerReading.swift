import Foundation

/// A snapshot of the detected pitch mapped to the nearest chromatic note.
public struct TunerReading: Equatable, Sendable {
  public let noteName: String
  public let octave: Int
  public let frequency: Double
  public let targetFrequency: Double
  /// Deviation from the nearest note in cents. Negative is flat, positive is sharp.
  public let cents: Double

  /// Cents within this threshold are considered in tune.
  public static let inTuneThreshold = 5.0

  public var isInTune: Bool { abs(cents) <= Self.inTuneThreshold }
  public var isFlat: Bool { cents < -Self.inTuneThreshold }
  public var isSharp: Bool { cents > Self.inTuneThreshold }

  private static let noteNames = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]

  /// Maps `frequency` to the nearest chromatic note using equal temperament
  /// (A4 = `referenceA4` Hz).
  public static func from(frequency: Double, referenceA4: Double = 440) -> TunerReading? {
    guard frequency > 0 else { return nil }
    let midi = 69 + 12 * log2(frequency / referenceA4)
    let rounded = Int(midi.rounded())
    return TunerReading(
      noteName: noteNames[((rounded % 12) + 12) % 12],
      octave: Int((Double(rounded) / 12).rounded(.down)) - 1,
      frequency: frequency,
      targetFrequency: referenceA4 * pow(2, Double(rounded - 69) / 12),
      cents: (midi - Double(rounded)) * 100)
  }
}
