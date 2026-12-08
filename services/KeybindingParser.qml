import QtQuick

Item {
    visible: false

    function parseKeybindings(contents) {
        const lines = contents.split("\n")
        const bindings = []
        let currentTitle = ""
        let titleAdded = false

        for (let rawLine of lines) {
            const line = rawLine.trim()

            const titleMatch = line.match(/^title\s*=\s*"((?:\\.|[^"\\])*)"/)
            if (titleMatch) {
                currentTitle = titleMatch[1]
                titleAdded = false
                continue
            }

            const bindMatch = line.match(/^\{\s*desc\s*=\s*"((?:\\.|[^"\\])*)"\s*,\s*keys\s*=\s*"((?:\\.|[^"\\])*)"/)
            if (bindMatch && !/\bhidden\s*=\s*true\b/.test(line)) {
                if (!titleAdded && currentTitle !== "") {
                    bindings.push({ type: "title", title: currentTitle })
                    titleAdded = true
                }
                bindings.push({
                    type: "binding",
                    shortcut: bindMatch[2].includes("{code}")
                        ? bindMatch[2].replace(/code:\{code\}/, "1 – 0")
                        : bindMatch[2],
                    description: bindMatch[1]
                })
            }
        }

        return bindings
    }
}
