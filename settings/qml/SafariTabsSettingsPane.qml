import QtQuick
import Ambrosia

// Safari Tabs Settings pane (TabsPreferences-view-715x351, 715x351pt).
// Measured against macOS 27.3 Safari TabsPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 715
    implicitHeight: 351
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string openInTabsMode: "Automatically"
    property bool compactLayout: false
    property bool showColorInTabBar: false
    property bool alwaysShowTitles: false
    property bool cmdClickNewTab: false
    property bool makeNewTabActive: false
    property bool cmd1To9Switch: false

    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 58
        y: 30
        width: 245
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Open pages in tabs instead of windows:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 309
        y: 26
        width: 129.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.openInTabsMode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: tabsChevron
            x: 109
            y: 5
            width: 12
            height: 14
            property color col: root.controlText
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 233
        y: 108
        width: 70
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Tab layout:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    component TabLayoutTile: Item {
        id: tile
        property bool selected: false
        property bool compact: false
        signal clicked()
        width: 76
        height: 54

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: "transparent"
            border.width: tile.selected ? 2 : 0
            border.color: "#007aff"
        }

        // Original Ambrosia sunset-horizon mini preview (70x48, r=5)
        Rectangle {
            x: 3; y: 3; width: 70; height: 48; radius: 5
            clip: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#687490" }
                GradientStop { position: 0.48; color: "#b59172" }
                GradientStop { position: 0.56; color: "#503932" }
                GradientStop { position: 0.78; color: "#9c827d" }
                GradientStop { position: 1.0; color: "#5e535e" }
            }

            // Mini browser window chrome distinguishing Separate vs Compact
            Rectangle {
                x: 8; y: 9; width: 54; height: 39; radius: 4
                color: root.dark ? "#2c2b2b" : "#f5f5f5"
                border.width: 0.5
                border.color: root.dark ? "#474646" : "#d0d0d0"

                // Toolbar / tab strip
                Rectangle {
                    x: 4; y: 4; width: tile.compact ? 22 : 46; height: 5; radius: 2.5
                    color: root.dark ? "#4a4848" : "#dcdcdc"
                }
                Rectangle {
                    visible: tile.compact
                    x: 28; y: 4; width: 22; height: 5; radius: 2.5
                    color: root.dark ? "#3a3838" : "#e8e8e8"
                }
                Rectangle {
                    visible: !tile.compact
                    x: 4; y: 11; width: 22; height: 4; radius: 2
                    color: root.dark ? "#3e3c3c" : "#e4e4e4"
                }
                Rectangle {
                    visible: !tile.compact
                    x: 28; y: 11; width: 22; height: 4; radius: 2
                    color: root.dark ? "#353333" : "#ececec"
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    TabLayoutTile {
        x: 309; y: 72
        selected: !root.compactLayout
        compact: false
        onClicked: root.compactLayout = false
    }

    TabLayoutTile {
        x: 401; y: 72
        selected: root.compactLayout
        compact: true
        onClicked: root.compactLayout = true
    }

    Text {
        x: 318
        y: 129
        width: 58.5
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Separate"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        MouseArea { anchors.fill: parent; onClicked: root.compactLayout = false }
    }

    Text {
        x: 409.5
        y: 129
        width: 59
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Compact"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        MouseArea { anchors.fill: parent; onClicked: root.compactLayout = true }
    }

    component TabCheck: Item {
        id: tc
        property string label: ""
        property bool checked: false
        signal toggled(bool value)

        x: 309
        width: 340
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: tc.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: tcCanvas
                anchors.fill: parent
                visible: tc.checked
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22.5
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: tc.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: tc.toggled(!tc.checked)
        }
    }

    TabCheck {
        y: 151
        label: "Show color in tab bar"
        checked: root.showColorInTabBar
        onToggled: function(v) { root.showColorInTabBar = v }
    }

    TabCheck {
        y: 173
        label: "Always show website titles in tabs"
        checked: root.alwaysShowTitles
        onToggled: function(v) { root.alwaysShowTitles = v }
    }

    Text {
        x: 230.5
        y: 203
        width: 72.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Navigation:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    TabCheck {
        y: 203
        label: "⌘‐click opens a link in a new tab"
        checked: root.cmdClickNewTab
        onToggled: function(v) { root.cmdClickNewTab = v }
    }

    TabCheck {
        y: 225
        label: "When a new tab or window opens, make it active"
        checked: root.makeNewTabActive
        onToggled: function(v) { root.makeNewTabActive = v }
    }

    TabCheck {
        y: 247
        label: "Use ⌘‐1 through ⌘‐9 to switch tabs"
        checked: root.cmd1To9Switch
        onToggled: function(v) { root.cmd1To9Switch = v }
    }

    // Keyboard shortcut legend rows
    component ShortcutRow: Item {
        id: sr
        property real cmdX: 254
        property real keyX: 266
        property real keyW: 37
        property string keySuffix: ""
        property string desc: ""
        x: 0
        width: 650
        height: 16

        Text {
            x: sr.cmdX
            y: -1
            width: 16
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "⌘"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        Text {
            x: sr.keyX
            y: 0
            width: sr.keyW
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: sr.keySuffix
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }
        Text {
            x: 309
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: sr.desc
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }
    }

    ShortcutRow {
        y: 269
        cmdX: 254; keyX: 266; keyW: 37
        keySuffix: "‐click:"
        desc: "Opens a link in a new tab, and makes it the active tab."
    }

    ShortcutRow {
        y: 285
        cmdX: 224.5; keyX: 236.5; keyW: 66.5
        keySuffix: "‐Shift‐click:"
        desc: "Opens a link in a new tab."
    }

    ShortcutRow {
        y: 301
        cmdX: 213.5; keyX: 225.5; keyW: 77.5
        keySuffix: "‐Option‐click:"
        desc: "Opens a link in a new window, and makes it the active window."
    }

    ShortcutRow {
        y: 317
        cmdX: 184; keyX: 196; keyW: 107
        keySuffix: "‐Option‐Shift‐click:"
        desc: "Opens a link in a new window."
    }

    Rectangle {
        x: 671
        y: 307
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
