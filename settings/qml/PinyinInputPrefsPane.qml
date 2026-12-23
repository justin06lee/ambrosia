// PinyinInputPrefsPane.qml — macOS 27.3 Golden Gate Pinyin Input Method Candidate Window Preferences pane
// Nib: PluginIM.app/PIMPreferencesPane-win-400x118 (400x124)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string orientation: "Vertical"
    property string fontSize: "14"
    signal orientationClicked()
    signal fontSizeClicked()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"

    Text {
        x: 53.5; y: 20; width: 200; height: 16
        text: "Candidate window:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 65; y: 45; width: 72; height: 24
        text: "Orientation:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 144.5; y: 45; width: 109.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: parent.height
            text: root.orientation
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: pimChev1
            x: parent.width - 20; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { pimChev1.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.orientationClicked() }
    }

    Text {
        x: 65; y: 79; width: 72; height: 24
        text: "Font size:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 144.5; y: 79; width: 109.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: parent.height
            text: root.fontSize
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: pimChev2
            x: parent.width - 20; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { pimChev2.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.fontSizeClicked() }
    }
}
