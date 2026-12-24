import Accelerate
import Foundation

/// Estimates the fundamental frequency of a mono PCM frame via normalized
/// autocorrelation with parabolic interpolation around the strongest peak.
public struct PitchDetector: Sendable {
  public var minFrequency: Double
  public var maxFrequency: Double
  /// Frames quieter than this (0-1 RMS) are treated as silence.
  public var minRMS: Float

  public init(minFrequency: Double = 70, maxFrequency: Double = 1000, minRMS: Float = 0.01) {
    self.minFrequency = minFrequency
    self.maxFrequency = maxFrequency
    self.minRMS = minRMS
  }

  public func detect(_ samples: [Float], sampleRate: Double) -> Double? {
    let n = samples.count
    guard n >= 2 else { return nil }

    var rms: Float = 0
    vDSP_rmsqv(samples, 1, &rms, vDSP_Length(n))
    guard rms > minRMS else { return nil }

    let minLag = max(1, Int(sampleRate / maxFrequency))
    let maxLag = min(Int(sampleRate / minFrequency), n - 2)
    guard maxLag > minLag + 1 else { return nil }

    var ac = [Double](repeating: 0, count: maxLag + 2)
    samples.withUnsafeBufferPointer { buffer in
      guard let base = buffer.baseAddress else { return }
      for lag in 0...(maxLag + 1) {
        var sum: Float = 0
        vDSP_dotpr(base, 1, base + lag, 1, &sum, vDSP_Length(n - lag))
        ac[lag] = Double(sum)
      }
    }
    guard ac[0] > 0 else { return nil }

    var bestLag = -1
    var bestValue = 0.0
    for lag in minLag...maxLag {
      let v = ac[lag]
      if v > ac[lag - 1], v > ac[lag + 1], v > bestValue {
        bestValue = v
        bestLag = lag
      }
    }
    guard bestLag > 0, bestValue / ac[0] > 0.3 else { return nil }

    let y0 = ac[bestLag - 1], y1 = ac[bestLag], y2 = ac[bestLag + 1]
    let denominator = y0 - 2 * y1 + y2
    let shift = denominator != 0 ? 0.5 * (y0 - y2) / denominator : 0
    let refinedLag = Double(bestLag) + shift
    guard refinedLag > 0 else { return nil }

    let frequency = sampleRate / refinedLag
    guard frequency >= minFrequency, frequency <= maxFrequency else { return nil }
    return frequency
  }
}

/// Collects arbitrary-sized audio buffers into fixed-size analysis frames.
/// ~93 ms at 44.1 kHz (4096 samples) covers several periods of low E, which
/// autocorrelation needs to lock on.
public struct FrameAccumulator: Sendable {
  public static let frameSize = 4096
  private var pending: [Float] = []

  public init() {}

  public mutating func append(_ samples: [Float]) -> [[Float]] {
    pending.append(contentsOf: samples)
    var frames: [[Float]] = []
    while pending.count >= Self.frameSize {
      frames.append(Array(pending.prefix(Self.frameSize)))
      pending.removeFirst(Self.frameSize)
    }
    return frames
  }

  public mutating func reset() { pending.removeAll(keepingCapacity: true) }
}
