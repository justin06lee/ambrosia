import QtQuick
import Ambrosia

// Open Directory Servers list pane (ODCServersView-view-510x337, 510x337pt).
// Measured against macOS 27.3 OpenDirectoryConfigUI ODCServersView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 510
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var servers: []
    property int selectedIndex: -1
    property bool removeEnabled: true

    signal addServerRequested()
    signal removeServerRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellStripe: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"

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
            property bool canRemove: root.removeEnabled
            onIsDarkChanged: requestPaint()
            onCanRemoveChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                function fillEnabled(rx, rw) {
                    if (isDark) {
                        ctx.fillStyle = "#454343"; ctx.fillRect(rx, 1, rw, 2);
                        ctx.fillStyle = "#444242"; ctx.fillRect(rx, 3, rw, 3);
                        ctx.fillStyle = "#434141"; ctx.fillRect(rx, 6, rw, 1.5);
                        ctx.fillStyle = "#424040"; ctx.fillRect(rx, 7.5, rw, 2.5);
                        ctx.fillStyle = "#413f3f"; ctx.fillRect(rx, 10, rw, 2);
                        ctx.fillStyle = "#403f3f"; ctx.fillRect(rx, 12, rw, 1.5);
                        ctx.fillStyle = "#3f3e3e"; ctx.fillRect(rx, 13.5, rw, 2.5);
                        ctx.fillStyle = "#3f3d3d"; ctx.fillRect(rx, 16, rw, 3);
                    } else {
                        ctx.fillStyle = "#fafafa"; ctx.fillRect(rx, 1, rw, 2.5);
                        ctx.fillStyle = "#f9f9f9"; ctx.fillRect(rx, 3.5, rw, 3.5);
                        ctx.fillStyle = "#f8f8f8"; ctx.fillRect(rx, 7, rw, 3);
                        ctx.fillStyle = "#f7f7f7"; ctx.fillRect(rx, 10, rw, 3);
                        ctx.fillStyle = "#f6f6f6"; ctx.fillRect(rx, 13, rw, 3.5);
                        ctx.fillStyle = "#f5f5f5"; ctx.fillRect(rx, 16.5, rw, 2.5);
                    }
                }
                // Left (+) fill
                fillEnabled(1, 21);
                // Right (-) fill
                if (canRemove) {
                    fillEnabled(23, 21);
                } else {
                    var gd = ctx.createLinearGradient(0, 1, 0, height - 1);
                    gd.addColorStop(0, isDark ? "#3a3939" : "#fcfcfc");
                    gd.addColorStop(1, isDark ? "#363535" : "#f9f9f9");
                    ctx.fillStyle = gd;
                    ctx.fillRect(23, 1, 21, height - 2);
                }
                // Left (+) border
                ctx.fillStyle = isDark ? "#5b5959" : "#b4b4b4";
                ctx.fillRect(0, 0, 22, 1);
                ctx.fillRect(0, 19, 22, 1);
                ctx.fillRect(0, 0, 1, 20);
                // Right (-) border
                ctx.fillStyle = canRemove ? (isDark ? "#5b5959" : "#b4b4b4") : (isDark ? "#484747" : "#dadada");
                ctx.fillRect(23, 0, 22, 1);
                ctx.fillRect(23, 19, 22, 1);
                ctx.fillRect(44, 0, 1, 20);
                // Shared center divider at x=22 (global x=32)
                ctx.fillStyle = isDark ? "#848383" : "#b4b4b4";
                ctx.fillRect(22, 0, 1, 20);
                // + glyph centered at (11.5, 10)
                ctx.fillStyle = isDark ? "#e3e2e2" : "#2a2a2a";
                ctx.fillRect(6, 9.25, 11, 1.5);
                ctx.fillRect(10.75, 4.5, 1.5, 11);
                // - glyph centered at (33.5, 10)
                ctx.fillStyle = canRemove ? (isDark ? "#e3e2e2" : "#2a2a2a") : (isDark ? "#737272" : "#c7c7c7");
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
