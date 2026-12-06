package com.github.golubevda.gpx2kml.link

import java.net.URLEncoder

/**
 * @author Dmitry Golubev
 */
abstract class Ge0BasedLinkGenerator(private val schemaSuffix: String) : GeoLinkGenerator {

    override fun generateLink(lat: Double, lon: Double, zoom: Double, name: String?): String {
        val result = StringBuilder(schemaSuffix)

        val zoomI = if (zoom <= 4) 0 else if (zoom >= 19.75) 63 else ((zoom - 4) * 4).toInt()
        result.append(base64Char(zoomI))

        result.append(latLonToString(lat, lon))

        val linkName = name?.takeUnless { it.isBlank() }
        if (linkName != null) {
            result.append('/').append(URLEncoder.encode(transformName(linkName), "UTF-8"))
        }

        return result.toString()
    }

    private fun base64Char(x: Int): Char {
        return BASE64_CHARS[x]
    }

    private fun latLonToString(lat: Double, lon: Double): String {
        val latI = latToInt(lat, (1 shl K_MAX_COORD_BITS) - 1)
        val lonI = lonToInt(lon, (1 shl K_MAX_COORD_BITS) - 1)

        val result = CharArray(LINK_COORDS_PART_LENGTH)
        var shift = K_MAX_COORD_BITS - 3
        for (i in 0 until LINK_COORDS_PART_LENGTH) {
            val latBits = latI shr shift and 7
            val lonBits = lonI shr shift and 7

            val nextByte =
                ((latBits shr 2 and 1) shl 5) or
                        ((lonBits shr 2 and 1) shl 4) or
                        ((latBits shr 1 and 1) shl 3) or
                        ((lonBits shr 1 and 1) shl 2) or
                        ((latBits and 1) shl 1) or
                        (lonBits and 1)

            result[i] = base64Char(nextByte)
            shift -= 3
        }
        return String(result)
    }

    // Map latitude: [-90, 90] -> [0, maxValue]
    private fun latToInt(lat: Double, maxValue: Int): Int {
        // M = maxValue, L = maxValue-1
        // lat: -90                        90
        //   x:  0     1     2       L     M
        //       |--+--|--+--|--...--|--+--|
        //       000111111222222...LLLLLMMMM

        val x = (lat + 90.0) / 180.0 * maxValue
        return if (x < 0) 0 else if (x > maxValue) maxValue else (x + 0.5).toInt()
    }

    // Map longitude: [-180, 180) -> [0, maxValue]
    private fun lonToInt(lon: Double, maxValue: Int): Int {
        val x = (lonIn180180(lon) + 180.0) / 360.0 * (maxValue + 1.0) + 0.5
        return if (x <= 0 || x >= maxValue + 1) 0 else x.toInt()
    }

    // Make lon in [-180, 180)
    private fun lonIn180180(lon: Double): Double {
        if (lon >= 0) {
            return lon + 180.0 % 360.0 - 180.0
        }

        // Handle the case of l = -180
        val l = (lon - 180.0) % 360.0 + 180.0
        return if (l < 180.0) l else l - 360.0
    }

    // Replaces ' ' with '_' and vice versa.
    private fun transformName(name: String): String {
        val result = name.toCharArray()
        for (i in result.indices) {
            if (result[i] == ' ') {
                result[i] = '_'
            } else if (result[i] == '_') {
                result[i] = ' '
            }
        }
        return String(result)
    }

    companion object {
        private const val K_MAX_POINT_BYTES = 10
        private const val K_MAX_COORD_BITS = K_MAX_POINT_BYTES * 3
        private const val LINK_COORDS_PART_LENGTH = 9

        private const val BASE64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
    }
}
