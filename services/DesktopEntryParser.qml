import QtQuick
import "../theme"

Item {
    visible: false

    function filterApplications(applications, query) {
        const normalizedQuery = query.trim().toLowerCase()
        return applications
            .filter(entry => entry.name.toLowerCase().includes(normalizedQuery)
                || (entry.keywords || []).some(
                    keyword => keyword.toLowerCase().includes(normalizedQuery)
                ))
            .sort((a, b) => a.name.localeCompare(b.name))
    }

    function detailsFor(entry) {
        return [
            { label: I18n.t("Description"), value: entry.comment },
            { label: I18n.t("Identifiant .desktop"), value: entry.id },
            { label: I18n.t("Commande"), value: entry.execString },
            { label: I18n.t("Dossier de travail"), value: entry.workingDirectory },
            { label: I18n.t("Catégories"), value: entry.categories.join(", ") },
            { label: I18n.t("Mots-clés"), value: entry.keywords.join(", ") },
            { label: I18n.t("Terminal"), value: entry.runInTerminal ? I18n.t("Oui") : I18n.t("Non") },
            { label: I18n.t("Masqué du lanceur"), value: entry.noDisplay ? I18n.t("Oui") : I18n.t("Non") }
        ].filter(item => item.value !== "" && item.value !== null)
    }
}
