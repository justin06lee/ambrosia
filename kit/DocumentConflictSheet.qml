import QtQuick
import Ambrosia

// Shared macOS Document Conflict Resolution sheet, pixel-matched to macOS 27.3
// AppKit.framework NSDocumentConflictPanel.nib (440×303 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 440
    implicitHeight: 303
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "Modifications aren’t in sync. Choose which versions to keep."
    property var versions: []

    signal cancelClicked()
    signal keepSelectedClicked()

    readonly property color titleInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBorder: dark ? "#707070" : "#b3b3b3"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 18; y: 20; width: 404; height: 16
        text: root.promptText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 56; width: 400; height: 183
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.versions
            delegate: Rectangle {
                width: ListView.view.width
                height: 36
                color: index % 2 === 0 ? root.boxFill : (root.dark ? "#262626" : "#eeeeee")
                Text {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.label || "")
                    color: root.titleInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Rectangle {
        x: 215; y: 259; width: 79; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 306; y: 259; width: 114; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Keep Selected"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.keepSelectedClicked() }
    }
}
