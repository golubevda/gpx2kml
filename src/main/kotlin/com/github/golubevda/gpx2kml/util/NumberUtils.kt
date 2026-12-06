package com.github.golubevda.gpx2kml.util

import java.text.DecimalFormat
import java.text.DecimalFormatSymbols

/**
 * @author Dmitry Golubev
 */
object NumberUtils {

    fun format(value: Double, fractionalDigits: Int, decimalSeparator: Char): String {
        val dfs = DecimalFormatSymbols()
        dfs.decimalSeparator = '.'
        val pattern = "#." + "#".repeat(fractionalDigits)
        return DecimalFormat(pattern, dfs).format(value)
    }
}
