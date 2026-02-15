package cyc5000

import spinal.core._

class CYC5000LedChaser(
    ledCount: Int = 8,
    clockFreqHz: Long = 50000000L,
    stepMs: Int = 250,
    activeLow: Boolean = true
) extends Component {
  noIoPrefix()

  require(ledCount > 1, "ledCount must be > 1")
  require(clockFreqHz > 0, "clockFreqHz must be > 0")
  require(stepMs > 0, "stepMs must be > 0")

  val io = new Bundle {
    val clk_in = in Bool()
    val leds = out Bits(ledCount bits)
  }
  io.clk_in.setName("clk_in")
  io.leds.setName("leds")

  private val stepCycles = (clockFreqHz / 1000L) * stepMs
  require(stepCycles > 1, "stepCycles must be > 1")
  private val counterWidth = log2Up(stepCycles)
  private val ledIndexWidth = log2Up(ledCount)

  private val coreClockDomain = ClockDomain(
    clock = io.clk_in,
    config = ClockDomainConfig(resetKind = BOOT)
  )
  private val logic = new ClockingArea(coreClockDomain) {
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

    val oneHot = (U(1, ledCount bits) |<< ledIndex).asBits
    val ledBits = Bits(ledCount bits)
    ledBits := (if (activeLow) ~oneHot else oneHot)
  }

  io.leds := ~logic.ledBits
}

object CYC5000LedChaserSystemVerilog {
  def main(args: Array[String]): Unit = {
    SpinalConfig(
      targetDirectory = "hw/gen",
      defaultClockDomainFrequency = FixedFrequency(50 MHz)
    ).generateSystemVerilog(
      new CYC5000LedChaser(
        ledCount = 8,
        clockFreqHz = 50000000L,
        stepMs = 250,
        activeLow = true
      )
    )
  }
}
