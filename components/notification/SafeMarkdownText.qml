import QtQuick

Text {
    id: root

    property string sourceText: ""

    textFormat: Text.RichText
    text: renderMarkdown(sourceText)

    function escapeHtml(value) {
        return String(value)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;")
    }

    function renderInline(source) {
        let result = ""
        let index = 0

        while (index < source.length) {
            let marker = ""
            let tag = ""
            if (source.startsWith("**", index)) {
                marker = "**"
                tag = "b"
            } else if (source[index] === "*") {
                marker = "*"
                tag = "i"
            } else if (source[index] === "`") {
                marker = "`"
                tag = "tt"
            }

            if (marker !== "") {
                const end = source.indexOf(marker, index + marker.length)
                if (end > index + marker.length) {
                    result += "<" + tag + ">"
                        + escapeHtml(source.slice(index + marker.length, end))
                        + "</" + tag + ">"
                    index = end + marker.length
                    continue
                }
            }

            let end = index + 1
            while (end < source.length
                    && source[end] !== "*"
                    && source[end] !== "`") {
                end++
            }
            result += escapeHtml(source.slice(index, end))
            index = end
        }

        return result
    }

    function renderMarkdown(value) {
        const source = String(value || "")
        const truncated = source.length > 8192
        const lines = source.slice(0, 8192).replace(/\r\n?/g, "\n").split("\n")

        const rendered = lines.map(line => {
            const heading = line.match(/^ {0,3}#{1,3}\s+(.+)$/)
            if (heading)
                return "<b>" + renderInline(heading[1]) + "</b>"

            const bullet = line.match(/^ {0,3}[-*]\s+(.+)$/)
            if (bullet)
                return "• " + renderInline(bullet[1])

            return renderInline(line)
        })

        return rendered.join("<br/>") + (truncated ? "…" : "")
    }
}
