import QtQuick
import Ambrosia

// Shared macOS Substitutions panel, pixel-matched to macOS 26
// AppKit.framework NSSpellChecker.nib Substitutions window (358.5×126 pt).
Rectangle {
    id: root

    implicitWidth: 358.5
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool smartDashes: false
    property bool smartLinks: false
    property bool textReplacement: false
    property bool smartQuotes: false
    property string doubleQuoteStyle: "\u201cabc\u201d"
    property string singleQuoteStyle: "\u2018abc\u2019"

    signal textSettingsClicked()
    signal replaceAllClicked()
    signal replaceInSelectionClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    component SubCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14

        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    component QuotePopup: Rectangle {
        property string label: ""
        height: 20; radius: 5
        color: root.ctrlFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 17; y: 3; width: 11; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 5.2); ctx.lineTo(5.5, 2.5); ctx.lineTo(8.2, 5.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 8.8); ctx.lineTo(5.5, 11.5); ctx.lineTo(8.2, 8.8)
                ctx.stroke()
            }
        }
    }

    component SubBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 90; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    SubCheck { x: 20; y: 20; width: 120; label: "Smart Dashes"; checked: root.smartDashes; onToggled: root.smartDashes = !root.smartDashes }
    SubCheck { x: 20; y: 40; width: 120; label: "Smart Links"; checked: root.smartLinks; onToggled: root.smartLinks = !root.smartLinks }
    SubCheck { x: 20; y: 60; width: 130; label: "Text Replacement"; checked: root.textReplacement; onToggled: root.textReplacement = !root.textReplacement }

    SubCheck { x: 157.5; y: 20; width: 140; label: "Smart Quotes"; checked: root.smartQuotes; onToggled: root.smartQuotes = !root.smartQuotes }
    QuotePopup { x: 175.5; y: 42; width: 80; label: root.doubleQuoteStyle }
    QuotePopup { x: 263.5; y: 42; width: 75; label: root.singleQuoteStyle }

    SubBtn { x: 20; width: 97.5; label: "Text Settings…"; onClicked: root.textSettingsClicked() }
    SubBtn { x: 125.5; width: 78.5; label: "Replace All"; onClicked: root.replaceAllClicked() }
    SubBtn { x: 212; width: 126.5; label: "Replace in Selection"; onClicked: root.replaceInSelectionClicked() }
}
