// DiskImageFormatOptionsPane.qml — Disk Utility disk image format and encryption accessory pane
// Nib: Disk Utility.app/SUImageSheetController-view-370x64 (370x64)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 370
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedFormat: ""
    property string selectedEncryption: ""

    signal formatClicked()
    signal encryptionClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 6; y: 10; width: 92; height: 14
        horizontalAlignment: Text.AlignRight
        text: "Format:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
    Item {
        x: 106; y: 7; width: 256; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.popupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFormat
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlText
        }
        Canvas {
            id: suFmtChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { suFmtChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.formatClicked() }
    }

    Text {
        x: 6; y: 38; width: 92; height: 14
        horizontalAlignment: Text.AlignRight
        text: "Encryption:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
    Item {
        x: 106; y: 35; width: 256; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.popupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.selectedEncryption
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlText
        }
        Canvas {
            id: suEncChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { suEncChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.encryptionClicked() }
    }
}
