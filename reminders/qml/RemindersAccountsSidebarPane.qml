// RemindersAccountsSidebarPane.qml — macOS 27.3 Reminders Accounts & Lists sidebar shell
// Storyboard: Reminders.app/TTRMAccountsListsViewController.storyboardc:TTRMAccountsListsViewController (459x873)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 459
    implicitHeight: 873
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var lists: []

    signal addListClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#303030"
    readonly property color iconColor: dark ? "#a8a7a7" : "#6c6c6c"

    color: bgColor

    ListView {
        x: 0; y: 0; width: parent.width; height: parent.height - 32
        clip: true
        model: root.lists
        delegate: Item {
            width: ListView.view.width
            height: 28
            Text {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textColor
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
            }
        }
    }

    // Footer: ⊕ Add List button
    Item {
        x: 9; y: 850; width: 80; height: 18

        Canvas {
            id: addIcon
            x: 0; y: 1; width: 15; height: 15
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(7.5, 7.5, 5.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(4.6, 7.5)
                ctx.lineTo(10.4, 7.5)
                ctx.moveTo(7.5, 4.6)
                ctx.lineTo(7.5, 10.4)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { addIcon.requestPaint() }
            }
        }

        Text {
            x: 17; y: 0
            text: "Add List"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addListClicked()
        }
    }
}
