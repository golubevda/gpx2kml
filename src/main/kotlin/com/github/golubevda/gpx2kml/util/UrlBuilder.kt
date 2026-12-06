package com.github.golubevda.gpx2kml.util

/**
 * @author Dmitry Golubev
 */
class UrlBuilder {

    private var path: String = ""
    private val params: MutableList<String> = ArrayList()

    fun setPath(path: String): UrlBuilder = apply {
        this.path = path
    }

    fun addParam(name: String, value: String): UrlBuilder = apply {
        params.add(StringUtils.encodeUrl(name) + "=" + StringUtils.encodeUrl(value))
    }

    fun build(): String {
        return if (params.isEmpty()) path else path + "?" + params.joinToString("&")
    }
}
