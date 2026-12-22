import QtQuick
import Ambrosia

// Control Strip F1-F12 hardware function key row bar (macOS 27.3 FunctionRowBar, 1005x24).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal functionKeyPressed(int number)

    implicitWidth: 1005
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color keyBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color keyInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    readonly property var keys: [
        { x: 0.0,   w: 76.5, label: "F1"  },
        { x: 84.5,  w: 76.5, label: "F2"  },
        { x: 169.0, w: 76.5, label: "F3"  },
        { x: 253.5, w: 76.0, label: "F4"  },
        { x: 337.5, w: 76.5, label: "F5"  },
        { x: 422.0, w: 76.5, label: "F6"  },
        { x: 506.5, w: 76.5, label: "F7"  },
        { x: 591.0, w: 76.5, label: "F8"  },
        { x: 675.5, w: 76.5, label: "F9"  },
        { x: 760.0, w: 76.0, label: "F10" },
        { x: 844.0, w: 76.5, label: "F11" },
        { x: 928.5, w: 76.5, label: "F12" }
    ]

    Repeater {
        model: root.keys.length
        delegate: Rectangle {
            x: root.keys[index].x
            y: 0
            width: root.keys[index].w
            height: 24
            radius: 6
            color: root.keyBg

            Text {
                anchors.centerIn: parent
                text: root.keys[index].label
                color: root.keyInk
                font.family: Theme.uiFont
                font.pixelSize: 15
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.functionKeyPressed(index + 1)
            }
        }
    }
}
