import QtQuick
import Ambrosia

// Screen Sharing Blocked Users preferences pane (BlockPreferencesModule, 404x370).
// Pixel-matched against macOS 27.3 Screen Sharing.app (BlockPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 404
    implicitHeight: 370
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool allowRequests: true
    property int allowIndex: 0
    property var blockedUsers: []
    property int selectedIndex: -1
    property bool canRemove: true

    readonly property var allowOptions: ["Everyone", "My Contacts"]

    signal addClicked()
    signal removeClicked(int index)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color tableBorder: dark ? "#404040" : "#e8e8e8"
    readonly property color rowBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowAlt: dark ? "#2c2c2c" : "#f4f5f5"

    // Allow screen sharing requests from:
    Item {
        x: 16
        y: 15
        width: 242
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.allowRequests ? root.checkActiveFill : root.checkFill

            Canvas {
                id: allowCheck
                visible: root.allowRequests
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.checkGlyph;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.4, 8.4);
                    ctx.lineTo(6.9, 11.1);
                    ctx.lineTo(11.6, 4.9);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { allowCheck.requestPaint(); }
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Allow screen sharing requests from:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.allowRequests = !root.allowRequests }
    }

    // Everyone popup (263, 11, 125x24)
    Rectangle {
        x: 263
        y: 11
        width: 125
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.allowOptions[root.allowIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: chev
            x: 106
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.allowIndex = (root.allowIndex + 1) % root.allowOptions.length }
    }

    Text {
        x: 14
        y: 58
        width: 376
        text: "Block the following users from screen sharing with you:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Striped table (16, 82, 372x244; 36pt rows inside 370x242)
    Rectangle {
        x: 16
        y: 82
        width: 372
        height: 244
        color: root.rowBase
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: 370
            height: 242
            clip: true

            Repeater {
                model: 7
                Rectangle {
                    x: 0
                    y: index * 36
                    width: 370
                    height: 36
                    color: (index % 2 === 1) ? root.rowAlt : root.rowBase
                }
            }

            ListView {
                anchors.fill: parent
                model: root.blockedUsers
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 36
                    color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // smallSquare + | - pair (16, 334, 23x20 + 38, 334, 23x20; shared center divider at x=38)
    Rectangle {
        x: 16
        y: 334
        width: 23
        height: 20
        color: "transparent"
        border.width: 1
        border.color: root.dark ? "#5b5959" : "#b4b4b4"

        Rectangle {
            x: 1; y: 1; width: 21; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.dark ? "#454343" : "#fafafa" }
                GradientStop { position: 1.0; color: root.dark ? "#3f3d3d" : "#f5f5f5" }
            }
        }
        Rectangle { x: 6.5; y: 9.5; width: 10; height: 1.5; color: root.dark ? "#e0e0e0" : "#242424" }
        Rectangle { x: 10.75; y: 5.25; width: 1.5; height: 10; color: root.dark ? "#e0e0e0" : "#242424" }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
    }

    Rectangle {
        x: 38
        y: 334
        width: 23
        height: 20
        color: "transparent"
        border.width: 1
        border.color: (root.canRemove || root.selectedIndex >= 0)
                      ? (root.dark ? "#5b5959" : "#b4b4b4")
                      : (root.dark ? "#3a3a3a" : "#d5d5d5")

        Rectangle {
            x: 1; y: 1; width: 21; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: (root.canRemove || root.selectedIndex >= 0) ? (root.dark ? "#454343" : "#fafafa") : (root.dark ? "#2f2f2f" : "#f8f8f8") }
                GradientStop { position: 1.0; color: (root.canRemove || root.selectedIndex >= 0) ? (root.dark ? "#3f3d3d" : "#f5f5f5") : (root.dark ? "#2c2c2c" : "#f6f6f6") }
            }
        }
        Rectangle {
            x: 6.5; y: 9.5; width: 10; height: 1.5
            color: (root.canRemove || root.selectedIndex >= 0)
                   ? (root.dark ? "#e0e0e0" : "#242424")
                   : (root.dark ? "#6d6d6d" : "#c3c3c3")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canRemove || root.selectedIndex >= 0
            onClicked: root.removeClicked(root.selectedIndex)
        }
    }

    // Shared composited center vertical seam between + and -
    Rectangle {
        x: 38
        y: 334
        width: 1
        height: 20
        color: root.dark ? "#848383" : "#b4b4b4"
    }
}
