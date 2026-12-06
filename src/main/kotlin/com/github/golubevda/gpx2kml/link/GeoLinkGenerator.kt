package com.github.golubevda.gpx2kml.link

/**
 * @author Dmitry Golubev
 */
interface GeoLinkGenerator {

    fun generateLink(lat: Double, lon: Double, zoom: Double, name: String?): String

    fun generateLink(lat: Double, lon: Double, zoom: Double): String {
        return generateLink(lat, lon, zoom, null)
    }

    companion object {
        const val GPX_COORDINATES_FRACTIONAL_DIGITS = 8
        const val DEFAULT_ZOOM_LEVEL = 14
    }
}
