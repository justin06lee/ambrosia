import QtQuick
import QtQuick.Effects
import Ambrosia
import Notes

// The Format menu that hangs from Aa, as Notes draws it (Look.qml): bold,
// italic, underline and strikethrough in a row, then the kinds a paragraph
// can be, each written as it will look, the current one checked; under a
// rule, Block Quote. A click outside or Escape shuts it. The highlighter
// and its colors are not here: nothing behind them yet.
Item {
    id: menu

    required property var window
    required property var hands
    // The middle of the button it hangs from.
    property real center: 0
    readonly property var kinds: [
        { kind: "title", text: qsTr("Title"), size: 21, weight: 800 },
        { kind: "heading", text: qsTr("Heading"), size: 16.5, weight: 700 },
        { kind: "subheading", text: qsTr("Subheading"), size: 14, weight: 700 },
        { kind: "body", text: qsTr("Body"), size: 14, weight: 400 },
        { kind: "mono", text: qsTr("Monostyled"), size: 13, weight: 400, mono: true },
        { kind: "bullet", text: "• " + qsTr("Bulleted List"), size: 14, weight: 400 },
        { kind: "dash", text: "– " + qsTr("Dashed List"), size: 14, weight: 400 },
        { kind: "number", text: "1. " + qsTr("Numbered List"), size: 14, weight: 400 },
    ]
    readonly property var highlightSwatches: [
        { key: "purple", label: qsTr("Purple"), dot: Look.dark ? "#c77dff" : "#af52de" },
        { key: "pink", label: qsTr("Pink"), dot: Look.dark ? "#ff6ca8" : "#ff2d55" },
        { key: "orange", label: qsTr("Orange"), dot: Look.dark ? "#ff9f45" : "#ff9500" },
        { key: "mint", label: qsTr("Mint"), dot: Look.dark ? "#4ee0b0" : "#00c7be" },
        { key: "blue", label: qsTr("Blue"), dot: Look.dark ? "#5cb8ff" : "#007aff" },
    ]
    readonly property real hlBarH: 30
    readonly property real quoteY: Look.formatFirst + hlBarH + kinds.length * Look.formatPitch + 12.5

    visible: window.formatShown
    onVisibleChanged: if (visible) card.forceActiveFocus()

    // Anything else clicked: shut.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: menu.window.formatShown = false
    }

    Rectangle {
        id: card
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        x: Math.max(8, Math.min(menu.width - width - 8, menu.center - width / 2))
        y: Look.toolbar + 2
        width: Look.formatWidth
        height: menu.quoteY + 18
        radius: Look.formatRadius
        color: Look.menuFill
        border.width: 0.5
        border.color: Look.menuRim
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 6
            blurMax: 40
        }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
            menu.window.formatShown = false;
            menu.window.focusNote();
        }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        // B I U S (kept physically LTR so Latin style-glyph buttons keep canonical order).
        Item {
            anchors.left: parent.left
            anchors.right: parent.right
            y: Look.formatMarkY - 13
            height: 26
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            Repeater {
                model: [
                    { what: "bold", label: qsTr("Bold"), text: "B", on: menu.hands.bold },
                    { what: "italic", label: qsTr("Italic"), text: "I", on: menu.hands.italic },
                    { what: "underline", label: qsTr("Underline"), text: "U", on: menu.hands.underline },
                    { what: "strike", label: qsTr("Strikethrough"), text: "S", on: menu.hands.strike },
                ]
                Item {
                    id: letter
                    required property var modelData
                    required property int index
                    x: Look.formatMarkX + index * Look.formatMarkPitch - width / 2
                    y: 0
                    width: 26
                    height: 26
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: Look.menuLit
                        visible: letter.modelData.on || area.pressed
                    }
                    Label {
                        anchors.centerIn: parent
                        text: letter.modelData.text
                        font.pixelSize: 16
                        font.weight: letter.modelData.what === "bold" ? 800 : 500
                        font.italic: letter.modelData.what === "italic"
                        font.underline: letter.modelData.what === "underline"
                        font.strikeout: letter.modelData.what === "strike"
                        color: letter.modelData.on ? Look.tint : Look.title
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        onClicked: menu.window.format(letter.modelData.what, true)
                    }
                }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.right: parent.right
            anchors.rightMargin: 13
            y: Look.formatRule
            height: 0.5
            color: Look.dark ? "#3affffff" : "#26000000"
        }

        // Highlight color dots (Purple, Pink, Orange, Mint, Blue) under B I U S.
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.formatRule + 7
            spacing: 11
            Repeater {
                model: menu.highlightSwatches
                Item {
                    id: swatch
                    required property var modelData
                    readonly property bool active: menu.hands.highlight === modelData.key
                    width: 20
                    height: 20
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Highlight %1").arg(modelData.label)
                    Rectangle {
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        radius: 9
                        color: "transparent"
                        border.width: swatch.active ? 2 : (swHover.hovered ? 1.5 : 0)
                        border.color: swatch.active ? swatch.modelData.dot : Look.subtitle
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: swatch.active ? 11 : 13
                        height: width
                        radius: width / 2
                        color: swatch.modelData.dot
                    }
                    HoverHandler { id: swHover; cursorShape: Qt.PointingHandCursor }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: menu.window.format("highlight:" + swatch.modelData.key, true)
                    }
                }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.right: parent.right
            anchors.rightMargin: 13
            y: Look.formatRule + menu.hlBarH
            height: 0.5
            color: Look.dark ? "#3affffff" : "#26000000"
        }

        Repeater {
            model: menu.kinds
            Item {
                id: line
                required property var modelData
                required property int index
                readonly property bool current: menu.hands.kind === modelData.kind
                anchors.left: parent.left
                anchors.leftMargin: 5
                anchors.right: parent.right
                anchors.rightMargin: 5
                y: Look.formatFirst + menu.hlBarH + index * Look.formatPitch - height / 2
                height: 28
                Accessible.role: Accessible.MenuItem
                Accessible.name: modelData.text
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: Look.menuLit
                    visible: over.hovered
                }
                HoverHandler { id: over }
                Glyph {
                    visible: line.current
                    anchors.left: parent.left
                    anchors.leftMargin: Look.formatCheckX - 5 - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: 14
                    weight: 2.4
                    color: Look.title
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.formatTextX - 5
                    anchors.verticalCenter: parent.verticalCenter
                    text: line.modelData.text
                    font.family: line.modelData.mono ? Theme.monoFont : Theme.uiFont
                    font.pixelSize: line.modelData.size
                    font.weight: line.modelData.weight
                    color: Look.title
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        menu.window.formatShown = false;
                        menu.window.format(line.modelData.kind, false);
                    }
                }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.right: parent.right
            anchors.rightMargin: 13
            y: Look.formatFirst + menu.hlBarH + (menu.kinds.length - 1) * Look.formatPitch + 21
            height: 0.5
            color: Look.dark ? "#3affffff" : "#26000000"
        }
        Item {
            id: quoted
            anchors.left: parent.left
            anchors.leftMargin: 5
            anchors.right: parent.right
            anchors.rightMargin: 5
            y: menu.quoteY - height / 2
            height: 28
            Accessible.role: Accessible.MenuItem
            Accessible.name: qsTr("Block Quote")
            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Look.menuLit
                visible: overQuote.hovered
            }
            HoverHandler { id: overQuote }
            Glyph {
                visible: menu.hands.quote
                anchors.left: parent.left
                anchors.leftMargin: Look.formatCheckX - 5 - width / 2
                anchors.verticalCenter: parent.verticalCenter
                name: "check"
                size: 14
                weight: 2.4
                color: Look.title
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Look.formatTextX - 5
                anchors.verticalCenter: parent.verticalCenter
                width: 2.5
                height: 15
                radius: 1.25
                color: Look.subtitle
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.formatTextX + 4
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Block Quote")
                font.pixelSize: 14
                font.weight: 500
                color: Look.title
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    menu.window.formatShown = false;
                    menu.window.format("quote", false);
                }
            }
        }
    }
}
