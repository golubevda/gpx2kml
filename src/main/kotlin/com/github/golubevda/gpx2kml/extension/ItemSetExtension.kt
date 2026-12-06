package com.github.golubevda.gpx2kml.extension

import com.github.golubevda.gpx2kml.TemplateConstants
import net.sf.saxon.expr.XPathContext
import net.sf.saxon.lib.ExtensionFunctionCall
import net.sf.saxon.lib.ExtensionFunctionDefinition
import net.sf.saxon.om.Sequence
import net.sf.saxon.om.StructuredQName
import net.sf.saxon.value.BooleanValue
import net.sf.saxon.value.SequenceType

/**
 * @author Dmitry Golubev
 */
class ItemSetExtension : ExtensionFunctionDefinition() {

    private val sets = HashMap<String, MutableSet<String>>()

    override fun getFunctionQName(): StructuredQName {
        return TemplateConstants.QNAME_ADD_TO_SET_FUNCTION.structuredQName
    }

    override fun getArgumentTypes(): Array<SequenceType> {
        return arrayOf(SequenceType.SINGLE_STRING, SequenceType.SINGLE_ITEM)
    }

    override fun getResultType(suppliedArgumentTypes: Array<out SequenceType>?): SequenceType {
        return SequenceType.SINGLE_BOOLEAN
    }

    override fun makeCallExpression(): ExtensionFunctionCall {
        return object : ExtensionFunctionCall() {
            override fun call(context: XPathContext, arguments: Array<out Sequence>): Sequence {
                val set = sets.getOrPut(arguments[0].head().stringValue) { HashSet() }
                val value = arguments[1].head().stringValue
                return BooleanValue.get(set.add(value))
            }
        }
    }
}
