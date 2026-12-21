// VoiceOverTrainingShell.qml — macOS 27.3 VoiceOver Quick Start training shell
// Nib: VOTraining.bundle/VOTraining.nib (800x592)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 800
    implicitHeight: 592
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string stepHint: ""
    signal skipClicked()
    signal goBackClicked()
    signal continueClicked()
    signal startPracticeClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    ActionBtn {
        x: 20; y: 523; width: 50.5
        label: "Skip"
        onClicked: root.skipClicked()
    }

    ActionBtn {
        x: 315.5; y: 523; width: 78.5
        label: "Go Back"
        onClicked: root.goBackClicked()
    }

    ActionBtn {
        x: 406; y: 523; width: 78.5
        label: "Continue"
        onClicked: root.continueClicked()
    }

    ActionBtn {
        x: 673; y: 523; width: 107
        label: "Start Practice"
        onClicked: root.startPracticeClicked()
    }

    Text {
        visible: root.stepHint.length > 0
        x: 18; y: 556; width: 764; height: 16
        text: root.stepHint
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
