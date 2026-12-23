import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string entryType: "IPv4 Port Mapping"
    property var entryTypeChoices: ["IPv4 Port Mapping", "IPv6 Firewall Entry"]
    property string descriptionText: ""
    property string publicUdpPorts: ""
    property string publicTcpPorts: ""
    property string privateIpAddress: ""
    property string privateUdpPorts: ""
    property string privateTcpPorts: ""

    signal cancelled()
    signal saved()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnBg: dark ? "#2b2b2b" : "#e8e8e8"

    width: 487
    height: 355
    implicitWidth: 487
    implicitHeight: 355

    Rectangle { anchors.fill: parent; color: root.groundColor }

    // Firewall Entry Type row (24, 20) + popup (187, 19, 251x24)
    Text { x: 24; y: 20; width: 159; height: 17; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Firewall Entry Type:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
    Rectangle {
        x: 187; y: 19; width: 251; height: 24; radius: 6
        color: typeMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.entryType; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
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
        MouseArea {
            id: typeMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.entryTypeChoices.indexOf(root.entryType)
                root.entryType = root.entryTypeChoices[(idx + 1) % root.entryTypeChoices.length]
            }
        }
    }

    // Description NSComboBox (189, 60, 250x26)
    Text { x: 104; y: 64; width: 79; height: 17; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Description:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
    Rectangle {
        x: 189; y: 60; width: 250; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.left: parent.left; anchors.right: comboDrop.left; anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.leftMargin: 7; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.descriptionText; onTextEdited: root.descriptionText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
        Rectangle {
            id: comboDrop
            x: parent.width - 27; y: 3; width: 22; height: 19; radius: 4.5
            color: root.comboBtnBg
            Canvas {
                anchors.fill: parent
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(7.5, 7.8); ctx.lineTo(11.0, 11.4); ctx.lineTo(14.5, 7.8)
                    ctx.stroke()
                }
            }
        }
    }

    component PortFieldRow: Item {
        property string label: ""
        property real labelX: 64
        property real labelW: 119
        property alias text: inp.text
        x: 0; width: 487; height: 24
        Text { x: parent.labelX; y: 3; width: parent.labelW; height: 17; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
        Rectangle {
            x: 189; y: 0; width: 247; height: 24; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput { id: inp; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7; verticalAlignment: TextInput.AlignVCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true }
        }
    }

    PortFieldRow { y: 91;  labelX: 73; labelW: 110; label: "Public UDP Ports:"; text: root.publicUdpPorts }
    PortFieldRow { y: 121; labelX: 74; labelW: 109; label: "Public TCP Ports:"; text: root.publicTcpPorts }
    PortFieldRow { y: 151; labelX: 64; labelW: 119; label: "Private IP Address:"; text: root.privateIpAddress }
    PortFieldRow { y: 181; labelX: 68; labelW: 115; label: "Private UDP Ports:"; text: root.privateUdpPorts }
    PortFieldRow { y: 211; labelX: 70; labelW: 113; label: "Private TCP Ports:"; text: root.privateTcpPorts }

    // Cancel (309, 315, 82x24) & Save (391, 315, 82x24)
    Rectangle {
        x: 309; y: 315; width: 82; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 391; y: 315; width: 82; height: 24; radius: 6
        color: savMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: savMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saved() }
    }
}
