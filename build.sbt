ThisBuild / version := "0.1.0"
ThisBuild / scalaVersion := "2.12.18"
ThisBuild / organization := "com.example"

lazy val spinalVersion = "1.10.2"

lazy val root = (project in file("."))
  .settings(
    name := "cyc5000-spinal-led-chaser",
    libraryDependencies ++= Seq(
      "com.github.spinalhdl" %% "spinalhdl-core" % spinalVersion,
      "com.github.spinalhdl" %% "spinalhdl-lib" % spinalVersion
    )
  )
