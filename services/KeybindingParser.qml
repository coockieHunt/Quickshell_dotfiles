import QtQuick

Item {
    visible: false

    function parseKeybindings(contents, includeAll) {
        const lines = contents.split("\n")
        const bindings = []
        let currentTitle = ""
        let titleAdded = false

        for (let lineIndex = 0; lineIndex < lines.length; lineIndex++) {
            const rawLine = lines[lineIndex]
            const line = rawLine.trim()

            if (includeAll) {
                const directMatch = line.match(/^hl\.bind\s*\(\s*"((?:\\.|[^"\\])*)"/)
                if (directMatch) {
                    bindings.push({
                        type: "binding",
                        shortcut: directMatch[1],
                        rawShortcut: directMatch[1],
                        description: "",
                        lineIndex: lineIndex,
                        originalLine: rawLine,
                        readOnly: true
                    })
                    continue
                }
            }

            const titleMatch = line.match(/^title\s*=\s*"((?:\\.|[^"\\])*)"/)
            if (titleMatch) {
                currentTitle = titleMatch[1]
                titleAdded = false
                continue
            }

            const bindMatch = line.match(/^\{\s*desc\s*=\s*"((?:\\.|[^"\\])*)"\s*,\s*keys\s*=\s*"((?:\\.|[^"\\])*)"/)
            const keysMatch = includeAll
                ? line.match(/^\{\s*(?:desc\s*=\s*"(?:\\.|[^"\\])*"\s*,\s*)?keys\s*=\s*"((?:\\.|[^"\\])*)"/)
                : null
            if ((bindMatch && !/\bhidden\s*=\s*true\b/.test(line))
                    || (includeAll && keysMatch)) {
                const descriptionMatch = includeAll
                    ? line.match(/\bdesc\s*=\s*"((?:\\.|[^"\\])*)"/) : null
                const actionMatch = includeAll
                    ? (line.match(/\barg\s*=\s*"((?:\\.|[^"\\])*)"/)
                       || line.match(/\baction\s*=\s*"((?:\\.|[^"\\])*)"/)) : null
                const shortcut = includeAll ? keysMatch[1] : bindMatch[2]
                if (!titleAdded && currentTitle !== "") {
                    bindings.push({ type: "title", title: currentTitle })
                    titleAdded = true
                }
                const binding = {
                    type: "binding",
                    shortcut: shortcut.includes("{code}")
                        ? shortcut.replace(/code:\{code\}/, "1 – 0")
                        : shortcut,
                    description: includeAll
                        ? (descriptionMatch ? descriptionMatch[1] : actionMatch ? actionMatch[1] : "")
                        : bindMatch[1]
                }
                if (includeAll) {
                    binding.rawShortcut = shortcut
                    binding.lineIndex = lineIndex
                    binding.originalLine = rawLine
                    binding.readOnly = shortcut.includes("{code}")
                    binding.hidden = /\bhidden\s*=\s*true\b/.test(line)
                }
                bindings.push(binding)
            }
        }

        return bindings
    }
}
