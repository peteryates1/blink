package boards.qmtech_ep4cgx150gx

import core.LedChaser
import spinal.core._

class QmtechEp4cgx150gxTop extends Component {
  noIoPrefix()

  val io = new Bundle {
    val clk_in = in Bool()
    val led = out Bits(7 bits)
    val pmod_j10 = out Bits(9 bits)
    val pmod_j11 = out Bits(9 bits)
  }

  io.clk_in.setName("clk_in")
  io.led.setName("led")
  io.pmod_j10.setName("pmod_j10")
  io.pmod_j11.setName("pmod_j11")

  private val coreClockDomain = ClockDomain(
    clock = io.clk_in,
    config = ClockDomainConfig(resetKind = BOOT)
  )

  private val logic = new ClockingArea(coreClockDomain) {
    val chaser = new LedChaser(
      ledCount = 8,
      clockFreqHz = 50000000L,
      stepMs = 250,
      activeLow = true
    )
  }

  io.led := logic.chaser.leds(6 downto 0)

  io.pmod_j10 := 0
  io.pmod_j11 := 0

  io.pmod_j10(8 downto 1) := logic.chaser.leds
  io.pmod_j11(8 downto 1) := logic.chaser.leds
}
