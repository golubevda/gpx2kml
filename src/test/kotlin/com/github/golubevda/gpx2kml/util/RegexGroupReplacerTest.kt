package com.github.golubevda.gpx2kml.util

import com.github.golubevda.gpx2kml.extension.Coordinates2LinksReplacer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

/**
 * @author Dmitry Golubev
 */
class RegexGroupReplacerTest {

    @Test
    fun replace() {
        val replacer = RegexGroupReplacer(Coordinates2LinksReplacer.WGS84_COORDS_PATTERN) { groups ->
            "[" + groups[0] + "]"
        }

        assertEquals(EXPECTED_TEXT, replacer.replace(TEST_TEXT))
    }

    companion object {
        val TEST_TEXT: String
        val EXPECTED_TEXT: String

        init {
            val variants = listOf(
                "N50008.714'  E85013.870'",
                "N50008.714  E85013.870",
                "N50008.714'  E85013.870",
                "N50008.714 '  E85013.870'",
                "N50 008.714 '  E85  013.870'",
                "N050 008.714 '  E085  013.870'",
                "S050 008.714 '  W085 013.870'",
                "S 050 008.714 '  W 085 013.870'",
                "N50°04.782' E85°08.041'",
                "N50°04.782', E85°08.041'",
                "N50°04.782'\nE85°08.041'",
                "N50°04.782' <br> E85°08.041'",
                "N50°04.782' <br/> E85°08.041'",
                "N50 гр 04.782 мин <br/> E85гр08.041мин",
                "N 51гр 21.318, E84 гр 33.507",
                "N 50 21.768   E 87 38.000",
                "N50°4.782' E85°8.041'",
                "S4°4.782' W7°8.041'"
            )

            TEST_TEXT = buildString(variants)
            EXPECTED_TEXT = buildString(variants.map { "[$it]" })
        }

        private fun buildString(variants: List<String>): String {
            return variants.mapIndexed { index, variant -> "$index: $variant" }
                .joinToString("\n")
        }
    }
}
