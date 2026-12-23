import QtQuick
import Ambrosia

// Print Dialog ColorSync Profile Browser sheet (CSProfileBrowser, 359x276).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (CSProfileBrowser.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 359
    implicitHeight: 276
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var profiles: []
    property int selectedIndex: -1

    signal cancelled()
    signal accepted(int selectedIndex)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderText: dark ? "#989898" : "#808080"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerBottom: dark ? "#383838" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    // NSSearchField capsule bezel draws around AppKit frame (12, 12, 335x22) -> (11, 10, 337x26)
    Rectangle {
        x: 11
        y: 10
        width: 337
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: mag
            x: 8
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.placeholderText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(6.0, 6.0, 3.8, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(8.8, 8.8);
                ctx.lineTo(12.0, 12.0);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { mag.requestPaint(); }
            }
        }

        Text {
            visible: root.searchQuery.length === 0
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // ColorSync Profiles table (12, 42, 335x191)
    Rectangle {
        x: 12
        y: 42
        width: 335
        height: 191
        color: root.tableBase
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: 333
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "ColorSync Profiles:"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelText
            }
        }
        Rectangle {
            x: 1
            y: 28
            width: 333
            height: 1
            color: root.headerBottom
        }

        Item {
            x: 1
            y: 29
            width: 333
            height: 161
            clip: true

            Repeater {
                model: 11
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 16
                    width: 333
                    height: 16
                    color: (index % 2 === 1) ? root.tableAlt : root.tableBase
                }
            }

            Rectangle {
                x: 0
                y: 0
                width: 333
                height: 0.5
                color: root.dark ? "#2e2e2e" : "#e5e5e5"
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.profiles
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 16
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(modelData)
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    Rectangle {
        x: 203
        y: 241
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 281
        y: 241
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.selectedIndex) }
    }
}
