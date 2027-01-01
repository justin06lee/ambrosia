import QtQuick
import Ambrosia

// Mail mailing-list Unsubscribe suggestion popover, pixel-matched to macOS 27.3
// Mail's MFListUnsubscribeSuggestionPopoverViewController.nib (308×88 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 308
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string messageText: "This message is from a mailing list."
    property string ignoreLabel: "Ignore"
    property string unsubscribeLabel: "Unsubscribe"

    signal ignored()
    signal unsubscribed()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: root.dark ? "#e5e5e5" : "#262626"

    Text {
        anchors.left: parent.left; anchors.leftMargin: 12; y: 12; width: 284; height: 17
        text: root.messageText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Ignore button (x=129, y=56, w=62.5, h=24, r=7)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 129; y: 56; width: 62.5; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.ignoreLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "unsubscribeIgnoreBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignored()
        }
    }

    // Unsubscribe button (x=199.5, y=56, w=100.5, h=24, r=7)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 199.5; y: 56; width: 100.5; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.unsubscribeLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "unsubscribeActionBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unsubscribed()
        }
    }
}
