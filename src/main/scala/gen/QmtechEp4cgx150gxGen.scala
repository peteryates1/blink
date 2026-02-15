package gen

import boards.qmtech_ep4cgx150gx.QmtechEp4cgx150gxTop
import spinal.core._

object QmtechEp4cgx150gxGen {
  def main(args: Array[String]): Unit = {
    SpinalConfig(
      targetDirectory = "hw/gen/qmtech-ep4cgx150gx",
      defaultClockDomainFrequency = FixedFrequency(50 MHz)
    ).generateSystemVerilog(new QmtechEp4cgx150gxTop)
  }
}
