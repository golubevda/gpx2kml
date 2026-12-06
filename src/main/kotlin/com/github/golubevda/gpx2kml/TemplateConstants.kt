package com.github.golubevda.gpx2kml

import net.sf.saxon.s9api.QName

/**
 * @author Dmitry Golubev
 */
object TemplateConstants {

    const val NS_EXTENSION = "https://github.com/golubevda/gpx2kml"

    val ENTRY_TEMPLATE_NAME = QName.fromClarkName("main")

    val QNAME_REPLACE_COORDINATES_FUNCTION = QName(NS_EXTENSION, "replaceCoordinates")
    val QNAME_COORDINATES_LINK_FUNCTION = QName(NS_EXTENSION, "coordinatesLink")
    val QNAME_ADD_TO_SET_FUNCTION = QName(NS_EXTENSION, "addToSet")

    val PARAM_INPUT_FILES = QName.fromClarkName("inputFiles")
    val PARAM_DOC_NAME = QName.fromClarkName("docName")
    val PARAM_GEO_LINK_TYPE = QName.fromClarkName("geoLinkType")
}
