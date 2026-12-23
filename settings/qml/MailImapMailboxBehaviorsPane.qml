// macOS 27.3 Golden Gate Mail IMAP Mailbox Behaviors pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc IMAPMailboxBehaviorsController (273x300) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 273
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string draftsMailbox: ""
    property string sentMailbox: ""
    property string junkMailbox: ""
    property string eraseJunk: "Never"
    property string trashMailbox: ""
    property string eraseDeleted: "After one month"
    property string archiveMailbox: ""
    property var eraseOptions: ["Never", "After one day", "After one week", "After one month", "When quitting Mail"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component ImapPopup: Rectangle {
        property string currentText: ""
        signal clicked()
        x: 114.5
        width: 138
        height: 20
        radius: 5
        color: ipMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 7
            y: 0
            width: parent.width - 24
            height: parent.height
            text: parent.currentText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: ipChev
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
                function onDarkChanged() { ipChev.requestPaint() }
            }
        }

        MouseArea {
            id: ipMa
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    component RightLabel: Text {
        x: 18
        width: 88.5
        height: 14
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    RightLabel { y: 23; text: "Drafts Mailbox:" }
    ImapPopup { y: 20; currentText: root.draftsMailbox }

    RightLabel { y: 51; text: "Sent Mailbox:" }
    ImapPopup { y: 48; currentText: root.sentMailbox }

    RightLabel { y: 79; text: "Junk Mailbox:" }
    ImapPopup { y: 76; currentText: root.junkMailbox }

    Text {
        x: 114.5
        y: 104
        width: 142
        height: 14
        text: "Erase junk messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }
    ImapPopup {
        y: 126
        currentText: root.eraseJunk
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseJunk)
            root.eraseJunk = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }

    RightLabel { y: 157; text: "Trash Mailbox:" }
    ImapPopup { y: 154; currentText: root.trashMailbox }

    Text {
        x: 114.5
        y: 182
        width: 142
        height: 14
        text: "Erase deleted messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }
    ImapPopup {
        y: 204
        currentText: root.eraseDeleted
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseDeleted)
            root.eraseDeleted = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }

    RightLabel { y: 235; text: "Archive Mailbox:" }
    ImapPopup { y: 232; currentText: root.archiveMailbox }
}
