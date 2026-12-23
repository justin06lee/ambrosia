import QtQuick
import Ambrosia

// Freeform Print Options accessory pane (CRLMacPrintAccessoryViewController.nib, 545×255 pt).
// Measured against macOS 27.3 Freeform CRLMacPrintAccessoryViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 545
    implicitHeight: 255
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int contentMode: -1       // 0 = Print Board, 1 = Print Scenes
    property int deviceMode: -1        // 0 = Current Device, 1 = Capturing Device
    property bool backgroundColor: false
    property int scaleMode: -1         // 0 = Scale %, 1 = Scale to Fit
    property string scaleText: "100%"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color radioText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color switchOffTrack: dark ? "#393838" : "#e6e6e6"
    readonly property color switchOnTrack: Theme.accent.bg
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RadioOption: Item {
        id: opt
        property string label: ""
        property bool selected: false
        signal picked()

        x: 5
        width: 180
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: opt.selected ? root.radioCheckedFill : root.radioFill

            Rectangle {
                visible: opt.selected
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDot
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: opt.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: opt.picked()
        }
    }

    RadioOption {
        y: 5
        label: "Print Board"
        selected: root.contentMode === 0
        onPicked: root.contentMode = 0
    }

    RadioOption {
        y: 27
        label: "Print Scenes"
        selected: root.contentMode === 1
        onPicked: root.contentMode = 1
    }

    Rectangle {
        x: 0
        y: 50.5
        width: 516
        height: 1
        color: root.sepColor
    }

    RadioOption {
        y: 57
        label: "Current Device"
        selected: root.deviceMode === 0
        onPicked: root.deviceMode = 0
    }

    RadioOption {
        y: 79
        label: "Capturing Device"
        selected: root.deviceMode === 1
        onPicked: root.deviceMode = 1
    }

    Text {
        x: 26
        y: 103
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Each scene will be printed using the size and current orientation of this device."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.radioText
    }

    Rectangle {
        x: 0
        y: 124.5
        width: 516
        height: 1
        color: root.sepColor
    }

    Text {
        x: 5
        y: 160.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Background Color"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // macOS 26 pill toggle switch
    Rectangle {
        x: 481
        y: 158.5
        width: 44
        height: 21
        radius: 10.5
        color: root.backgroundColor ? root.switchOnTrack : root.switchOffTrack

        Rectangle {
            x: root.backgroundColor ? 16 : 2
            y: 2
            width: 26
            height: 17
            radius: 8.5
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.backgroundColor = !root.backgroundColor
        }
    }

    Rectangle {
        x: 5
        y: 200.5
        width: 520
        height: 1
        color: root.sepColor
    }

    RadioOption {
        y: 212
        width: 62
        label: "Scale:"
        selected: root.scaleMode === 0
        onPicked: root.scaleMode = 0
    }

    Rectangle {
        x: 71
        y: 207
        width: 54
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleText
            onTextChanged: root.scaleText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    RadioOption {
        y: 234
        label: "Scale to Fit"
        selected: root.scaleMode === 1
        onPicked: root.scaleMode = 1
    }
}
