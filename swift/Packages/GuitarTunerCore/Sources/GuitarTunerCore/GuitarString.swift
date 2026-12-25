import Foundation

/// One string of a standard-tuned guitar.
public struct GuitarString: Hashable, Identifiable, Sendable {
  public let name: String
  public let octave: Int
  public let frequency: Double

  public init(name: String, octave: Int, frequency: Double) {
    self.name = name
    self.octave = octave
    self.frequency = frequency
  }

  public var id: String { "\(name)\(octave)" }

  /// Low E to high E, matching how strings are laid out on the instrument.
  public static let standardTuning: [GuitarString] = [
    GuitarString(name: "E", octave: 2, frequency: 82.41),
    GuitarString(name: "A", octave: 2, frequency: 110.00),
    GuitarString(name: "D", octave: 3, frequency: 146.83),
    GuitarString(name: "G", octave: 3, frequency: 196.00),
    GuitarString(name: "B", octave: 3, frequency: 246.94),
    GuitarString(name: "E", octave: 4, frequency: 329.63),
  ]

  /// The string whose frequency is perceptually closest to `frequency`
  /// (compared on a log scale, matching pitch perception).
  public static func nearest(to frequency: Double, in strings: [GuitarString] = standardTuning) -> GuitarString? {
    guard frequency > 0, !strings.isEmpty else { return nil }
    func distance(_ s: GuitarString) -> Double { abs(log2(s.frequency / frequency)) }
    return strings.reduce(strings[0]) { distance($1) < distance($0) ? $1 : $0 }
  }
}
