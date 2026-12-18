// macOS 26 Rapport Device Pairing authentication code sheet — pixel-matched to
// RapportUI_RPPairingUI_macOS_RPPairingViewController-view-440x168 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 440
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string code: ""

    signal cancelled()
    signal verified(string code)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color btnDisFill: dark ? "#262626" : "#ececec"
    readonly property color btnDisText: dark ? "#5c5c5c" : "#afafaf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 404
        height: 16
        text: "Enter the authentication code shown on the other device"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 6-digit pairing code slots (3 + gap + 3)
    Repeater {
        model: [120, 156, 192, 236, 272, 308]
        delegate: Item {
            x: modelData - 13.5
            y: 60
            width: 37
            height: 36

            // Unfilled dash bar matching macOS 26 30pt hyphen (10x3.5pt centered)
            Rectangle {
                visible: index >= root.code.length
                x: 13.5
                y: 18.5
                width: 10
                height: 3.5
                color: root.textColor
            }

            Text {
                visible: index < root.code.length
                anchors.fill: parent
                text: index < root.code.length ? root.code.charAt(index) : ""
                font.family: Theme.uiFont
                font.pixelSize: 30
                color: root.textColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Cancel button (282.5,128 66x24, r: 6)
    Rectangle {
        x: 282.5
        y: 128
        width: 66
        height: 24
        radius: 6
        color: pairCancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: pairCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Verify button (360.5,128 59.5x24, r: 6, disabled until 6 digits entered)
    Rectangle {
        x: 360.5
        y: 128
        width: 59.5
        height: 24
        radius: 6
        color: root.code.length >= 6
            ? (pairVerifyMa.pressed ? root.btnPressed : root.btnFill)
            : root.btnDisFill

        Text {
            anchors.centerIn: parent
            text: "Verify"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.code.length >= 6 ? root.btnText : root.btnDisText
        }

        MouseArea {
            id: pairVerifyMa
            anchors.fill: parent
            enabled: root.code.length >= 6
            onClicked: root.verified(root.code)
        }
    }
}
