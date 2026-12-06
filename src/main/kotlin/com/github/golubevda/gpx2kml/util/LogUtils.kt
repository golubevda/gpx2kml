package com.github.golubevda.gpx2kml.util

import java.util.logging.Handler
import java.util.logging.Level
import java.util.logging.Logger

/**
 * @author Dmitry Golubev
 */
object LogUtils {

    init {
        System.setProperty("java.util.logging.SimpleFormatter.format", "[%1\$tF %1\$tT] [%4\$-6s] %5\$s %n")
    }

    fun setLevel(level: Level) {
        val logger = Logger.getLogger("")
        logger.level = level
        for (handler: Handler in logger.handlers) {
            handler.level = level
        }
    }

    fun getLogger(clazz: Class<*>): Logger {
        return Logger.getLogger(clazz.name)
    }
}
