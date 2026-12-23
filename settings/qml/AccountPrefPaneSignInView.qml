import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKAppleIDAuthenticationiCloudPrefPaneView.nib (510x784).
Item {
    id: root
    implicitWidth: 510
    implicitHeight: 784
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "One account for everything Apple."
    property string subtitleText: "Sign in to securely access your personal data stored in iCloud, set up the App Store, and use all Apple services on this Mac."
    property string accountText: ""
    signal continueRequested()
    signal forgotClicked()
    signal createAccountClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    onDarkChanged: haloCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia chromatic dot-constellation account halo + nectar-drop mark (124x124).
    Canvas {
        id: haloCanvas
        x: 193; y: 52; width: 124; height: 124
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
        x: 58; y: 201; width: 394; height: 26
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 58; y: 237; width: 394; height: 34
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        horizontalAlignment: Text.AlignHCenter
    }

    Rectangle {
        x: 173; y: 293; width: 164.5; height: 40; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Text {
            visible: root.accountText.length === 0
            x: 11; y: 12; width: 146; height: 16
            text: "Email or Phone Number"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.accountText = text
        }
    }

    Rectangle {
        x: 250.5; y: 342; width: 86; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Continue"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueRequested() }
    }

    Rectangle {
        x: 20; y: 471; width: 125.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Forgot Password"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.forgotClicked() }
    }

    Rectangle {
        x: 286.5; y: 471; width: 169.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Don't Have an Account?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.createAccountClicked() }
    }

    Rectangle {
        x: 466; y: 471; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
