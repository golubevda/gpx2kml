package com.github.golubevda.gpx2kml.extension

import com.github.golubevda.gpx2kml.TemplateConstants
import com.github.golubevda.gpx2kml.link.GeoLinkGenerator
import com.github.golubevda.gpx2kml.util.LogUtils
import com.github.golubevda.gpx2kml.util.RegexGroupReplacer
import net.sf.saxon.expr.XPathContext
import net.sf.saxon.lib.ExtensionFunctionCall
import net.sf.saxon.om.Sequence
import net.sf.saxon.om.StructuredQName
import net.sf.saxon.value.SequenceType
import net.sf.saxon.value.StringValue
import java.util.regex.Pattern

/**
 * @author Dmitry Golubev
 */
class Coordinates2LinksReplacer : CoordinatesLinkFunctionBase() {

    override fun getFunctionQName(): StructuredQName {
        return TemplateConstants.QNAME_REPLACE_COORDINATES_FUNCTION.structuredQName
    }

    override fun getMinimumNumberOfArguments(): Int = 1

    override fun getMaximumNumberOfArguments(): Int = argumentTypes.size

    override fun getArgumentTypes(): Array<SequenceType> {
        return arrayOf(
            SequenceType.SINGLE_STRING,
            SequenceType.OPTIONAL_STRING
        )
    }

    override fun getResultType(suppliedArgumentTypes: Array<out SequenceType>?): SequenceType {
        return SequenceType.SINGLE_STRING
    }

    override fun makeCallExpression(): ExtensionFunctionCall {
        return object : ExtensionFunctionCall() {
            override fun call(context: XPathContext, arguments: Array<out Sequence>): Sequence {
                val linkGenerator = createLinkGenerator(arguments, 1)

                val text = arguments[0].head().stringValue
                val processedText = RegexGroupReplacer(WGS84_COORDS_PATTERN) { groups ->
                    val latChar = groups[1]
                    val latDeg = groups[2].toInt()
                    val latMin = groups[3].replace(",", ".").toDouble()

                    val lonChar = groups[4]
                    val lonDeg = groups[5].toInt()
                    val lonMin = groups[6].replace(",", ".").toDouble()

                    val coordsDD = wgs84toDD(
                        latChar, latDeg, latMin,
                        lonChar, lonDeg, lonMin
                    )

                    // В формате для имени в ссылке опущен символ минут ('), т.к. такие имена не работают в https://omaps.app
                    val hrefLabel = String.format(
                        "%s %02d° %.3f %s %02d° %.3f",
                        latChar.uppercase(), latDeg, latMin,
                        lonChar.uppercase(), lonDeg, lonMin
                    )
                    val href = linkGenerator.generateLink(
                        coordsDD.lat,
                        coordsDD.lon,
                        GeoLinkGenerator.DEFAULT_ZOOM_LEVEL.toDouble(),
                        hrefLabel
                    )
                    "<a href=\"$href\">${groups[0]}</a>"
                }.replace(text)

                return StringValue.makeStringValue(processedText)
            }
        }
    }

    private fun wgs84toDD(
        latChar: String,
        latDeg: Int,
        latMin: Double,
        lonChar: String,
        lonDeg: Int,
        lonMin: Double
    ): CoordsDD {
        val latDD = latDeg + (latMin / 60)
        val lonDD = lonDeg + (lonMin / 60)
        return CoordsDD(
            if ("S".equals(latChar, ignoreCase = true)) -latDD else latDD,
            if ("W".equals(lonChar, ignoreCase = true)) -lonDD else lonDD
        )
    }

    private data class CoordsDD(val lat: Double, val lon: Double)

    companion object {
        private const val DEG_FRAG = "\\d{1,2}"
        const val DEG_SIGN_FRAG = "(?:[°0]|гр)?"
        private const val MIN_FRAG = "\\d{1,2}[.,]\\d+"
        private const val MIN_SIGN_FRAG = "(?:'|мин)"

        private val logger = LogUtils.getLogger(Coordinates2LinksReplacer::class.java)

        val WGS84_COORDS_PATTERN: Pattern = Pattern.compile(
            /* фрагмент широты */
            "([NS])\\s*0*(" + DEG_FRAG + ")\\s*" + DEG_SIGN_FRAG + "\\s*0*(" + MIN_FRAG + ")\\s*" + MIN_SIGN_FRAG + "?" +
                    /* фрагмент в тексте между широтой и долготой */
                    "\\s*,?\\s*(?:<\\s*br\\s*/?\\s*>)?\\s*" +
                    /* фрагмент долготы */
                    "([EW])\\s*0*(" + DEG_FRAG + ")\\s*" + DEG_SIGN_FRAG + "\\s*0*(" + MIN_FRAG + ")(?:\\s*" + MIN_SIGN_FRAG + ")?",
            Pattern.CASE_INSENSITIVE or Pattern.MULTILINE
        )

        init {
            logger.fine("WGS84 coordinates pattern is: $WGS84_COORDS_PATTERN")
        }
    }
}
