package gen

import boards.cyc5000.CYC5000Top
import spinal.core._

object CYC5000Gen {
  def main(args: Array[String]): Unit = {
    SpinalConfig(
      targetDirectory = "hw/gen/cyc5000",
      defaultClockDomainFrequency = FixedFrequency(12 MHz)
    ).generateSystemVerilog(new CYC5000Top)
  }
}
