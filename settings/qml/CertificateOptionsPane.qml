import QtQuick
import Ambrosia

// Certificate Assistant Task Options pane (OptionsAvailable, 418x325).
// Pixel-matched against macOS 27.3 Certificate Assistant.app (OptionsAvailable.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int selectedOption: 0

    signal learnMoreClicked()

    readonly property var options: [
        "Create a certificate for yourself",
        "Create a Certificate Authority (CA)",
        "Use your CA to create a certificate for someone else",
        "Request a certificate from an existing CA",
        "Set the default CA",
        "View and evaluate certificates"
    ]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color radioText: dark ? "#dedddd" : "#272727"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 14
        y: 11
        width: 220
        text: "What would you like to do?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Repeater {
        model: root.options
        Item {
            required property int index
            required property string modelData
            x: 45
            y: 64 + index * 18
            width: 345
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedOption === index ? root.radioOnFill : root.radioOffFill

                Rectangle {
                    visible: root.selectedOption === index
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.radioText
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedOption = index
            }
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Learn More..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.learnMoreClicked() }
    }
}
