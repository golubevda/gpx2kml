package com.github.golubevda.gpx2kml.link

import com.github.golubevda.gpx2kml.util.NumberUtils

/**
 * @author Dmitry Golubev
 */
class GoogleMapsLinkGenerator : GeoLinkGenerator {

    override fun generateLink(lat: Double, lon: Double, zoom: Double, name: String?): String {
        return String.format(
            "https://maps.google.com/maps?q=%s,%s",
            NumberUtils.format(lat, GeoLinkGenerator.GPX_COORDINATES_FRACTIONAL_DIGITS, '.'),
            NumberUtils.format(lon, GeoLinkGenerator.GPX_COORDINATES_FRACTIONAL_DIGITS, '.')
        )
    }
}
