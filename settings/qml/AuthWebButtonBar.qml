import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKWebViewButtonBar.nib (436x50).
Item {
    id: root
    implicitWidth: 436
    implicitHeight: 50
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string leftButtonText: "Button"
    property string statusText: "Label"
    property string secondaryButtonText: "Button"
    property string primaryButtonText: "Button"
    property bool showHelpButton: true
    property bool spinning: true
    signal helpClicked()
    signal leftClicked()
    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: spinnerCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20; y: 7.5; width: 64.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.leftButtonText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.leftClicked() }
    }

    // Translucent help circle button positioned at (18.5, 8.5)
    Rectangle {
        visible: root.showHelpButton
        x: 18.5; y: 8.5; width: 24; height: 24; radius: 12
        color: root.dark ? "#14ffffff" : "#14000000"
        Text {
            anchors.fill: parent; text: "?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // 8-spoke 16x16 indeterminate spinner (x=210, y=11.5)
    Canvas {
        id: spinnerCanvas
        visible: root.spinning
        x: 210; y: 11.5; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4.0 - Math.PI / 2.0
                var alpha = 0.20 + (i / 8.0) * 0.45
                ctx.strokeStyle = root.dark ? ("rgba(235,235,235," + alpha.toFixed(2) + ")")
                                            : ("rgba(30,30,30," + alpha.toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(a) * 3.2, 8 + Math.sin(a) * 3.2)
                ctx.lineTo(8 + Math.cos(a) * 6.5, 8 + Math.sin(a) * 6.5)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 234; y: 11.5; width: 38; height: 16
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 275; y: 7.5; width: 64.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.secondaryButtonText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
    }

    Rectangle {
        x: 351.5; y: 7.5; width: 64.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.primaryButtonText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.primaryClicked() }
    }
}
