package com.github.golubevda.gpx2kml.link

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

/**
 * @author Dmitry Golubev
 */
class OMLinkGeneratorTest {

    @Test
    fun generateShortShowMapUrl() {
        val url = OmLinkGenerator().generateLink(51.506303, 85.947871, 20.0, "test_1 2 3")
        assertEquals("om://_5dMhVLO7K/test+1_2_3", url)
    }
}
