package com.github.golubevda.gpx2kml.extension

import com.github.golubevda.gpx2kml.TemplateConstants
import com.github.golubevda.gpx2kml.link.GeoLinkGenerator
import net.sf.saxon.expr.XPathContext
import net.sf.saxon.lib.ExtensionFunctionCall
import net.sf.saxon.om.Sequence
import net.sf.saxon.om.StructuredQName
import net.sf.saxon.value.DoubleValue
import net.sf.saxon.value.SequenceType
import net.sf.saxon.value.StringValue

/**
 * @author Dmitry Golubev
 */
class CoordinatesLinkGenerator : CoordinatesLinkFunctionBase() {

    override fun getFunctionQName(): StructuredQName {
        return TemplateConstants.QNAME_COORDINATES_LINK_FUNCTION.structuredQName
    }

    override fun getArgumentTypes(): Array<SequenceType> {
        return arrayOf(
            SequenceType.SINGLE_STRING,
            SequenceType.SINGLE_DOUBLE,
            SequenceType.SINGLE_DOUBLE,
            SequenceType.SINGLE_STRING
        )
    }

    override fun getResultType(suppliedArgumentTypes: Array<out SequenceType>?): SequenceType {
        return SequenceType.SINGLE_STRING
    }

    override fun makeCallExpression(): ExtensionFunctionCall {
        return object : ExtensionFunctionCall() {
            override fun call(context: XPathContext, arguments: Array<out Sequence>): Sequence {
                val linkGenerator = createLinkGenerator(arguments, 0)
                val lat = (arguments[1].materialize() as DoubleValue).doubleValue
                val lon = (arguments[2].materialize() as DoubleValue).doubleValue
                val name = getOptionalString(arguments, 3, null)

                return StringValue.makeStringValue(
                    linkGenerator.generateLink(lat, lon, GeoLinkGenerator.DEFAULT_ZOOM_LEVEL.toDouble(), name)
                )
            }
        }
    }

    private fun getOptionalString(arguments: Array<out Sequence>, num: Int, defaultValue: String?): String? {
        return if (num < arguments.size) arguments[num].head().stringValue else defaultValue
    }
}
