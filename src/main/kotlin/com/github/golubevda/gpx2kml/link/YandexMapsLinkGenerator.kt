package com.github.golubevda.gpx2kml.link

import com.github.golubevda.gpx2kml.util.NumberUtils
import com.github.golubevda.gpx2kml.util.UrlBuilder

/**
 * @author Dmitry Golubev
 */
class YandexMapsLinkGenerator : GeoLinkGenerator {

    override fun generateLink(lat: Double, lon: Double, zoom: Double, name: String?): String {
        val latStr = NumberUtils.format(lat, GeoLinkGenerator.GPX_COORDINATES_FRACTIONAL_DIGITS, '.')
        val lonStr = NumberUtils.format(lon, GeoLinkGenerator.GPX_COORDINATES_FRACTIONAL_DIGITS, '.')

        return UrlBuilder().setPath("https://yandex.ru/maps")
            .addParam("ll", "$lonStr,$latStr")
            .addParam("whatshere[point]", "$lonStr,$latStr")
            .addParam("z", GeoLinkGenerator.DEFAULT_ZOOM_LEVEL.toString())
            .build()
    }
}
