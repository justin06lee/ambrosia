import QtQuick
import Ambrosia

// macOS 27.3 Certificate Assistant Intro Pane — pixel-matched to Introduction-view-419x325 (419x325pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property var lines: [
        { y: 16.5, text: "This assistant will help you create a \u201cdigital certificate\u201d, which" },
        { y: 32.5, text: "keeps your information secure by verifying your identity when" },
        { y: 48.5, text: "you transfer information over a network or the Internet." },
        { y: 80.5, text: "A certificate is considered a part of your digital identity as a" },
        { y: 96.5, text: "user of a network or the Internet. Your identity is stored in your" },
        { y: 112.5, text: "keychain." },
        { y: 144.5, text: "You can use this assistant to create a certificate for yourself (a" },
        { y: 160.5, text: "\u201cself-signed\u201d certificate) or create a Certificate Authority (CA)" },
        { y: 176.5, text: "that enables you to issue certificates to others. You can also" },
        { y: 192.5, text: "request a certificate from a CA or view and evaluate" },
        { y: 208.5, text: "certificates you receive from others." }
    ]

    width: 419
    height: 325
    implicitWidth: 419
    implicitHeight: 325
    color: dark ? "#242222" : "#ffffff"

    Repeater {
        model: root.lines
        Text {
            x: 16
            y: modelData.y
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.dark ? "#e5e5e5" : "#262626"
        }
    }
}
