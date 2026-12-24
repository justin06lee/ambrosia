import QtQuick
import Ambrosia

// AppKit Document Version Conflict Resolution Sheet (AppKit.framework/NSDocumentConflictPanel.nib, 440x303).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 440
    implicitHeight: 303
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string headingText: "Modifications aren’t in sync. Choose which versions to keep."

    signal cancelClicked()
    signal keepSelectedClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color wellBorder: dk ? "#676767" : "#aaaaaa"
    readonly property color rowEven: dk ? "#2c2c2c" : "#f6f6f6"
    readonly property color rowOdd: dk ? "#363636" : "#f4f5f5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 404
        height: 16
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Bordered 54pt-row alternating conflict versions well (20, 56, 400x183)
    Rectangle {
        x: 20
        y: 56
        width: 400
        height: 183
        color: root.wellBorder

        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            Repeater {
                model: 4
                Rectangle {
                    x: 0
                    y: index * 54
                    width: parent.width
                    height: 54
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    // Cancel (215, 259, 79x24)
    Rectangle {
        x: 215
        y: 259
        width: 79
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Keep Selected (306, 259, 114x24)
    Rectangle {
        x: 306
        y: 259
        width: 114
        height: 24
        radius: 6
        color: keepMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Keep Selected"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: keepMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.keepSelectedClicked()
        }
    }
}
