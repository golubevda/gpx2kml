package com.github.golubevda.gpx2kml.util

import java.util.regex.Pattern

/**
 * @author Dmitry Golubev
 */
class RegexGroupReplacer(
    private val pattern: Pattern,
    private val replaceFunction: (List<String>) -> String
) {

    fun replace(original: String): String {
        val matcher = pattern.matcher(original)

        val result = StringBuilder()
        var lastMatchEnd = 0
        var lastPart = original
        while (matcher.find()) {
            val groups = ArrayList<String>(matcher.groupCount() + 1)
            groups.add(matcher.group())
            for (groupNum in 1..matcher.groupCount()) {
                groups.add(matcher.group(groupNum))
            }

            val start = matcher.start()
            val end = matcher.end()

            result.append(original, lastMatchEnd, start)
                .append(replaceFunction(groups))

            lastPart = original.substring(end)
            lastMatchEnd = end
        }

        return result.append(lastPart).toString()
    }
}
