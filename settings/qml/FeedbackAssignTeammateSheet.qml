import QtQuick
import Ambrosia

// Feedback Assistant Assign to Teammate sheet (FBAAssignParticipantController-view-559x440, 559x440pt).
// Measured against macOS 27.3 Feedback Assistant FBAAssignParticipantController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 559
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var participants: []
    property int selectedIndex: -1
    property bool assignEnabled: true

    signal cancelled()
    signal assigned(int index)

    readonly property bool canAssign: assignEnabled || (selectedIndex >= 0 && selectedIndex < participants.length)
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#dad9d9" : "#515151"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color searchFill: dark ? "#181818" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color searchPlaceholder: dark ? "#9e9e9e" : "#767676"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#404040" : "#e8e8e8"
    readonly property color headerDivider: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSubDivider: dark ? "#323232" : "#e8e8e8"
    readonly property color colDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisabledText: dark ? "#616060" : "#b6b6b6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 20
        width: root.width
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Assign to Teammate"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.titleColor
    }

    // Search pill
    Rectangle {
        x: 19
        y: 43
        width: 521
        height: 26
        radius: 13
        color: root.searchFill
        border.width: 1
        border.color: root.searchBorder

        Canvas {
            id: assignSearchIcon
            x: 8
            y: 6
            width: 14
            height: 14
            property color iconColor: root.searchPlaceholder
            onIconColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = iconColor;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.6, 5.6, 4.1, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(8.7, 8.7);
                ctx.lineTo(12.2, 12.2);
                ctx.stroke();
            }
        }

        TextInput {
            id: assignSearchInput
            x: 24
            y: 5
            width: 486
            height: 16
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: assignSearchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.searchPlaceholder
            }
        }
    }

    // Bordered table well with Name / Role columns
    Rectangle {
        x: 20
        y: 76
        width: 519
        height: 300
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Rectangle { x: 24; y: 7; width: 1; height: 16; color: root.colDivider }
        Text {
            x: 30
            y: 8
            height: 15
            verticalAlignment: Text.AlignVCenter
            text: "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
        }

        Rectangle { x: 383; y: 7; width: 1; height: 16; color: root.colDivider }
        Text {
            x: 389
            y: 8
            height: 15
            verticalAlignment: Text.AlignVCenter
            text: "Role"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
        }

        Rectangle { x: 488; y: 7; width: 1; height: 16; color: root.colDivider }

        Rectangle { x: 1; y: 28; width: 517; height: 1; color: root.headerDivider }
        Rectangle { x: 1; y: 29; width: 517; height: 0.5; color: root.headerSubDivider }

        ListView {
            x: 1
            y: 30
            width: 517
            height: 269
            clip: true
            model: root.participants
            delegate: Rectangle {
                width: ListView.view.width
                height: 26
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 29
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                Text {
                    x: 388
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.role || ""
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

    Rectangle {
        x: 396.5
        y: 396
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 474.5
        y: 396
        width: 64.5
        height: 24
        radius: 6
        color: !root.canAssign ? root.btnDisabledFill : (assignMa.pressed ? root.btnPress : root.btnFill)
        Text {
            anchors.centerIn: parent
            text: "Assign"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canAssign ? root.btnText : root.btnDisabledText
        }
        MouseArea {
            id: assignMa
            anchors.fill: parent
            enabled: root.canAssign
            onClicked: root.assigned(root.selectedIndex)
        }
    }
}
