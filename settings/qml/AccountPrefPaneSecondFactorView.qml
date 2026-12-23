import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKAppleIDAuthenticationiCloudPrefPaneSecondFactor.nib (482x434).
Item {
    id: root
    implicitWidth: 482
    implicitHeight: 434
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Enter the verification code sent to your other devices."
    property string subtitleText: "Your Apple ID can only be used from devices you approve."
    property string helpLinkText: "Didn\u2019t receive a verification code?"
    property string errorText: "CODE ERROR - DNL - Made extra long to see how it wraps in other langauages"
    signal helpClicked()
    signal cancelRequested()
    signal continueRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color linkBlue: dark ? "#419cff" : "#0068da"
    readonly property color inkError: "#ff2600"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: haloCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia chromatic dot-constellation account halo + nectar-drop mark (124x124).
    Canvas {
        id: haloCanvas
        x: 179; y: 52; width: 124; height: 124
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 62, cy = 62
            var rings = [
                { r: 39, n: 18, dot: 2.3 },
                { r: 47, n: 22, dot: 2.7 },
                { r: 56, n: 24, dot: 3.1 }
            ]
            for (var ri = 0; ri < rings.length; ri++) {
                var ring = rings[ri]
                for (var i = 0; i < ring.n; i++) {
                    var ang = (i / ring.n) * Math.PI * 2 - Math.PI / 2 + ri * 0.14
                    var hue = ((i / ring.n) * 360 + 185) % 360
                    ctx.fillStyle = "hsl(" + Math.round(hue) + ", 72%, 64%)"
                    ctx.beginPath()
                    ctx.arc(cx + Math.cos(ang) * ring.r, cy + Math.sin(ang) * ring.r, ring.dot, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
            // Original Ambrosia centered nectar-drop mark
            ctx.fillStyle = root.dark ? "#ffffff" : "#1d1d1f"
            ctx.beginPath()
            ctx.moveTo(cx, cy - 15)
            ctx.bezierCurveTo(cx + 11, cy - 5, cx + 13, cy + 8, cx + 8, cy + 14)
            ctx.bezierCurveTo(cx + 4, cy + 18, cx - 4, cy + 18, cx - 8, cy + 14)
            ctx.bezierCurveTo(cx - 13, cy + 8, cx - 11, cy - 5, cx, cy - 15)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 21; y: 201; width: 440; height: 54
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 22
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 26
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        x: 21; y: 259; width: 440; height: 16
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 147.5; y: 352; width: 187; height: 14
        Text {
            anchors.fill: parent
            text: root.helpLinkText
            color: root.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Text {
        x: 18; y: 374; width: 446; height: 14
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 161; y: 400; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 243; y: 400; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Continue"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueRequested() }
    }
}
