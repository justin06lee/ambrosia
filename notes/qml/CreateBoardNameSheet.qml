import QtQuick
import Ambrosia 1.0

// Freeform Sharing Extension new board name prompt matched to macOS 27.3
// FreeformSharingExtension.appex/CRLSEMacCreateBoardController.nib (350x145).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "New Board"
    property string boardName: ""
    property string errorText: ""

    signal cancelled()
    signal accepted(string name)

    implicitWidth: 350
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 16
        y: 16
        width: 318
        height: 19
        text: root.matchNib ? "DO NOT LOCALIZE" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 15 })
    }

    Rectangle {
        x: 15
        y: 46
        width: 320
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.boardName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.boardName = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Text {
        visible: !root.matchNib && root.errorText.length > 0
        x: 16
        y: 77
        width: 318
        height: 14
        text: root.errorText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: dark ? "#ff453a" : "#ff3b30"
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Rectangle {
        x: 166
        y: 105
        width: 80
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 254
        y: 105
        width: 80
        height: 24
        radius: 6
        color: doneMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.boardName)
        }
    }
}
