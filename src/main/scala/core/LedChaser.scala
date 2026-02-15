package core

import spinal.core._

class LedChaser(
    ledCount: Int = 8,
    clockFreqHz: Long = 50000000L,
    stepMs: Int = 250,
    activeLow: Boolean = true
) extends Area {
  require(ledCount > 1, "ledCount must be > 1")
  require(clockFreqHz > 0, "clockFreqHz must be > 0")
  require(stepMs > 0, "stepMs must be > 0")

  private val stepCycles = (clockFreqHz / 1000L) * stepMs
  require(stepCycles > 1, "stepCycles must be > 1")

  private val counterWidth = log2Up(stepCycles)
  private val ledIndexWidth = log2Up(ledCount)

  val counter = Reg(UInt(counterWidth bits))
  val ledIndex = Reg(UInt(ledIndexWidth bits))

  when(counter === U(stepCycles - 1, counterWidth bits)) {
    counter := 0
    when(ledIndex === U(ledCount - 1, ledIndexWidth bits)) {
      ledIndex := 0
    } otherwise {
      ledIndex := ledIndex + 1
    }
  } otherwise {
    counter := counter + 1
  }

  private val oneHot = (U(1, ledCount bits) |<< ledIndex).asBits
  val leds = Bits(ledCount bits)
  leds := (if (activeLow) ~oneHot else oneHot)
}
