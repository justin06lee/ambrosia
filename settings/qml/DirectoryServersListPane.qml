import QtQuick
import Ambrosia

// Open Directory Servers list pane (ODCServersView-view-510x337, 510x337pt).
// Measured against macOS 26 OpenDirectoryConfigUI ODCServersView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 510
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var servers: []
    property int selectedIndex: -1

    signal addServerRequested()
    signal removeServerRequested(int index)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellStripe: dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Striped bordered server list (10, 10, 490x289)
    Rectangle {
        x: 10
        y: 10
        width: 490
        height: 289
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        // Alternating 41pt row stripes
        Rectangle { x: 1; y: 42; width: 488; height: 41; color: root.wellStripe }
        Rectangle { x: 1; y: 124; width: 488; height: 41; color: root.wellStripe }
        Rectangle { x: 1; y: 206; width: 488; height: 41; color: root.wellStripe }

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.servers
            delegate: Rectangle {
                width: ListView.view.width
                height: 41
                color: index === root.selectedIndex ? "#007aff" : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Square +/- pair (10, 307, 45x20)
    Item {
        x: 10
        y: 307
        width: 45
        height: 20

        Canvas {
            id: odcPm
            anchors.fill: parent
            property bool isDark: root.dark
            property bool canRemove: root.selectedIndex >= 0
            onIsDarkChanged: requestPaint()
            onCanRemoveChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                // Left (+) button fill: x=1..22, y=1..19
                if (isDark) {
                    ctx.fillStyle = "#404040"; ctx.fillRect(1, 1, 21, 2);
                    ctx.fillStyle = "#3f3f3f"; ctx.fillRect(1, 3, 21, 3);
                    ctx.fillStyle = "#3e3e3e"; ctx.fillRect(1, 6, 21, 1.5);
                    ctx.fillStyle = "#3d3d3d"; ctx.fillRect(1, 7.5, 21, 2.5);
                    ctx.fillStyle = "#3c3c3c"; ctx.fillRect(1, 10, 21, 2);
                    ctx.fillStyle = "#3b3b3b"; ctx.fillRect(1, 12, 21, 1.5);
                    ctx.fillStyle = "#3a3a3a"; ctx.fillRect(1, 13.5, 21, 2.5);
                    ctx.fillStyle = "#393939"; ctx.fillRect(1, 16, 21, 3);
                } else {
                    ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 1, 21, 2.5);
                    ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 3.5, 21, 4);
                    ctx.fillStyle = "#f8f8f8"; ctx.fillRect(1, 7.5, 21, 3);
                    ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 10.5, 21, 2.5);
                    ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 13, 21, 4);
                    ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 17, 21, 2);
                }
                // Right (-) button fill: x=23..44, y=1..19
                if (isDark) {
                    ctx.fillStyle = "#2f2f2f"; ctx.fillRect(23, 1, 21, 5);
                    ctx.fillStyle = "#2e2e2e"; ctx.fillRect(23, 6, 21, 4.5);
                    ctx.fillStyle = "#2d2d2d"; ctx.fillRect(23, 10.5, 21, 3);
                    ctx.fillStyle = "#2c2c2c"; ctx.fillRect(23, 13.5, 21, 5.5);
                } else {
                    ctx.fillStyle = "#f8f8f8"; ctx.fillRect(23, 1, 21, 6.5);
                    ctx.fillStyle = "#f7f7f7"; ctx.fillRect(23, 7.5, 21, 6);
                    ctx.fillStyle = "#f6f6f6"; ctx.fillRect(23, 13.5, 21, 5.5);
                }
                // Left (+) border
                ctx.fillStyle = isDark ? "#565656" : "#b4b4b4";
                ctx.fillRect(0, 0, 22, 1);
                ctx.fillRect(0, 19, 22, 1);
                ctx.fillRect(0, 0, 1, 20);
                // Right (-) border
                ctx.fillStyle = isDark ? "#3a3a3a" : "#d5d5d5";
                ctx.fillRect(23, 0, 22, 1);
                ctx.fillRect(23, 19, 22, 1);
                ctx.fillRect(44, 0, 1, 20);
                // Shared center divider at x=22 (global x=32)
                ctx.fillStyle = isDark ? "#6b6b6b" : "#b4b4b4";
                ctx.fillRect(22, 0, 1, 20);
                // + glyph centered at (11.5, 10)
                ctx.fillStyle = isDark ? "#e2e2e2" : "#252525";
                ctx.fillRect(6, 9.25, 11, 1.5);
                ctx.fillRect(10.75, 4.5, 1.5, 11);
                // - glyph centered at (33.5, 10)
                ctx.fillStyle = canRemove ? (isDark ? "#e2e2e2" : "#252525") : (isDark ? "#626262" : "#b9b9b9");
                ctx.fillRect(29, 9.5, 9, 1);
            }
        }

        MouseArea {
            x: 0; y: 0; width: 22; height: 20
            onClicked: root.addServerRequested()
        }
        MouseArea {
            x: 23; y: 0; width: 22; height: 20
            enabled: root.selectedIndex >= 0
            onClicked: root.removeServerRequested(root.selectedIndex)
        }
    }
}
