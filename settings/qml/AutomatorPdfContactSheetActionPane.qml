import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string saveAsName: ""
    property string saveWhere: ""
    property string paperSize: "US Letter"
    property string columnCount: "3"

    implicitWidth: 377
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PopupBtn: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    Text {
        x: 8; y: 14; width: 60; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Save as:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 75; y: 9; width: 293; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.saveAsName
                onTextEdited: root.saveAsName = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 8; y: 43; width: 60; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Where:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 76; y: 40; width: 291; label: root.saveWhere }

    Text {
        x: 8; y: 70; width: 60; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Paper size:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 76; y: 67; width: 291; label: root.paperSize }

    Text {
        x: 8; y: 97; width: 60; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Columns:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 76; y: 94; width: 291; label: root.columnCount }
}
