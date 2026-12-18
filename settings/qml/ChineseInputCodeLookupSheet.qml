// ChineseInputCodeLookupSheet.qml — macOS 26 Chinese Traditional Input Code Lookup sheet
// Nib: CIMFindInputCodeTool.app/TraditionalWindow-win-494x298 (494x298)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 494
    implicitHeight: 298
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias queryText: queryInput.text
    property string structuralMode: "Pinyin"
    property var rowsModel: []
    signal structuralModeClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color hdrInk: Theme.dark ? "#ffffff" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: Theme.dark ? "#424242" : "#e5e5e5"

    // Query input field (20, 20, 454x24 -> bezel 19, 19, 456x26)
    Rectangle {
        x: 19; y: 19; width: 456; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: queryInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
        }
    }

    // 5-column alternating-row table well (20, 46, 454x206)
    Rectangle {
        x: 20; y: 46; width: 454; height: 206
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        clip: true

        // Column header dividers at x = 36, 107, 177, 252, 372 (window x 56, 127, 197, 272, 392)
        Repeater {
            model: [36, 107, 177, 252, 372]
            Rectangle {
                x: modelData; y: 7; width: 1; height: 16
                color: root.colSep
            }
        }
        // Column header titles
        Repeater {
            model: [
                { x: 42, title: "Pinyin" },
                { x: 113, title: "Zhuyin" },
                { x: 183, title: "Cangjie" },
                { x: 258, title: "Stroke" },
                { x: 378, title: "Structural" }
            ]
            Text {
                x: modelData.x; y: 7; height: 16
                text: modelData.title
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                color: root.hdrInk
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Header bottom border
        Rectangle { x: 1; y: 28; width: 452; height: 1; color: root.hdrSep }
        Rectangle { x: 1; y: 29; width: 452; height: 0.5; color: Theme.dark ? "#2e2e2e" : "#e5e5e5" }

        // Alternating 19pt row stripes starting at y=29.5 (window y=75.5)
        Item {
            x: 1; y: 29; width: 452; height: 176
            clip: true
            Repeater {
                model: 10
                Rectangle {
                    x: 0
                    y: index === 0 ? 0.5 : index * 19
                    width: 452
                    height: index === 0 ? 18.5 : 19
                    color: (index % 2 === 1) ? root.wellAlt : root.wellFill
                }
            }
        }
    }

    // Bottom footer: "Show Structural values as:" + popup
    Text {
        x: 212; y: 265; width: 168; height: 16
        text: "Show Structural values as:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 385; y: 261; width: 89; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; height: 24
            text: root.structuralMode
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: structChev
            x: parent.width - 18; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2)
                ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { structChev.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.structuralModeClicked() }
    }
}
