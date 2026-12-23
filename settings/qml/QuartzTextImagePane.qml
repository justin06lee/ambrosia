// QuartzTextImagePane.qml — Quartz Composer Image With String inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCTextImageUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int fontMenuIndex: 0
    property int hAlignIndex: 5 // Center
    property int vAlignIndex: 2 // Center
    property int dimMode: 0 // 0=Dynamic Dimensions (in units), 1=Fixed Dimensions (in pixels)

    readonly property var fontItems: ["Select..."]
    readonly property var hAlignItems: ["Justified", "Justified Left", "Justified Center", "Justified Right", "Left", "Center", "Right"]
    readonly property var vAlignItems: ["Justified", "Top", "Center", "Bottom"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardSep: dark ? "#454343" : "#dedede"
    readonly property color cardPopupBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color radioOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color radioOnBg: dark ? "#484646" : "#d5d5d5"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color dimNoteText: "#505050"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    component CardPopup: Item {
        id: pop
        property string currentText: ""
        property var items: []
        property int selectedIndex: 0
        property bool pullDown: false
        signal picked(int idx)
        height: 20

        Rectangle { anchors.fill: parent; radius: 5; color: root.cardPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: pop.currentText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: popChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (pop.pullDown) {
                    ctx.moveTo(2.0, 5.6); ctx.lineTo(5.0, 8.6); ctx.lineTo(8.0, 5.6)
                } else {
                    ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                    ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                }
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: if (pop.items.length > 0) pop.picked((pop.selectedIndex + 1) % pop.items.length)
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Card 1: Text Attributes (17, 18, 266x157)
    Text {
        x: 28; y: 6
        text: "Text Attributes"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 157; radius: 10
        color: root.cardBg

        Text {
            x: 19; y: 22
            text: "Set Font Name Input:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        CardPopup {
            x: 140; y: 20; width: 105
            pullDown: true
            items: root.fontItems
            selectedIndex: root.fontMenuIndex
            currentText: root.fontItems[root.fontMenuIndex]
            onPicked: function(i) { root.fontMenuIndex = i }
        }

        Text {
            x: 19; y: 47
            text: "Horizontal Alignment:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        CardPopup {
            x: 140; y: 45; width: 105
            items: root.hAlignItems
            selectedIndex: root.hAlignIndex
            currentText: root.hAlignItems[root.hAlignIndex]
            onPicked: function(i) { root.hAlignIndex = i }
        }

        Text {
            x: 19; y: 71
            text: "Vertical Alignment:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        CardPopup {
            x: 140; y: 69; width: 105
            items: root.vAlignItems
            selectedIndex: root.vAlignIndex
            currentText: root.vAlignItems[root.vAlignIndex]
            onPicked: function(i) { root.vAlignIndex = i }
        }

        Rectangle { x: 12; y: 102.5; width: 238; height: 1; color: root.cardSep }

        Text {
            x: 19; y: 112; width: 228
            text: "The \"Font Name\" input is only available on Mac OS X 10.4.4 and later."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Card 2: Image & Font Dimensions (17, 191, 266x151)
    Text {
        x: 28; y: 179
        text: "Image & Font Dimensions"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 191; width: 266; height: 151; radius: 10
        color: root.cardBg

        // Radios (abs x=35, y=210.5 / 227.5 -> rel x=18, y=19.5 / 36.5)
        Repeater {
            model: ["Dynamic Dimensions (in units)", "Fixed Dimensions (in pixels)"]
            delegate: Item {
                id: rRow
                required property int index
                required property string modelData
                readonly property bool selected: root.dimMode === index
                x: 18; y: 19.5 + index * 17; width: 219; height: 14

                Rectangle {
                    x: 0; y: 0; width: 14; height: 14; radius: 7
                    color: rRow.selected ? root.radioOnBg : root.radioOffBg
                    Rectangle {
                        visible: rRow.selected
                        anchors.centerIn: parent
                        width: 4; height: 4; radius: 2
                        color: root.radioDot
                    }
                }
                Text {
                    x: 18; y: 0
                    text: rRow.modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.dimMode = rRow.index
                }
            }
        }

        Rectangle { x: 12; y: 66.5; width: 238; height: 1; color: root.cardSep }

        Text {
            x: 19; y: 76; width: 228
            text: "The \"Font Size\", \"Image Width\" and \"Image Height\" inputs in Fixed Dimensions mode are only available on Mac OS X 10.4.4 and later."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }
}
