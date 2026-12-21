import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Frame Limits -> 2x2 Logarithmic Range Editor
// (FrameLimits.nib, 385x83).
Item {
    id: root
    implicitWidth: 385
    implicitHeight: 83

    property bool dark: Theme.dark
    property string minExp0: ""
    property string minVal0: ""
    property string maxExp1: ""
    property string maxVal1: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#191919" : "#ffffff"
    readonly property color fieldBorder: dark ? "#2e2c2c" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component MatrixField: Rectangle {
        property string value: ""
        signal edited(string t)
        width: 148; height: 23; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: parent.value
            color: root.textPrimary
            font.family: Theme.fontUi
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: parent.edited(text)
        }
    }

    Text {
        x: 52; y: 17; width: 18.5; height: 16
        text: "10"
        color: root.textPrimary
        font.family: Theme.fontUi
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
    MatrixField { x: 69.5; y: 5; value: root.minExp0; onEdited: (t) => root.minExp0 = t }
    MatrixField { x: 230.5; y: 5; value: root.minVal0; onEdited: (t) => root.minVal0 = t }

    Text {
        x: 52; y: 59; width: 18.5; height: 16
        text: "10"
        color: root.textPrimary
        font.family: Theme.fontUi
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
    MatrixField { x: 69.5; y: 45; value: root.maxExp1; onEdited: (t) => root.maxExp1 = t }
    MatrixField { x: 230.5; y: 45; value: root.maxVal1; onEdited: (t) => root.maxVal1 = t }
}
