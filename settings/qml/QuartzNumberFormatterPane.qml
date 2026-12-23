// QuartzNumberFormatterPane.qml — Quartz Composer String From Number inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCNumberFormatterUI-view-300x432 (300x432)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 432
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int styleIndex: 0
    property string patternText: ""

    readonly property var styleItems: [
        "None", "Decimal", "Currency", "Percent", "Scientific", "Spell Out"
    ]
    readonly property var legendRows: [
        ["0", "Digit"],
        ["1-9", "Indicates rounding"],
        ["@", "Significant digit"],
        ["#", "Digit, zero shows as absent"],
        [".", "Decimal (or monetary decimal) separator"],
        ["-", "Minus sign"],
        [",", "Grouping separator"],
        ["E", "Separates mantissa and exponent"],
        ["+", "Prefix exponents with localized plus sign"],
        [";", "Separates positive and negative subpatterns"],
        ["%", "Multiply by 100 and show as percentage"],
        ["\u2030", "Multiply by 1000 and show as per mille"],
        ["\u00a4", "Currency sign, replaced by currency symbol"],
        ["\u00a4\u00a4", "Replaced by international currency symbol"],
        ["'", "Used to quote special characters"],
        ["*", "Pad escape, precedes pad character"]
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color legendText: "#505050"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Top row: Formatting Style: + Popup
    Text {
        x: 17; y: 22
        text: "Formatting Style:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 120; y: 20; width: 163; height: 20
        Rectangle {
            anchors.fill: parent; radius: 5
            color: root.winPopupBg
        }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.styleItems[root.styleIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: styleChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { styleChev.requestPaint() }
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
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.styleIndex = (root.styleIndex + 1) % root.styleItems.length
        }
    }

    // Format Pattern Card (17, 67, 266x238)
    Text {
        x: 28; y: 55
        text: "Format Pattern"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 67; width: 266; height: 238; radius: 10
        color: root.cardBg

        // Pattern TextField (abs 30, 80, 236x21 -> rel 13, 13)
        Rectangle {
            x: 13; y: 13; width: 236; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.patternText
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.patternText = text
            }
        }

        // 16-row legend (abs x=30 / x=58, y=108, 11pt/row -> rel x=13 / x=41, y=41)
        Repeater {
            model: root.legendRows
            delegate: Item {
                required property int index
                required property var modelData
                x: 13; y: 41 + index * 11; width: 238; height: 11

                Text {
                    x: 0; y: 0
                    text: modelData[0]
                    font.family: Theme.uiFont
                    font.pixelSize: 9
                    color: root.legendText
                }
                Text {
                    x: 28; y: 0
                    text: modelData[1]
                    font.family: Theme.uiFont
                    font.pixelSize: 9
                    color: root.legendText
                }
            }
        }
    }
}
