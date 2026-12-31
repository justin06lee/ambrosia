import QtQuick
import Ambrosia

// Accessibility Shortcut Picker sheet (UAShortcutPickerWindowController-win-500x367, 500x367pt).
// Measured against macOS 27.3 UniversalAccess UAShortcutPickerWindowController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 500
    implicitHeight: 367
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool hostedInSheet: false
    property var shortcuts: []
    property int selectedIndex: -1

    function submit() {
        root.accepted(root.selectedIndex);
    }

    signal cancelled()
    signal accepted(int index)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: qsTr("Select a Shortcut to run:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.primaryText
    }

    ListView {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 44
        width: 460
        height: 259
        clip: true
        model: root.shortcuts
        delegate: Rectangle {
            objectName: "a11yShortcutRow_" + index
            width: ListView.view.width
            height: 28
            radius: 5
            color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
            Text {
                anchors.left: parent.left; anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                color: index === root.selectedIndex ? "#ffffff" : root.primaryText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedIndex = index
            }
        }
    }

    Rectangle {
        objectName: "a11yShortcutCancelBtn"
        anchors.left: parent.left; anchors.leftMargin: 336
        y: 323
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        objectName: "a11yShortcutOkBtn"
        anchors.left: parent.left; anchors.leftMargin: 414
        y: 323
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("OK")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.selectedIndex)
        }
    }
}
