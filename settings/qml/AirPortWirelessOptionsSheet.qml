import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool separate5GHz: true
    property string networkName5GHz: ""
    property string regionName: "Item 1"
    property bool createHiddenNetwork: true
    property string radioMode: "Item 1"
    property string channel24GHz: ""
    property string channel5GHz: ""
    property bool saveEnabled: false

    signal cancelled()
    signal saved()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnBg: dark ? "#2c2a2a" : "#f5f5f5"
    readonly property color disBtnInk: dark ? "#605f5f" : "#b7b7b7"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

    width: 480
    height: 280
    implicitWidth: 480
    implicitHeight: 280

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text { x: 19; y: 20; text: "Wireless Options"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; color: root.primaryInk }
    Rectangle { x: 12; y: 44.5; width: 456; height: 1; color: root.ruleColor }

    // 5GHz network name checkbox (36, 58) + field (196, 53, 265x24)
    Item {
        x: 36; y: 58; width: 155; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.separate5GHz ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.separate5GHz
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 28; y: 0; text: "5GHz network name:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.separate5GHz = !root.separate5GHz }
    }

    Rectangle {
        x: 196; y: 53; width: 265; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.networkName5GHz; onTextEdited: root.networkName5GHz = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }

    component WifiPopRow: Item {
        property string label: ""
        property real labelX: 81
        property real labelW: 109
        property int labelAlign: Text.AlignRight
        property string value: ""
        x: 0; width: 480; height: 24
        Text { x: parent.labelX; y: 3; width: parent.labelW; height: 17; horizontalAlignment: parent.labelAlign; verticalAlignment: Text.AlignVCenter; text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
        Rectangle {
            x: 194; y: 0; width: 269; height: 24; radius: 6
            color: wpMa.pressed ? root.ctrlPressed : root.ctrlBg
            Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: parent.parent.value; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
            Canvas {
                x: parent.width - 19; y: 4; width: 14; height: 16
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.2); ctx.lineTo(10.0, 6.2)
                    ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.8); ctx.lineTo(10.0, 9.8)
                    ctx.stroke()
                }
            }
            MouseArea { id: wpMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
        }
    }

    WifiPopRow { y: 83; labelX: 133; labelW: 57; label: "Region:"; value: root.regionName }

    // Create hidden network checkbox (195, 116)
    Item {
        x: 195; y: 116; width: 166; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.createHiddenNetwork ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.createHiddenNetwork
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; text: "Create hidden network"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.createHiddenNetwork = !root.createHiddenNetwork }
    }

    WifiPopRow { y: 143; labelX: 111; labelW: 83; labelAlign: Text.AlignLeft; label: "Radio Mode:"; value: root.radioMode }
    WifiPopRow { y: 173; labelX: 83;  labelW: 111; labelAlign: Text.AlignLeft; label: "2.4GHz Channel:"; value: root.channel24GHz }
    WifiPopRow { y: 199; labelX: 95;  labelW: 99; labelAlign: Text.AlignLeft; label: "5GHz Channel:"; value: root.channel5GHz }

    // Cancel (302, 240, 82x24) & disabled Save (384, 240, 82x24)
    Rectangle {
        x: 302; y: 240; width: 82; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 384; y: 240; width: 82; height: 24; radius: 6
        readonly property bool isEn: root.saveEnabled && !root.matchNib
        color: isEn ? (savMa.pressed ? root.ctrlPressed : root.ctrlBg) : root.disBtnBg
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: parent.isEn ? root.ctrlInk : root.disBtnInk }
        MouseArea { id: savMa; anchors.fill: parent; enabled: parent.isEn; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.saved() }
    }
}
