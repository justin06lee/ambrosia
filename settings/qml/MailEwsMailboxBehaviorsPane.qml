// macOS 27.3 Golden Gate Mail Exchange (EWS) Mailbox Behaviors pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc EWSMailboxBehaviorsController (334x300) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 334
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool storeDraftsOnServer: true
    property bool storeSentOnServer: true
    property bool storeJunkOnServer: true
    property bool storeDeletedOnServer: true
    property string eraseJunk: "Never"
    property string eraseDeleted: "After one month"
    property var eraseOptions: ["Never", "After one day", "After one week", "After one month", "When quitting Mail"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20
        width: 294
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: scMark
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.6, 7.2)
                    ctx.lineTo(6.0, 9.6)
                    ctx.lineTo(10.4, 4.4)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { scMark.requestPaint() }
                }
                Connections {
                    target: scMark.parent.parent
                    function onCheckedChanged() { scMark.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    component SmallPopup: Rectangle {
        property string currentText: ""
        signal clicked()
        height: 20
        radius: 5
        color: spMa.pressed ? root.popPressed : root.popFill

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
            id: spChev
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
                function onDarkChanged() { spChev.requestPaint() }
            }
        }

        MouseArea {
            id: spMa
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    SmallCheck {
        y: 20
        checked: root.storeDraftsOnServer
        label: "Store draft messages on the server"
        onToggled: root.storeDraftsOnServer = !root.storeDraftsOnServer
    }

    SmallCheck {
        y: 40
        checked: root.storeSentOnServer
        label: "Store sent messages on the server"
        onToggled: root.storeSentOnServer = !root.storeSentOnServer
    }

    SmallCheck {
        y: 60
        checked: root.storeJunkOnServer
        label: "Store junk messages on the server"
        onToggled: root.storeJunkOnServer = !root.storeJunkOnServer
    }

    Text {
        x: 37
        y: 85
        width: 117.5
        height: 14
        text: "Erase junk messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    SmallPopup {
        x: 158.5
        y: 82
        width: 155.5
        currentText: root.eraseJunk
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseJunk)
            root.eraseJunk = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }

    SmallCheck {
        y: 110
        checked: root.storeDeletedOnServer
        label: "Store deleted messages on the server"
        onToggled: root.storeDeletedOnServer = !root.storeDeletedOnServer
    }

    Text {
        x: 37
        y: 135
        width: 135
        height: 14
        text: "Erase deleted messages:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    SmallPopup {
        x: 176
        y: 132
        width: 138
        currentText: root.eraseDeleted
        onClicked: {
            var idx = root.eraseOptions.indexOf(root.eraseDeleted)
            root.eraseDeleted = root.eraseOptions[(idx + 1) % root.eraseOptions.length]
        }
    }
}
