import Foundation
import Testing

@testable import GuitarTunerCore

private func sine(_ frequency: Double, sampleRate: Double = 44100, n: Int = 4096) -> [Float] {
  (0..<n).map { Float(0.5 * sin(2 * .pi * frequency * Double($0) / sampleRate)) }
}

@Suite struct PitchDetectorTests {
  let detector = PitchDetector()

  @Test(arguments: GuitarString.standardTuning)
  func detectsEachStringWithinOneHertz(string: GuitarString) throws {
    let f = try #require(detector.detect(sine(string.frequency), sampleRate: 44100))
    #expect(abs(f - string.frequency) < 1)
  }

  @Test func worksAtOtherSampleRates() throws {
    let f = try #require(detector.detect(sine(110, sampleRate: 48000), sampleRate: 48000))
    #expect(abs(f - 110) < 1)
  }

  @Test func ignoresSilence() {
    #expect(detector.detect([Float](repeating: 0, count: 4096), sampleRate: 44100) == nil)
  }

  @Test func ignoresQuietNoiseBelowTheGate() {
    #expect(detector.detect(sine(110).map { $0 * 0.01 }, sampleRate: 44100) == nil)
  }
}

@Suite struct TunerReadingTests {
  @Test func a4IsInTuneAt440() throws {
    let r = try #require(TunerReading.from(frequency: 440))
    #expect(r.noteName == "A")
    #expect(r.octave == 4)
    #expect(r.isInTune)
  }

  @Test func aFlatLowEAsksToTuneUp() throws {
    let r = try #require(TunerReading.from(frequency: 81))
    #expect(r.noteName == "E")
    #expect(r.octave == 2)
    #expect(r.isFlat)
  }

  @Test func aSharpGAsksToTuneDown() throws {
    let r = try #require(TunerReading.from(frequency: 200))
    #expect(r.noteName == "G")
    #expect(r.isSharp)
  }

  @Test func namesSharpsAndNegativeOctaves() throws {
    #expect(try #require(TunerReading.from(frequency: 466.16)).noteName == "A♯")
    #expect(try #require(TunerReading.from(frequency: 16.35)).octave == 0)
  }

  @Test func rejectsNonPositiveFrequencies() {
    #expect(TunerReading.from(frequency: 0) == nil)
  }
}

@Suite struct GuitarStringTests {
  @Test func nearestUsesALogScale() {
    #expect(GuitarString.nearest(to: 100)?.id == "A2")
    #expect(GuitarString.nearest(to: 300)?.id == "E4")
    #expect(GuitarString.nearest(to: 0) == nil)
  }

  @Test func standardTuningIsLowToHigh() {
    #expect(GuitarString.standardTuning.map(\.id) == ["E2", "A2", "D3", "G3", "B3", "E4"])
  }
}

@Suite struct ToneAndFrameTests {
  @Test func toneWritesAValidMonoWAVHeader() {
    let wav = ToneGenerator().wav(frequency: 110)
    #expect(String(decoding: wav.prefix(4), as: UTF8.self) == "RIFF")
    #expect(String(decoding: wav[8..<12], as: UTF8.self) == "WAVE")
    let channels = wav[22..<24].withUnsafeBytes { $0.loadUnaligned(as: UInt16.self) }
    let dataLength = wav[40..<44].withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    #expect(channels == 1)
    #expect(Int(dataLength) == wav.count - 44)
  }

  @Test func toneLoopsOnWholePeriods() {
    let wav = ToneGenerator().wav(frequency: 82.41)
    let samples = (wav.count - 44) / 2
    let periods = Double(samples) * 82.41 / 44100
    #expect(abs(periods - periods.rounded()) < 0.01)
  }

  @Test func accumulatorEmitsFixedFrames() {
    var acc = FrameAccumulator()
    #expect(acc.append([Float](repeating: 0, count: 1000)).isEmpty)
    #expect(acc.append([Float](repeating: 0, count: 3096)).count == 1)
    let frames = acc.append([Float](repeating: 0, count: FrameAccumulator.frameSize * 2 + 5))
    #expect(frames.count == 2)
    #expect(frames.allSatisfy { $0.count == FrameAccumulator.frameSize })
  }
}
