import QtQuick
import Ambrosia

// Print Panel Vendor Printer Options sheet (PMVendorPrinterOptionsWindow, 580x205pt).
// Measured against macOS 27.3 PrintingPrivate PMVendorPrinterOptionsWindow in Dark and Light modes.
Item {
    id: root
    implicitWidth: 580
    implicitHeight: 205
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal helpRequested()
    signal cancelRequested()
    signal okRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#434141" : "#dcdcdc"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Vendor options container well (20, 11, 540x130)
    Rectangle {
        x: 20
        y: 11
        width: 540
        height: 130
        color: root.wellFill
    }

    // Circular Help button (20, 161, 24x24, r=12)
    Rectangle {
        x: 20
        y: 161
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    Rectangle {
        x: 408
        y: 161
        width: 70
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 490
        y: 161
        width: 70
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okRequested()
        }
    }
}
