import QtQuick
import Ambrosia

// Certificate Assistant CSR Drop Zone pane (DragCSR-view-418x325, 418x325pt).
// Measured against macOS 27.3 Certificate Assistant DragCSR in Dark and Light modes.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    signal learnMoreRequested()
    signal csrDropped(string path)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color secondaryText: dark ? "#9e9e9e" : "#777777"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#434141" : "#dbdbdb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11
        width: 386
        text: "Please specify a Certificate Signing Request (CSR) used to\ngenerate a certificate."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Text {
        x: 16
        y: 66
        width: 386
        text: "The CSR is created when someone requests a certificate from a CA.\nWhen someone uses this assistant to request a certificate, the CSR is\nsent to you via email."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 16
        y: 123
        width: 384
        height: 140
        radius: 10
        color: root.cardFill

        Text {
            x: 18
            y: 41
            width: 348
            height: 16
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "Drag the CSR here."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: root.primaryText
        }

        Text {
            x: 18
            y: 82
            width: 348
            height: 14
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "You can also drag the CSR onto this assistant’s application icon."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.secondaryText
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: learnMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Learn More..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: learnMa
            anchors.fill: parent
            onClicked: root.learnMoreRequested()
        }
    }
}
