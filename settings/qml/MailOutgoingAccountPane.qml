// macOS 27.3 Golden Gate Mail Outgoing Account selector pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc ParentAccountServerSettingsController (450x279) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 279
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string outgoingAccount: ""
    property var accounts: ["iCloud", "Edit SMTP Server List…"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 23
        width: 125
        height: 14
        text: "Outgoing Mail Account:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Outgoing Mail Account popup (151,20 279x20, r: 5)
    Rectangle {
        x: 151
        y: 20
        width: 279
        height: 20
        radius: 5
        color: outAccMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 8
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.outgoingAccount
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: outAccChev
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popText
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.6, 4.4)
                ctx.lineTo(5.0, 2.0)
                ctx.lineTo(7.4, 4.4)
                ctx.moveTo(2.6, 7.6)
                ctx.lineTo(5.0, 10.0)
                ctx.lineTo(7.4, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { outAccChev.requestPaint() }
            }
        }

        MouseArea {
            id: outAccMa
            anchors.fill: parent
            onClicked: {
                var idx = root.accounts.indexOf(root.outgoingAccount)
                root.outgoingAccount = root.accounts[(idx + 1) % root.accounts.length]
            }
        }
    }
}
