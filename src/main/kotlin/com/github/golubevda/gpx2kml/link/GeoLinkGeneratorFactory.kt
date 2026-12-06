package com.github.golubevda.gpx2kml.link

/**
 * @author Dmitry Golubev
 */
object GeoLinkGeneratorFactory {

    private val GENERATORS = mapOf(
        LinkType.OM to OmLinkGenerator(),
        LinkType.GE0 to Ge0LinkGenerator(),
        LinkType.OMAPS to OmapsLinkGenerator(),
        LinkType.YM to YandexMapsLinkGenerator(),
        LinkType.GM to GoogleMapsLinkGenerator()
    )

    fun createGenerator(linkType: LinkType): GeoLinkGenerator {
        return GENERATORS[linkType]
            ?: throw IllegalArgumentException("No generator is registered to generate links of type: $linkType")
    }
}
