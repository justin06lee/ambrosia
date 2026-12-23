import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property color gridColor: "#1537ff"
    property string spacingText: ""
    property bool placeOverPdf: false

    implicitWidth: 369
    implicitHeight: 96
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color wellOuter: root.dark ? "#393838" : "#e6e6e6"
    readonly property color radOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color dotInk: root.dark ? "#e2e1e1" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label11: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Row 1: Grid Color
    Label11 {
        x: 31; y: 16; width: 59; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Grid Color:"
    }
    Rectangle {
        x: 98; y: 10; width: 63; height: 26; radius: 13
        color: root.wellOuter
        Rectangle {
            x: 4; y: 3.5; width: 55; height: 19; radius: 9.5
            color: root.gridColor
            border.width: 0.5
            border.color: root.dark ? "#4263ff" : "#102bd9"
        }
    }

    // Row 2: Grid spacing
    Label11 {
        x: 18; y: 48; width: 72; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Grid spacing:"
    }
    Rectangle {
        x: 97; y: 43; width: 65; height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 4; width: 53; height: 16
            text: root.spacingText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.spacingText = text
        }
    }
    Rectangle {
        x: 169; y: 45; width: 117; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "Inches"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 9; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.5); ctx.lineTo(4.5, 2.2); ctx.lineTo(6.8, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.5); ctx.lineTo(4.5, 9.8); ctx.lineTo(6.8, 7.5)
                ctx.stroke()
            }
        }
    }

    // Row 3: Place grid radios
    Label11 {
        x: 32; y: 74; width: 58; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Place grid:"
    }

    Item {
        x: 98; y: 74; width: 74; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: !root.placeOverPdf ? root.radOnFill : root.radOffFill
            Rectangle {
                anchors.centerIn: parent
                width: 5.5; height: 5.5; radius: 2.75
                color: root.dotInk
                visible: !root.placeOverPdf
            }
        }
        Label11 { x: 18; y: 0; height: 14; verticalAlignment: Text.AlignVCenter; text: "Under PDF" }
        MouseArea { anchors.fill: parent; onClicked: root.placeOverPdf = false }
    }

    Item {
        x: 177; y: 74; width: 74; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.placeOverPdf ? root.radOnFill : root.radOffFill
            Rectangle {
                anchors.centerIn: parent
                width: 5.5; height: 5.5; radius: 2.75
                color: root.dotInk
                visible: root.placeOverPdf
            }
        }
        Label11 { x: 18; y: 0; height: 14; verticalAlignment: Text.AlignVCenter; text: "Over PDF" }
        MouseArea { anchors.fill: parent; onClicked: root.placeOverPdf = true }
    }
}
