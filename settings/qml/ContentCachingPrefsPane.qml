// ContentCachingPrefsPane.qml — macOS 27.3 System Settings Content Caching pane
// Nib: Sharing.appex/ContentCaching.nib (526×287 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 526
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string cacheMode: "All Content"
    property bool shareInternetConnection: false
    property bool configuredByProfile: true
    signal cacheModeClicked()
    signal optionsClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#dedddd" : "#272727"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbChkInk: dark ? "#e3e2e2" : "#212121"

    onDarkChanged: {
        ccSpin.requestPaint()
        ccChev.requestPaint()
        shChk.requestPaint()
    }

    // Small 10x10 progress spinner indicator at (8, 3)
    Canvas {
        id: ccSpin
        x: 8; y: 3; width: 10; height: 10
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3838", "#424040", "#4a4848", "#525050", "#595757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c1c1c1"]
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
                if (!ctx) return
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
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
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
