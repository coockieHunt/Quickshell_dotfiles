import QtQuick
import Quickshell
import Quickshell.Io
import "../.."
import "../../../../../theme"

LauncherApplet {
    id: applet

    readonly property var catalog: [
        { emoji: "😀", keywords: "sourire sourire heureux happy smile" },
        { emoji: "😃", keywords: "sourire joie heureux happy grin" },
        { emoji: "😄", keywords: "rire sourire heureux laugh smile" },
        { emoji: "😁", keywords: "sourire dents heureux grin smile" },
        { emoji: "😆", keywords: "rire amusé laugh happy" },
        { emoji: "😅", keywords: "rire sueur gêné nervous laugh" },
        { emoji: "😂", keywords: "rire pleurer joie tears joy laugh" },
        { emoji: "🤣", keywords: "rire mort rire rofl rolling laugh" },
        { emoji: "🥲", keywords: "ému sourire larme touched tear" },
        { emoji: "😉", keywords: "clin oeil wink" },
        { emoji: "😊", keywords: "sourire content heureux blush happy" },
        { emoji: "😍", keywords: "amour yeux coeurs love heart" },
        { emoji: "🥰", keywords: "amour amoureux coeurs love" },
        { emoji: "😘", keywords: "bisou kiss amour love" },
        { emoji: "😋", keywords: "miam délicieux yum food" },
        { emoji: "😎", keywords: "cool lunettes soleil cool sunglasses" },
        { emoji: "🤩", keywords: "étoiles impressionné star excited" },
        { emoji: "🥳", keywords: "fête anniversaire party birthday" },
        { emoji: "😏", keywords: "sourire malin smug" },
        { emoji: "😢", keywords: "triste pleurer sad cry" },
        { emoji: "😭", keywords: "pleurer larmes triste sob cry" },
        { emoji: "😡", keywords: "colère énervé angry rage" },
        { emoji: "🤔", keywords: "penser réfléchir question think" },
        { emoji: "🤗", keywords: "câlin hug" },
        { emoji: "🤫", keywords: "silence chut quiet shush" },
        { emoji: "🤭", keywords: "surpris rire oups giggle surprise" },
        { emoji: "🫡", keywords: "salut respect salute" },
        { emoji: "🤒", keywords: "malade fièvre sick ill" },
        { emoji: "🥶", keywords: "froid gelé cold freezing" },
        { emoji: "🥵", keywords: "chaud chaleur hot" },
        { emoji: "🤯", keywords: "explosion tête choqué mind blown" },
        { emoji: "😴", keywords: "dormir sommeil sleep tired" },
        { emoji: "💀", keywords: "mort crâne skull dead" },
        { emoji: "👻", keywords: "fantôme ghost halloween" },
        { emoji: "🤖", keywords: "robot robot" },
        { emoji: "👋", keywords: "salut bonjour au revoir hello bye wave" },
        { emoji: "👌", keywords: "ok parfait okay perfect" },
        { emoji: "👍", keywords: "pouce haut oui like yes thumb up" },
        { emoji: "👎", keywords: "pouce bas non dislike no thumb down" },
        { emoji: "👏", keywords: "applaudir bravo clap applause" },
        { emoji: "🙌", keywords: "bravo victoire célébration hooray" },
        { emoji: "🙏", keywords: "merci prière please thanks pray" },
        { emoji: "💪", keywords: "force muscle fort strong flex" },
        { emoji: "🫶", keywords: "coeur mains amour heart hands love" },
        { emoji: "❤️", keywords: "coeur amour heart love rouge red" },
        { emoji: "🧡", keywords: "coeur orange amour heart" },
        { emoji: "💛", keywords: "coeur jaune amour heart" },
        { emoji: "💚", keywords: "coeur vert amour heart" },
        { emoji: "💙", keywords: "coeur bleu amour heart" },
        { emoji: "💜", keywords: "coeur violet amour heart" },
        { emoji: "🖤", keywords: "coeur noir amour heart" },
        { emoji: "💔", keywords: "coeur brisé triste broken heart" },
        { emoji: "💕", keywords: "coeurs amour two hearts" },
        { emoji: "💯", keywords: "cent parfait 100 hundred" },
        { emoji: "✨", keywords: "étincelles brillant magie sparkle" },
        { emoji: "🔥", keywords: "feu chaud flamme fire hot" },
        { emoji: "⭐", keywords: "étoile star" },
        { emoji: "🌈", keywords: "arc en ciel rainbow" },
        { emoji: "☀️", keywords: "soleil soleil météo sun" },
        { emoji: "🌙", keywords: "lune nuit moon night" },
        { emoji: "☕", keywords: "café coffee boisson" },
        { emoji: "🍕", keywords: "pizza nourriture food" },
        { emoji: "🍎", keywords: "pomme apple fruit" },
        { emoji: "🐱", keywords: "chat chaton cat" },
        { emoji: "🐶", keywords: "chien chiot dog" },
        { emoji: "🐼", keywords: "panda animal" },
        { emoji: "🦊", keywords: "renard fox animal" },
        { emoji: "🌻", keywords: "tournesol fleur sunflower flower" },
        { emoji: "🎉", keywords: "confettis fête party celebration" },
        { emoji: "🎂", keywords: "gâteau anniversaire cake birthday" },
        { emoji: "🎁", keywords: "cadeau gift present" },
        { emoji: "🚀", keywords: "fusée espace rocket space" },
        { emoji: "💻", keywords: "ordinateur laptop computer" },
        { emoji: "📱", keywords: "téléphone mobile phone" }
    ]
    readonly property var filteredEmojis: {
        const search = trimmedQuery.toLocaleLowerCase()
        if (search.length === 0)
            return catalog
        return catalog.filter(item =>
            item.emoji.includes(search)
            || item.keywords.toLocaleLowerCase().includes(search))
    }
    property int selectedIndex: 0
    readonly property var selectedEmoji: selectedIndex >= 0
        && selectedIndex < filteredEmojis.length ? filteredEmojis[selectedIndex] : null
    property var emojiNames: ({})
    property bool namesReady: false
    property bool namesFailed: false
    readonly property string selectedName: {
        if (!selectedEmoji)
            return ""
        if (!namesReady)
            return namesFailed ? I18n.t("Indisponible") : I18n.t("Chargement…")
        const name = emojiNames[selectedEmoji.emoji]
        return typeof name === "string" && name.trim() ? name : I18n.t("Indisponible")
    }

    property FileView namesFile: FileView {
        path: Qt.resolvedUrl("names.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const names = JSON.parse(text())
                if (!names || typeof names !== "object" || Array.isArray(names))
                    throw new Error("Expected an object of emoji names")
                const missing = applet.catalog.filter(item =>
                    typeof names[item.emoji] !== "string" || !names[item.emoji].trim()
                )
                if (missing.length > 0)
                    console.warn("Missing emoji names:", missing.map(item => item.emoji).join(" "))
                applet.emojiNames = names
                applet.namesReady = true
                applet.namesFailed = false
            } catch (error) {
                applet.namesReady = false
                applet.namesFailed = true
                console.warn("Failed to parse emoji names:", error)
            }
        }
        onLoadFailed: error => {
            applet.namesReady = false
            applet.namesFailed = true
            console.warn("Failed to load emoji names:", error)
        }
    }

    label: I18n.t("Émojis")
    badge: "EMOJI"
    footerHint: "emoji"
    placeholder: I18n.t("Rechercher un emoji...")
    shortcutKeys: [Qt.Key_E]

    onQueryChanged: selectedIndex = 0
    onFilteredEmojisChanged: {
        if (selectedIndex >= filteredEmojis.length)
            selectedIndex = 0
    }

    function select(index) {
        if (index >= 0 && index < filteredEmojis.length)
            selectedIndex = index
    }

    function handleNavigation(key, columns) {
        if (filteredEmojis.length === 0)
            return true

        let nextIndex = selectedIndex
        if (key === Qt.Key_Left)
            nextIndex--
        else if (key === Qt.Key_Right)
            nextIndex++
        else if (key === Qt.Key_Up)
            nextIndex -= columns
        else if (key === Qt.Key_Down)
            nextIndex += columns
        else
            return false

        selectedIndex = Math.max(0, Math.min(filteredEmojis.length - 1, nextIndex))
        return true
    }

    function submit() {
        if (!selectedEmoji)
            return

        const text = selectedEmoji.emoji
        if (typeof Quickshell.clipboardText !== "undefined") {
            Quickshell.clipboardText = text
        } else {
            Quickshell.execDetached([
                "sh", "-c",
                "if command -v wl-copy >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | wl-copy; " +
                "elif command -v xclip >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | xclip -selection clipboard; " +
                "elif command -v xsel >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | xsel -b; " +
                "fi",
                "sh", text
            ])
        }
        closeRequested()
    }
}
