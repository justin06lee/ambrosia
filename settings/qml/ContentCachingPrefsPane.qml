// ContentCachingPrefsPane.qml — macOS 26 System Settings Content Caching pane
// Nib: SharingPrefsExtension.appex/ContentCaching-view-526x287 (526x287)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 526
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string cacheMode: "All Content"
    property bool shareInternetConnection: false
    property bool configuredByProfile: true
    signal cacheModeClicked()
    signal optionsClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbChkInk: Theme.dark ? "#e1e1e1" : "#202020"

    // Small 10x10 progress spinner indicator at (8, 3)
    Canvas {
        id: ccSpin
        x: 8; y: 3; width: 10; height: 10
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = Theme.dark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            ctx.lineWidth = 1.2; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI / 4) - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(5 + Math.cos(a) * 2.5, 5 + Math.sin(a) * 2.5)
                ctx.lineTo(5 + Math.cos(a) * 4.4, 5 + Math.sin(a) * 4.4)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { ccSpin.requestPaint() } }
    }

    Text {
        x: 28; y: 0; width: 200; height: 16
        text: "Content Caching is On"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 8; y: 24; width: 512
        text: "Content Caching reduces bandwidth usage and speeds up installation on supported devices by storing software updates, apps, and other content on this computer."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Text {
        x: 6; y: 71; width: 46.5; height: 16
        text: "Cache:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 58.5; y: 67; width: 174; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; height: 24
            text: root.cacheMode
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: ccChev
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
            Connections { target: Theme; function onDarkChanged() { ccChev.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.cacheModeClicked() }
    }

    Text {
        x: 58.5; y: 96; width: 462; height: 14
        text: "Store iCloud data, such as photos and documents, on this computer."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 9.5; y: 125; width: 43; height: 16
        text: "Share:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 58.5; y: 125; width: 16; height: 16; radius: 4.5
        color: root.shareInternetConnection ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: shChk
            anchors.fill: parent; visible: root.shareInternetConnection
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.cbChkInk; ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6); ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { shChk.requestPaint() } }
        }
    }
    Text {
        x: 80.5; y: 125; height: 16
        text: "Internet Connection"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 58.5; y: 123; width: 150; height: 20
        onClicked: { root.shareInternetConnection = !root.shareInternetConnection; shChk.requestPaint() }
    }

    Text {
        x: 58.5; y: 146; width: 462
        text: "Share this computer’s Internet connection and cached content with iOS devices connected using USB."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Text {
        visible: root.configuredByProfile
        x: 11.5; y: 242; width: 420; height: 14
        text: "This service has been configured by a profile."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 438; y: 261; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked() }
    }
}
