import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKReportProblemController.nib (400x230).
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 230
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headerTitle: "Report a Problem"
    property string reasonLabel: "Report player for:"
    property string selectedReason: ""
    property bool reasonEnabled: false
    property string descriptionText: ""
    property string descriptionPlaceholder: "Describe the problem\u2026"
    property bool sendEnabled: false
    signal reasonClicked()
    signal cancelClicked()
    signal sendClicked(string description)

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkPlaceholder: dark ? "#9a9a9a" : "#808080"
    readonly property color btnFill: dark ? "#303030" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#262626" : "#f5f5f5"
    readonly property color disInk: dark ? "#5c5c5c" : "#b6b6b6"

    onDarkChanged: {
        orbCanvas.requestPaint()
        popChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 24x24 chromatic multi-orb arcade badge
    Canvas {
        id: orbCanvas
        x: 131.5; y: 6; width: 24; height: 24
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
        x: 163.5; y: 10; width: 150; height: 16
        text: root.headerTitle
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 8; y: 47; width: 384; height: 16
        text: root.reasonLabel
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 8; y: 68; width: 384; height: 24; radius: 6
        color: root.reasonEnabled ? root.btnFill : root.disFill

        Text {
            x: 12; y: 0; width: 348; height: 24
            visible: root.selectedReason.length > 0
            text: root.selectedReason
            color: root.reasonEnabled ? root.btnInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            id: popChev
            x: 362; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = (root.reasonEnabled ? root.btnInk : root.disInk).toString()
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8); ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: root.reasonEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (root.reasonEnabled) root.reasonClicked()
        }
    }

    Item {
        x: 8; y: 118; width: 384; height: 74
        Text {
            x: 2; y: 0; width: 380; height: 16
            visible: root.descriptionText.length === 0
            text: root.descriptionPlaceholder
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 2; anchors.rightMargin: 2
            text: root.descriptionText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            wrapMode: TextEdit.Wrap
            visible: !root.matchNib || text.length > 0
            onTextChanged: root.descriptionText = text
        }
    }

    Rectangle {
        x: 263; y: 199; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 337; y: 199; width: 55; height: 24; radius: 6
        color: root.sendEnabled ? root.btnFill : root.disFill
        Text {
            anchors.fill: parent; text: "Send"
            color: root.sendEnabled ? root.btnInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: root.sendEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (root.sendEnabled) root.sendClicked(root.descriptionText)
        }
    }
}
