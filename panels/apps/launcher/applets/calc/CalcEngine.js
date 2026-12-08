.pragma library

function formatNumber(val) {
    if (typeof val !== "number" || !isFinite(val))
        return ""
    const rounded = Math.round(val * 1e10) / 1e10
    return String(rounded)
}

function evaluate(rawExpr) {
    const trimmed = (rawExpr || "").trim()
    if (trimmed.length === 0)
        return { valid: false, formatted: "", error: "" }

    let expr = trimmed.replace(/,/g, ".").replace(/\^/g, "**")

    const allowedTokens = [
        "sqrt", "cbrt", "abs", "sin", "cos", "tan",
        "asin", "acos", "atan", "log10", "log2", "log",
        "exp", "floor", "ceil", "round", "min", "max",
        "pow", "pi", "e"
    ]

    const tokenRegex = new RegExp("\\b(" + allowedTokens.join("|") + ")\\b", "gi")
    const replaced = expr.replace(tokenRegex, function(match) {
        const low = match.toLowerCase()
        if (low === "pi") return "(Math.PI)"
        if (low === "e") return "(Math.E)"
        if (low === "log") return "Math.log10"
        return "Math." + low
    })

    const stripped = replaced.replace(/Math\.[a-zA-Z0-9]+/g, "")
    if (!/^[0-9+\-*/().%\s]*$/.test(stripped))
        return { valid: false, formatted: "", error: "Expression invalide" }

    try {
        const fn = new Function("\"use strict\"; return (" + replaced + ");")
        const res = fn()
        if (typeof res === "number" && isFinite(res))
            return { valid: true, formatted: formatNumber(res), error: "" }
        return { valid: false, formatted: "", error: "Résultat indéfini" }
    } catch (err) {
        return { valid: false, formatted: "", error: "Expression incomplète" }
    }
}
