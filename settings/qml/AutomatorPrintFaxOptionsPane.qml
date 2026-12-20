// macOS 27.3 Golden Gate Automator Print Keynote Presentation pane — pixel-matched to
// Print Keynote Presentation main.nib (300x165) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 165
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string copies: "1"
    property bool collated: false
    property int pageMode: 0 // 0 = All, 1 = From..to
    property string pageFrom: "1"
    property string pageTo: "1"
    property var pagesPerSheetOptions: ["1", "2", "4", "6", "9", "16"]
    property int pagesPerSheetIndex: 0
    property bool faxEnabled: false
    property string faxNumber: ""
    property var printers: ["Default Printer", "Save as PDF"]
    property int printerIndex: 0

    onDkChanged: {
        ppsChv.requestPaint()
        prnChv.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Copies row
    Text { x: 4; width: 93.5; y: 14; horizontalAlignment: Text.AlignRight; text: "Copies:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Rectangle {
        x: 106.5; y: 9; width: 43; height: 24; radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.copies
            color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
            onTextEdited: root.copies = text
        }
    }
    Item {
        x: 156.5; y: 14; width: 85; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.collated ? (root.dk ? "#4c4b4b" : "#e2e2e2") : (root.dk ? "#403f3f" : "#ebebeb")
        }
        Text { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "Collated"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; onClicked: root.collated = !root.collated }
    }

    // Pages row
    Text { x: 4; width: 93.5; y: 40; horizontalAlignment: Text.AlignRight; text: "Pages:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Item {
        x: 105.5; y: 40; width: 55; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.pageMode === 0 ? (root.dk ? "#4c4b4b" : "#e2e2e2") : (root.dk ? "#403f3f" : "#ebebeb")
            Rectangle { visible: root.pageMode === 0; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.dk ? "#e5e5e5" : "#262626" }
        }
        Text { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "All"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; onClicked: root.pageMode = 0 }
    }
    Item {
        x: 105.5; y: 56; width: 58; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.pageMode === 1 ? (root.dk ? "#4c4b4b" : "#e2e2e2") : (root.dk ? "#403f3f" : "#ebebeb")
            Rectangle { visible: root.pageMode === 1; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.dk ? "#e5e5e5" : "#262626" }
        }
        Text { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "From:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; onClicked: root.pageMode = 1 }
    }
    Rectangle {
        x: 166.5; y: 47; width: 43; height: 24; radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.pageFrom
            color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
            onTextEdited: root.pageFrom = text
        }
    }
    Text { x: 217; y: 52.5; text: "to:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Rectangle {
        x: 237.5; y: 47; width: 43; height: 24; radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.pageTo
            color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
            onTextEdited: root.pageTo = text
        }
    }

    // Pages per Sheet row
    Text { x: 4; width: 93.5; y: 81; horizontalAlignment: Text.AlignRight; text: "Pages per Sheet:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Rectangle {
        x: 107.5; y: 78; width: 66; height: 20; radius: 5
        color: ppsArea.pressed ? (root.dk ? "#474646" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef")
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.pagesPerSheetOptions[root.pagesPerSheetIndex]; color: root.dk ? "#e5e5e5" : "#303030"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        Canvas {
            id: ppsChv; x: parent.width - 17; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 4.4); ctx.lineTo(5.6, 1.8); ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6); ctx.lineTo(5.6, 10.2); ctx.lineTo(8.2, 7.6); ctx.stroke()
            }
        }
        MouseArea { id: ppsArea; anchors.fill: parent; onClicked: root.pagesPerSheetIndex = (root.pagesPerSheetIndex + 1) % root.pagesPerSheetOptions.length }
    }

    // Fax row
    Text { x: 4; width: 93.5; y: 109; horizontalAlignment: Text.AlignRight; text: "Fax:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Rectangle {
        x: 107.5; y: 109; width: 14; height: 14; radius: 4
        color: root.faxEnabled ? (root.dk ? "#4c4b4b" : "#e2e2e2") : (root.dk ? "#403f3f" : "#ebebeb")
        MouseArea { anchors.fill: parent; onClicked: root.faxEnabled = !root.faxEnabled }
    }
    Rectangle {
        x: 127.5; y: 104; width: 134; height: 24; radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            id: faxInput; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; text: root.faxNumber
            color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
            onTextEdited: root.faxNumber = text
        }
    }

    // Printer row
    Text { x: 4; width: 93.5; y: 139; horizontalAlignment: Text.AlignRight; text: "Printer:"; color: root.dk ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering }
    Rectangle {
        x: 107.5; y: 136; width: 161; height: 20; radius: 5
        color: prnArea.pressed ? (root.dk ? "#474646" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef")
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.printers[root.printerIndex]; color: root.dk ? "#e5e5e5" : "#303030"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        Canvas {
            id: prnChv; x: parent.width - 17; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 4.4); ctx.lineTo(5.6, 1.8); ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6); ctx.lineTo(5.6, 10.2); ctx.lineTo(8.2, 7.6); ctx.stroke()
            }
        }
        MouseArea { id: prnArea; anchors.fill: parent; onClicked: root.printerIndex = (root.printerIndex + 1) % root.printers.length }
    }
}
