import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKComposeController.nib (400x231).
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 231
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headerTitle: "Challenge"
    property string toValue: "..."
    property string challengeValue: "..."
    property string messageText: ""
    property string messagePlaceholder: "Enter optional message..."
    signal cancelClicked()
    signal sendClicked(string message)

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkPlaceholder: dark ? "#9a9a9a" : "#808080"
    readonly property color btnFill: dark ? "#303030" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: orbCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 24x24 chromatic multi-orb arcade badge
    Canvas {
        id: orbCanvas
        x: 154; y: 6; width: 24; height: 24
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var g1 = ctx.createRadialGradient(8, 8, 1, 9.5, 11, 8.5)
            g1.addColorStop(0, "#4ce8ff"); g1.addColorStop(1, "#0b7dff")
            ctx.fillStyle = g1; ctx.beginPath(); ctx.arc(9.5, 11, 8.0, 0, Math.PI * 2); ctx.fill()
            var g2 = ctx.createRadialGradient(16, 6, 1, 15.5, 8, 6.8)
            g2.addColorStop(0, "rgba(255,232,38,0.92)"); g2.addColorStop(1, "rgba(64,204,92,0.86)")
            ctx.fillStyle = g2; ctx.beginPath(); ctx.arc(15.5, 8, 6.3, 0, Math.PI * 2); ctx.fill()
            var g3 = ctx.createRadialGradient(9, 19, 0.5, 9, 19, 4.2)
            g3.addColorStop(0, "rgba(195,90,255,0.92)"); g3.addColorStop(1, "rgba(148,40,240,0.88)")
            ctx.fillStyle = g3; ctx.beginPath(); ctx.arc(9, 19, 4.0, 0, Math.PI * 2); ctx.fill()
            var g4 = ctx.createRadialGradient(16.5, 16, 0.5, 16.5, 16.5, 5.8)
            g4.addColorStop(0, "rgba(255,95,120,0.94)"); g4.addColorStop(1, "rgba(255,40,110,0.90)")
            ctx.fillStyle = g4; ctx.beginPath(); ctx.arc(16.5, 16.5, 5.5, 0, Math.PI * 2); ctx.fill()
        }
    }

    Text {
        x: 186; y: 10; width: 120; height: 16
        text: root.headerTitle
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 10; y: 47; width: 24; height: 16
        text: "To:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 36.5; y: 47; width: 353; height: 16
        text: root.toValue
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 10; y: 83; width: 70; height: 16
        text: "Challenge:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 82.5; y: 83; width: 307; height: 16
        text: root.challengeValue
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Item {
        x: 10; y: 119; width: 380; height: 74
        Text {
            x: 2; y: 0; width: 376; height: 16
            visible: root.messageText.length === 0
            text: root.messagePlaceholder
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 2; anchors.rightMargin: 2
            text: root.messageText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            wrapMode: TextEdit.Wrap
            visible: !root.matchNib || text.length > 0
            onTextChanged: root.messageText = text
        }
    }

    Rectangle {
        x: 261; y: 200; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 335; y: 200; width: 55; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Send"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sendClicked(root.messageText) }
    }
}
