package com.github.golubevda.gpx2kml

import com.github.golubevda.gpx2kml.extension.Coordinates2LinksReplacer
import com.github.golubevda.gpx2kml.extension.CoordinatesLinkGenerator
import com.github.golubevda.gpx2kml.extension.ItemSetExtension
import com.github.golubevda.gpx2kml.output.OutputFactory
import net.sf.saxon.s9api.Processor
import net.sf.saxon.s9api.QName
import net.sf.saxon.s9api.XdmValue
import net.sf.saxon.s9api.XsltCompiler
import net.sf.saxon.s9api.XsltExecutable
import java.io.BufferedInputStream
import java.io.File
import java.io.OutputStream
import java.net.URI
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import javax.xml.transform.stream.StreamSource

/**
 * @author Dmitry Golubev
 */
class Gpx2KmlConverter {

    fun convert(params: Parameters) {
        val inputUris = getInputUris(params)

        val transformer = XSLT_EXECUTABLE.load30()
        val templateParams = createTemplateParams(params)
        templateParams[TemplateConstants.PARAM_INPUT_FILES] = XdmValue.makeSequence(inputUris)
        transformer.setStylesheetParameters(templateParams)

        OutputFactory.createOutputStream(params).use { os: OutputStream ->
            val destination = PROCESSOR.newSerializer(os)
            try {
                transformer.callTemplate(TemplateConstants.ENTRY_TEMPLATE_NAME, destination)
            } finally {
                destination.close()
            }
        }
    }

    private fun getInputUris(params: Parameters): Collection<URI> {
        val input = File(params.inputFile)
        require(input.exists()) { "Input file ${input.absolutePath} does not exist" }
        if (!input.isDirectory) {
            return listOf(input.toURI())
        }

        val gpxFiles = input.listFiles { pathname ->
            !pathname.isDirectory && pathname.name.lowercase().endsWith(".gpx")
        } ?: emptyArray()

        require(gpxFiles.isNotEmpty()) {
            "No *.gpx files were found in input directory ${params.inputFile}"
        }

        return gpxFiles.map { it.toURI() }.toHashSet()
    }

    private fun createTemplateParams(params: Parameters): MutableMap<QName, XdmValue> {
        val result = mutableMapOf<QName, XdmValue>()

        val docName = params.docName?.takeUnless { it.trim().isEmpty() } ?: getDefaultDocName()
        result[TemplateConstants.PARAM_DOC_NAME] = XdmValue.makeValue(docName)
        result[TemplateConstants.PARAM_GEO_LINK_TYPE] = XdmValue.makeValue(params.geoLinkType.toString())

        return result
    }

    private fun getDefaultDocName(): String {
        return "Caches " + DATE_TIME_FORMATTER.format(LocalDateTime.now())
    }

    companion object {
        private val DATE_TIME_FORMATTER = DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm:ss")

        private val PROCESSOR = Processor(false)

        private val XSLT_EXECUTABLE: XsltExecutable = compileXslt()

        private fun registerExtensions() {
            PROCESSOR.registerExtensionFunction(Coordinates2LinksReplacer())
            PROCESSOR.registerExtensionFunction(CoordinatesLinkGenerator())
            PROCESSOR.registerExtensionFunction(ItemSetExtension())
        }

        private fun compileXslt(): XsltExecutable {
            registerExtensions()

            val compiler: XsltCompiler = PROCESSOR.newXsltCompiler()
            val xsltResourcePath = "/gpx2kml.xslt"
            try {
                val xsltStream = Gpx2KmlConverter::class.java.getResourceAsStream(xsltResourcePath)
                    ?: error("XSLT resource $xsltResourcePath not found")
                BufferedInputStream(xsltStream).use { input ->
                    return compiler.compile(StreamSource(input))
                }
            } catch (e: Exception) {
                throw RuntimeException("Failed to compile XSLT document", e)
            }
        }
    }
}
