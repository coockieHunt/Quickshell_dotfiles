import QtQuick
import QtTest
import "../components/notification"

TestCase {
    name: "SafeMarkdownText"

    SafeMarkdownText {
        id: markdown
    }

    function test_supported_markdown() {
        compare(
            markdown.renderMarkdown("**gras** et *italique* avec `code`"),
            "<b>gras</b> et <i>italique</i> avec <tt>code</tt>"
        )
    }

    function test_raw_html_is_escaped() {
        const output = markdown.renderMarkdown(
            '<img src="https://example.invalid/x" onerror="javascript:alert(1)">'
        )
        verify(!output.includes("<img"))
        verify(output.includes("&lt;img"))
        verify(!output.includes('onerror="'))
    }

    function test_markdown_links_are_not_activated() {
        const output = markdown.renderMarkdown("[ouvrir](javascript:alert(1))")
        verify(!output.includes("<a"))
        verify(!output.includes("<img"))
        verify(output.includes("javascript:alert(1)"))
    }
}
