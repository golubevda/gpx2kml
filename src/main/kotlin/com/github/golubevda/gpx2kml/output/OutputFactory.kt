package com.github.golubevda.gpx2kml.output

import com.github.golubevda.gpx2kml.Parameters
import java.io.BufferedOutputStream
import java.io.File
import java.io.IOException
import java.io.OutputStream
import java.nio.file.Files
import java.util.zip.Deflater
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream

object OutputFactory {

    fun createOutputStream(params: Parameters): OutputStream {
        return when (params.outputType) {
            OutputType.KML -> getKmlOutputStream(params)
            OutputType.KMZ -> getKmzOutputStream(params)
            OutputType.STDOUT -> System.out
        }
    }

    private fun getKmlOutputStream(params: Parameters): OutputStream {
        return try {
            BufferedOutputStream(Files.newOutputStream(getOutputFile(params, "kml").toPath()))
        } catch (e: IOException) {
            throw RuntimeException("Failed to create output file", e)
        }
    }

    private fun getKmzOutputStream(params: Parameters): OutputStream {
        val outputFile = getOutputFile(params, "kmz")

        var zos: ZipOutputStream? = null
        try {
            val stream = SingleEntryZipOutputStream(Files.newOutputStream(outputFile.toPath()))
            zos = stream
            stream.setLevel(Deflater.BEST_COMPRESSION)
            stream.putNextEntry(ZipEntry("points.kml"))
            return stream
        } catch (e: IOException) {
            zos?.let {
                try {
                    it.close()
                } catch (ignored: IOException) {
                }
            }
            throw RuntimeException("Failed to prepare writable ZIP", e)
        }
    }

    private class SingleEntryZipOutputStream(out: OutputStream) : ZipOutputStream(out) {

        override fun close() {
            closeEntry()
            super.close()
        }
    }

    private fun getOutputFile(params: Parameters, extSuffix: String): File {
        val outputPath = params.outputPath
        return if (!outputPath.isNullOrBlank()) {
            val outputFile = File(outputPath)
            require(!(outputFile.exists() && outputFile.isDirectory)) {
                "Output file ${outputFile.absolutePath} is a directory"
            }
            outputFile
        } else {
            var outFileName = File(params.inputFile).name
            val lowerCaseName = outFileName.lowercase()
            if (lowerCaseName.endsWith(".gpx") || lowerCaseName.endsWith(".xml")) {
                outFileName = outFileName.substring(0, outFileName.length - 4)
            }
            File(outFileName + "." + extSuffix.lowercase())
        }
    }
}
