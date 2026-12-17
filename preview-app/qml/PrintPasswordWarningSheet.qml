import QtQuick
import QtQuick.Effects
import Ambrosia

// PDF print-password warning sheet, pixel-matched to macOS 26 Preview's
// PVPDFPasswordWarningSheetPrinting.nib (420×169 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open() { visible = true; }
    function dismiss() { visible = false; }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 420
        height: 169
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading (101, 20, 290×48 pt, 13pt Bold).
        Text {
            x: 101
            y: 20
            width: 290
            text: "Without the proper passwords, you do not have permission to print some of these documents."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
        }

        // Body (101, 76, 276×42 pt, 11pt Regular).
        Text {
            x: 101
            y: 76
            width: 276
            text: "In order to unlock printing of the locked documents, enter the passwords in the Inspector. Then try printing again."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // OK primary button (316, 126, 84×24 pt, radius 6).
        Rectangle {
            x: 316
            y: 126
            width: 84
            height: 24
            radius: 6
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onReturnPressed: sheet.dismiss()
    Keys.onEscapePressed: sheet.dismiss()
}
