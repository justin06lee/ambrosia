import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string cameraName: "camera name"
    property string cameraStatus: "camera status"
    property string downloadPath: ""
    property bool deleteAfterDownload: false

    implicitWidth: 411
    implicitHeight: 120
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
        x: 92; y: 20; width: 85; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Camera Name:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Text {
        x: 181; y: 20; width: 200; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.cameraName; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Text {
        x: 92; y: 42; width: 85; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Camera Status:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Text {
        x: 181; y: 42; width: 200; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.cameraStatus; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Text {
        x: 92; y: 67; width: 85; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Download To:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 181; y: 64; width: 49.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.downloadPath; color: root.btnText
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
        x: 92; y: 92; width: 270; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.deleteAfterDownload ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.deleteAfterDownload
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
            x: 18; y: 0; width: 252; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Delete pictures from camera after downloading"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.deleteAfterDownload = !root.deleteAfterDownload }
    }
}
