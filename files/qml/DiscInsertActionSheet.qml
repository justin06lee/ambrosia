import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate SystemUIServer.app/AskDialog.nib (407x184).
Item {
    id: root
    implicitWidth: 407
    implicitHeight: 184
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string messageText: matchNib ? "<< do not localize >>" : "You inserted a blank disc. Choose an action from the pop-up menu or click Ignore."
    property string actionLabel: "Action:"
    property string selectedAction: matchNib ? "<< do not localize >>" : "Open Finder"
    property string ejectText: "Eject"
    property string ignoreText: "Ignore"
    property string okText: "OK"
    signal actionClicked()
    signal helpClicked()
    signal ejectClicked()
    signal ignoreClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: popupChevrons.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 103; y: 15; width: 288; height: 64
        text: root.messageText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        x: 103; y: 88; width: 59; height: 17
        text: root.actionLabel
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Action pop-up button (x=164, y=85.5, w=207, h=24)
    Rectangle {
        x: 164; y: 85.5; width: 207; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 12; y: 0; width: 172; height: 24
            text: root.selectedAction
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: popupChevrons
            x: 185; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk.toString()
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                // Up chevron
                ctx.beginPath()
                ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2)
                ctx.stroke()
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionClicked() }
    }

    Rectangle {
        x: 18.5; y: 142; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 49; y: 142.5; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.ejectText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }

    Rectangle {
        x: 231; y: 142.5; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.ignoreText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ignoreClicked() }
    }

    Rectangle {
        x: 315; y: 142.5; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.okText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
