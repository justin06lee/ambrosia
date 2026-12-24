import QtQuick
import QtQuick.Effects
import Ambrosia

// PDF print-password warning sheet, pixel-matched to macOS 27.3 Preview's
// PVPDFPasswordWarningSheetPrinting.nib (420×169 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    implicitWidth: 420
    implicitHeight: 169
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#0078fb" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fafafa" : "#060606"
    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open() { visible = true; }
    function dismiss() { visible = false; }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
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

        // OK primary button (316, 126, 84×24 pt, radius 7).
        Rectangle {
            x: 316
            y: 126
            width: 84
            height: 24
            radius: 7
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
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
