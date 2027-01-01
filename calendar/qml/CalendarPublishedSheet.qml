import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar Published confirmation sheet, pixel-matched to macOS 27.3 Calendar's
// PubSuccess.nib (460×174 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    implicitWidth: 460
    implicitHeight: 174
    width: implicitWidth
    height: implicitHeight

    property string headingText: matchNib ? "Your Calendar 'zulunk' has been published successfully, and can be subscribed at URL : DO NOT LOCALIZE" : "Your Calendar 'Home' has been published successfully, and can be subscribed at URL:"
    property string subscribeUrl: "not available"

    signal visitRequested(string url)
    signal mailRequested(string url)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        width: 460
        height: 174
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

        // Heading (20, 36.5, 420×32 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 36.5
            width: 420
            text: sheet.headingText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
        }

        // URL subtitle (20, 76, 420×14 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 76
            width: 420
            height: 14
            text: sheet.subscribeUrl
            textFormat: Text.PlainText
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideMiddle
        }

        // Visit Page button (176, 130, 84.5×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 176
            y: 130
            width: 84.5
            height: 24
            radius: 7
            color: visitArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Visit Page")
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.btnInk
            }
            MouseArea {
                id: visitArea
                anchors.fill: parent
                onClicked: { sheet.visitRequested(sheet.subscribeUrl); sheet.dismiss(); }
            }
        }

        // Send Mail button (272.5, 130, 83.5×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 272.5
            y: 130
            width: 83.5
            height: 24
            radius: 7
            color: mailArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Send Mail")
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.btnInk
            }
            MouseArea {
                id: mailArea
                anchors.fill: parent
                onClicked: { sheet.mailRequested(sheet.subscribeUrl); sheet.dismiss(); }
            }
        }

        // OK primary button (368, 130, 72×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 368
            y: 130
            width: 72
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.primaryInk
            }
            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
