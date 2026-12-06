package com.github.golubevda.gpx2kml

import com.beust.jcommander.Parameter
import com.github.golubevda.gpx2kml.link.LinkType
import com.github.golubevda.gpx2kml.output.OutputType

/**
 * @author Dmitry Golubev
 */
class Parameters {

    @Parameter(names = ["-h", "-help", "--help"], help = true, description = "Вывести эту справку и завершиться")
    var help: Boolean = false

    @Parameter(required = true, description = "<Путь до исходного файла GPX или директории с файлами *.gpx для преобразования>")
    var inputFile: String = ""

    @Parameter(names = ["-o", "--output"], description = "Путь для выгрузки файла *.kml")
    var outputPath: String? = null

    @Parameter(names = ["-dn", "--doc-name"], description = "Имя коллекции точек")
    var docName: String? = null

    @Parameter(names = ["-glt", "--geo-links-type"], description = "Тип генерируемых ссылок для координат")
    var geoLinkType: LinkType = LinkType.GE0

    @Parameter(names = ["-ot", "--output-type"], description = "Способ вывода результата конвертации")
    var outputType: OutputType = OutputType.KMZ

    @Parameter(names = ["-v", "--verbose"], description = "Вывод отладочной информации")
    var verbose: Boolean = false
}
