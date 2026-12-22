import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 146
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string groupNumber: "6"

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillBg: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color pillPressedBg: dark ? "#454444" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#d9d9d9" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 16
        width: 40
        height: 14
        text: "Group:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    // Green-LED numeric readout well (64, 16, 62, 14)
    Rectangle {
        x: 64
        y: 16
        width: 62
        height: 14
        color: "#515151"

        TextInput {
            anchors.fill: parent
            text: root.groupNumber
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: "#66d36d"
            clip: true
            onTextEdited: root.groupNumber = text
        }
    }

    // Mini recessed pill Cancel & OK buttons (44, 57/56, 37, 11 & 89, 57/56, 37, 11)
    Rectangle {
        x: 44
        y: root.dark ? 57 : 56
        width: 37
        height: 11
        radius: 5.5
        color: cancelMa.pressed ? root.pillPressedBg : root.pillBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 9
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 89
        y: root.dark ? 57 : 56
        width: 37
        height: 11
        radius: 5.5
        color: okMa.pressed ? root.pillPressedBg : root.pillBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 9
            color: root.controlText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
