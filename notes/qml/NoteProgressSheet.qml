import QtQuick
import Ambrosia

// macOS 27.3 NotesUI.framework ICMProgressWindowController.nib (480x116):
// Notes operation progress sheet with heading, 440x8 progress bar, and Stop button.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 480
    implicitHeight: 116

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false

    property string statusText: matchNib ? "Do not localize" : qsTr("Updating locked notes\u2026")
    property real progress: 0.0

    signal stopClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.matchNib && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.stopClicked()
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color barRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        objectName: "noteProgressStatus"
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 20
        width: 440
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // 440x8 macOS 27.3 progress bar (x=20, y=50)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 50
        width: 440
        height: 8
        radius: 4
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.barTrack
            clip: true

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(3.5, Math.min(parent.width, parent.width * root.progress))
                radius: 3.5
                color: root.barFill
            }
        }
    }

    // Stop button (x=407.5, y=72, w=52.5, h=24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 407.5
        y: 72
        width: 52.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: qsTr("Stop")
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            objectName: "noteProgressStopBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stopClicked()
        }
    }

    FocusTrap {
        active: root.visible && !root.matchNib && !root.hostedInSheet
        target: root
    }
}
