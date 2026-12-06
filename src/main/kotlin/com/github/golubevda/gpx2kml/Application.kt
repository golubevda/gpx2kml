package com.github.golubevda.gpx2kml

import com.beust.jcommander.JCommander
import com.github.golubevda.gpx2kml.util.LogUtils
import java.util.logging.Level

/**
 * @author Dmitry Golubev
 */
object Application {

    @JvmStatic
    fun main(args: Array<String>) {
        val params = Parameters()
        val jCommander = JCommander.newBuilder().addObject(params).args(args).build()

        if (params.help) {
            jCommander.usage()
            return
        }

        LogUtils.setLevel(if (params.verbose) Level.ALL else Level.OFF)

        Gpx2KmlConverter().convert(params)
    }
}
