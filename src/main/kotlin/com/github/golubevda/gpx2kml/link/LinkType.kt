package com.github.golubevda.gpx2kml.link

/**
 * @author Dmitry Golubev
 */
enum class LinkType {
    GE0,
    OM,
    OMAPS,
    YM,
    GM;

    val generator: GeoLinkGenerator
        get() = GeoLinkGeneratorFactory.createGenerator(this)
}
