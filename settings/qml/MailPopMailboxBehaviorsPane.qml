// macOS 27.3 Golden Gate Mail POP Mailbox Behaviors pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc POPMailboxBehaviorsController (317x300) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 317
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string eraseJunk: "Never"
    property string eraseDeleted: "After one month"
    property bool moveDeletedToTrash: true
    property var eraseOptions: ["Never", "After one day", "After one week", "After one month", "When quitting Mail"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#e5e5e5" : "#242424"
    readonly property color cbFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbCheckedFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbCheckColor: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color popText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component PopSmallPopup: Rectangle {
        property string currentText: ""
        signal clicked()
        height: 20
        radius: 5
        color: pspMa.pressed ? root.popPressed : root.popFill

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
            id: pspChev
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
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
                function onDarkChanged() { pspChev.requestPaint() }
            }
        }

        MouseArea {
            id: pspMa
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 20
        y: 23
        width: 115.5
        height: 14
        text: "Erase junk messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    PopSmallPopup {
        x: 141.5
        y: 20
        width: 155.5
        currentText: root.eraseJunk
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseJunk)
            root.eraseJunk = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }

    Text {
        x: 20
        y: 51
        width: 133
        height: 14
        text: "Erase deleted messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    PopSmallPopup {
        x: 159
        y: 48
        width: 138
        currentText: root.eraseDeleted
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseDeleted)
            root.eraseDeleted = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }

    // Move deleted messages to the Trash mailbox (20,76 277x14, checked)
    Item {
        x: 20
        y: 76
        width: 277
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.moveDeletedToTrash ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: popTrashCheck
                anchors.fill: parent
                visible: root.moveDeletedToTrash
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.7)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { popTrashCheck.requestPaint() }
                    function onMoveDeletedToTrashChanged() { popTrashCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Move deleted messages to the Trash mailbox"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.moveDeletedToTrash = !root.moveDeletedToTrash
        }
    }
}
