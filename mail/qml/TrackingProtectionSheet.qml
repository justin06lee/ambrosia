import QtQuick
import QtQuick.Effects
import Ambrosia

// Mail Privacy / Tracking Protection Information sheet, pixel-matched to
// macOS 27.3 Mail's MailTrackingProtectionInformationViewController.nib (480×273 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 480
    implicitHeight: 273
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string infoText: "Mail Privacy Protection helps protect your privacy by preventing email senders from learning information about your Mail activity.\n\nWhen you receive an email, Mail hides your IP address so senders can't link it to your other online activity or determine your location, and prevents senders from seeing if and when you've opened their email."

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#424242" : "#eaeaea"
    readonly property color labelInk: dark ? "#fafafa" : "#0f0f0f"
    readonly property color okBg: activeControls ? "#017aff" : (dark ? "#343434" : "#eeeeee")
    readonly property color okInk: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#303030")

    function open() {
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    anchors.fill: parent
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 273
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // Scrollable top text region (480×220 pt)
        Flickable {
            anchors.left: parent.left
            anchors.right: parent.right
            y: 0
            height: 220
            contentWidth: width
            contentHeight: infoBody.implicitHeight + 32
            clip: true

            Text {
                id: infoBody
                visible: !sheet.matchNib
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 16
                width: 440
                text: sheet.infoText
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                lineHeight: 18
                lineHeightMode: Text.FixedHeight
                wrapMode: Text.WordWrap
            }
        }

        // 1pt separator (y=219.5)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: 219.5
            height: 1
            color: sheet.sepColor
        }

        // Pill OK button (x=421.5, y=233, w=46.5, h=28, radius=14)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 421.5
            y: 233
            width: 46.5
            height: 28
            radius: 14
            color: okArea.pressed ? (sheet.activeControls ? "#0064d2" : (sheet.dark ? "#444343" : "#dcdcdc")) : sheet.okBg

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.okInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
