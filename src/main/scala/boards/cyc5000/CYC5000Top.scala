package boards.cyc5000

import core.LedChaser
import spinal.core._

class CYC5000Top extends Component {
  noIoPrefix()

  val io = new Bundle {
    val clk_in = in Bool()
    val leds = out Bits(8 bits)
  }

  io.clk_in.setName("clk_in")
  io.leds.setName("leds")

  private val coreClockDomain = ClockDomain(
    clock = io.clk_in,
    config = ClockDomainConfig(resetKind = BOOT)
  )

  private val logic = new ClockingArea(coreClockDomain) {
    val chaser = new LedChaser(
      ledCount = 8,
      clockFreqHz = 12000000L,
      stepMs = 250,
      activeLow = true
    )
  }

  io.leds := ~logic.chaser.leds
}
