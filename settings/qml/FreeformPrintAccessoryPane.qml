import QtQuick
import Ambrosia

// Freeform Print Options accessory pane (CRLMacPrintAccessoryViewController-view-545x255, 545x255pt).
// Measured against macOS 26 Freeform CRLMacPrintAccessoryViewController in Dark and Light modes.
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

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color radioText: dark ? "#dddddd" : "#262626"
    readonly property color radioFill: dark ? "#343434" : "#dedede"
    readonly property color radioCheckedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDot: dark ? "#e1e1e1" : "#202020"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color switchOffTrack: dark ? "#343434" : "#dedede"
    readonly property color switchOnTrack: Theme.accent
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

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
