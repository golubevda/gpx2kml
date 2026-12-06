package com.github.golubevda.gpx2kml.util

import java.net.URLEncoder

/**
 * @author Dmitry Golubev
 */
object StringUtils {

    fun isBlank(value: String?): Boolean = value.isNullOrBlank()

    fun encodeUrl(value: String): String = URLEncoder.encode(value, "UTF-8")
}
