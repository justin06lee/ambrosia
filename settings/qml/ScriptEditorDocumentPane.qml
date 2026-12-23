import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string bundleName: ""
    property string bundleIdentifier: ""
    property string shortVersion: ""
    property string bundleVersion: ""
    property string copyrightText: ""
    property string scriptingDefinition: ""
    property int activeBottomTab: 1

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color segSelBg: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 700
    implicitHeight: 650

    Rectangle { anchors.fill: parent; color: root.groundColor }

    // Left bottom Description header + well (0, 457, 401x164)
    Text {
        x: 5; y: 438; width: 80; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Description"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.primaryInk
    }
    Rectangle {
        x: 0; y: 457; width: 401; height: 164
        color: root.wellBg
    }

    // Right sidebar: Bundle Info (x=402..700)
    Text {
        x: 410; y: 8; width: 90; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Bundle Info"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.primaryInk
    }

    component InfoRow: Item {
        property string label: ""
        property alias text: inp.text
        x: 402; width: 298; height: 24

        Text {
            x: 18; y: 6; width: 97; height: 13
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            text: parent.label
            font.family: Theme.uiFont; font.pixelSize: 10
            color: root.primaryInk
        }
        Rectangle {
            x: 117; y: 0; width: 162; height: 24; radius: 5
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                id: inp
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk; clip: true
            }
        }
    }

    InfoRow { y: 29; label: "Name"; text: root.bundleName }
    InfoRow { y: 56; label: "Identifier"; text: root.bundleIdentifier }
    InfoRow { y: 83; label: "Short Version"; text: root.shortVersion }
    InfoRow { y: 110; label: "Bundle Version"; text: root.bundleVersion }
    InfoRow { y: 137; label: "Copyright"; text: root.copyrightText }
    InfoRow { y: 164; label: "Scripting Definition"; text: root.scriptingDefinition }

    // Separator rule (402, 194.5, 298x1)
    Rectangle { x: 402; y: 194.5; width: 298; height: 1; color: root.ruleColor }

    // Resources header + action popup
    Text {
        x: 410; y: 204; width: 80; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Resources"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.primaryInk
    }
    Rectangle {
        x: 630.5; y: 201; width: 49.5; height: 20; radius: 5
        color: root.ctrlBg
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 10; height: 10
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 3.6); ctx.lineTo(5.0, 6.6); ctx.lineTo(7.8, 3.6)
                ctx.stroke()
            }
        }
    }

    // Resources outline well (402, 226, 298x395)
    Rectangle { x: 402; y: 226; width: 298; height: 1; color: root.wellBorder }
    Rectangle { x: 402; y: 227; width: 298; height: 394; color: root.wellBg }

    // Bottom bar 3-segment accessory control (19, 623, 76x24)
    Rectangle {
        x: 19; y: 623; width: 76; height: 24; radius: 6
        color: root.ctrlBg

        Rectangle {
            x: root.activeBottomTab * 25; y: 0; width: 26; height: 24; radius: 6
            color: root.segSelBg
        }

        Canvas {
            anchors.fill: parent
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            property int activeTab: root.activeBottomTab; onActiveTabChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                var ink = root.ctrlInk
                // Segment 0: info circle (center 12.5, 12)
                ctx.strokeStyle = ink; ctx.fillStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"
                ctx.beginPath(); ctx.arc(12.5, 12.0, 6.0, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.arc(12.5, 9.0, 0.9, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath(); ctx.moveTo(12.5, 11.2); ctx.lineTo(12.5, 15.0); ctx.stroke()
                // Segment 1: return arrow (center 38, 12)
                ctx.beginPath()
                ctx.moveTo(42.5, 8.0); ctx.lineTo(42.5, 12.2); ctx.lineTo(33.5, 12.2)
                ctx.moveTo(36.5, 9.5); ctx.lineTo(33.5, 12.2); ctx.lineTo(36.5, 15.0)
                ctx.stroke()
                // Segment 2: list lines (center 63.5, 12)
                var ys = [8.5, 12.0, 15.5]
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath(); ctx.arc(58.5, ys[i], 0.85, 0, Math.PI * 2); ctx.fill()
                    ctx.beginPath(); ctx.moveTo(61.0, ys[i]); ctx.lineTo(68.0, ys[i]); ctx.stroke()
                }
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: function(m) { root.activeBottomTab = Math.min(2, Math.max(0, Math.floor(m.x / 25.3))) }
        }
    }
}
