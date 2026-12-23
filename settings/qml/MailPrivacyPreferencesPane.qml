import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool protectMailActivity: true
    property bool hideIpAddress: true
    property bool blockRemoteContent: true

    signal helpClicked()

    implicitWidth: 500
    implicitHeight: 156
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: root.dark ? "#474545" : "#dadada"
    readonly property color textPrimary: root.dark ? "#fafafa" : "#060606"
    readonly property color controlText: root.dark ? "#e3e3e3" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PrivCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 220
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.3);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(12.0, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggled()
        }
    }

    Text {
        x: 20
        y: 20
        text: "Mail Privacy Protection:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    PrivCheck {
        x: 170.5
        y: 20
        checked: root.protectMailActivity
        label: "Protect Mail Activity"
        onToggled: root.protectMailActivity = !root.protectMailActivity
    }

    PrivCheck {
        x: 170.5
        y: 98
        checked: root.hideIpAddress
        label: "Hide IP Address"
        onToggled: root.hideIpAddress = !root.hideIpAddress
    }

    PrivCheck {
        x: 170.5
        y: 120
        checked: root.blockRemoteContent
        label: "Block All Remote Content"
        onToggled: root.blockRemoteContent = !root.blockRemoteContent
    }

    Rectangle {
        x: 456
        y: 116
        width: 24
        height: 24
        radius: 12
        color: hlpArea.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "?"
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            id: hlpArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
