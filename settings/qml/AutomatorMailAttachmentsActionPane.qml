import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string destinationFolder: ""
    property bool useDefaultMailFolder: false

    implicitWidth: 514
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 8; y: 12; width: 115; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Save attachments in:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 129; y: 9; width: 193; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.destinationFolder; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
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

    Item {
        x: 330; y: 12; width: 174; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.useDefaultMailFolder ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.useDefaultMailFolder
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Default Mail downloads folder"
            color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.useDefaultMailFolder = !root.useDefaultMailFolder }
    }
}
