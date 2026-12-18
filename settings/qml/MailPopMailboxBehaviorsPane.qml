// macOS 26 Mail POP Mailbox Behaviors pane — pixel-matched to
// Mail_PreferencesWindow_POPMailboxBehaviorsController-view-302x300 in Dark & Light modes at 2x Retina.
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
    property string eraseJunk: ""
    property string eraseDeleted: ""
    property bool moveDeletedToTrash: true
    property var eraseOptions: ["Never", "After one day", "After one week", "After one month", "When quitting Mail"]

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color cbFill: dark ? "#343434" : "#dedede"
    readonly property color cbCheckedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbCheckColor: dark ? "#dddddd" : "#262626"
    readonly property color popFill: dark ? "#303030" : "#e3e3e3"
    readonly property color popPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color popText: dark ? "#dfdfdf" : "#232323"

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
