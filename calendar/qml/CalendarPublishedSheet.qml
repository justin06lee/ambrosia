import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar Published confirmation sheet, pixel-matched to macOS 26 Calendar's
// PubSuccess.nib (460×174 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    property string headingText: "Your Calendar 'Home' has been published successfully, and can be subscribed at URL:"
    property string subscribeUrl: "not available"

    signal visitRequested(string url)
    signal mailRequested(string url)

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

    function open(calName, url) {
        headingText = "Your Calendar '" + (calName || "Calendar") + "' has been published successfully, and can be subscribed at URL:";
        subscribeUrl = url || "not available";
        visible = true;
    }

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
        width: 460
        height: 174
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

        // Heading (20, 36, 420×32 pt, 13pt Bold).
        Text {
            x: 20
            y: 36
            width: 420
            text: sheet.headingText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
        }

        // URL subtitle (20, 76, 420×14 pt, 11pt Regular).
        Text {
            x: 20
            y: 76
            width: 420
            height: 14
            text: sheet.subscribeUrl
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideMiddle
        }

        // Visit Page button (176, 130, 84.5×24 pt, radius 6).
        Rectangle {
            x: 176
            y: 130
            width: 84.5
            height: 24
            radius: 6
            color: visitArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Visit Page"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
            }
            MouseArea {
                id: visitArea
                anchors.fill: parent
                onClicked: { sheet.visitRequested(sheet.subscribeUrl); sheet.dismiss(); }
            }
        }

        // Send Mail button (272.5, 130, 83.5×24 pt, radius 6).
        Rectangle {
            x: 272.5
            y: 130
            width: 83.5
            height: 24
            radius: 6
            color: mailArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Send Mail"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
            }
            MouseArea {
                id: mailArea
                anchors.fill: parent
                onClicked: { sheet.mailRequested(sheet.subscribeUrl); sheet.dismiss(); }
            }
        }

        // OK primary button (368, 130, 72×24 pt, radius 6).
        Rectangle {
            x: 368
            y: 130
            width: 72
            height: 24
            radius: 6
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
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
