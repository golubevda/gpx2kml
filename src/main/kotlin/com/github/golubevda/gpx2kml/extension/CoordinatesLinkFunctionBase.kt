package com.github.golubevda.gpx2kml.extension

import com.github.golubevda.gpx2kml.link.GeoLinkGenerator
import com.github.golubevda.gpx2kml.link.LinkType
import net.sf.saxon.lib.ExtensionFunctionDefinition
import net.sf.saxon.om.Sequence

/**
 * @author Dmitry Golubev
 */
abstract class CoordinatesLinkFunctionBase : ExtensionFunctionDefinition() {

    protected fun createLinkGenerator(arguments: Array<out Sequence>, linkTypeArgNum: Int): GeoLinkGenerator {
        var linkType = DEFAULT_LINK_TYPE
        if (linkTypeArgNum < arguments.size) {
            val linkTypeString = arguments[linkTypeArgNum].head().stringValue
            linkType = try {
                LinkType.valueOf(linkTypeString.trim().uppercase())
            } catch (e: IllegalArgumentException) {
                throw IllegalArgumentException("Unknown link type: $linkTypeString", e)
            }
        }
        return linkType.generator
    }

    companion object {
        private val DEFAULT_LINK_TYPE = LinkType.GE0
    }
}
