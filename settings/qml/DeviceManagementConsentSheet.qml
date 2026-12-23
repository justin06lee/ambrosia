import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ConfigurationProfilesUI.framework/ADxE_UserConsentForProfile.nib (480x248).
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 248
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Allow Device Management?"
    property string subtitleText: "<DO_NOT_LOCALIZE> (SIGN IN WITH MAID TO MANAGE BY:)"
    property string orgNameText: "<DO_NOT_LOCALIZE> (ORG_NAME)"
    property string orgUrlText: "<DO_NOT_LOCALIZE> (URL)"
    property string warningText: "<DO_NOT_LOCALIZE> (MANAGEMENT WARNING)"
    property string detailsLinkText: "Management Details\u2026"
    signal detailsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color triFill: dark ? "#959494" : "#858585"
    readonly property color linkBlue: dark ? "#419cff" : "#0068da"

    onDarkChanged: triCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20; width: 440; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 44; width: 444; height: 16
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 68; width: 444; height: 16
        text: root.orgNameText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 86; width: 444; height: 14
        text: root.orgUrlText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Light
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 40; y: 114; width: 400; height: 114; radius: 10
        color: root.cardFill

        // Original Ambrosia rounded caution triangle symbol (43x38).
        Canvas {
            id: triCanvas
            x: 178.5; y: 11.5; width: 43; height: 38
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.triFill
                ctx.strokeStyle = root.triFill
                ctx.lineWidth = 5.5
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(21.5, 6.2)
                ctx.lineTo(36.8, 32.5)
                ctx.lineTo(6.2, 32.5)
                ctx.closePath()
                ctx.stroke()
                ctx.fill()

                ctx.fillStyle = root.cardFill
                ctx.beginPath()
                ctx.roundedRect(19.9, 13.0, 3.2, 11.5, 1.6, 1.6)
                ctx.fill()
                ctx.beginPath()
                ctx.arc(21.5, 28.6, 1.9, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        Text {
            x: 20; y: 55; width: 360; height: 16
            text: root.warningText
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Item {
            x: 130; y: 79; width: 140; height: 15
            Text {
                anchors.fill: parent
                text: root.detailsLinkText
                color: root.linkBlue
                font.family: Theme.uiFont
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.detailsClicked() }
        }
    }
}
