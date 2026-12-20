import QtQuick
import Ambrosia

// PDF Encryption & Permissions editor, pixel-matched to macOS 27.3
// PDFKit.framework PDFEncryptionOptionsEditor.nib (339×471 pt).
Rectangle {
    id: root

    implicitWidth: 339
    implicitHeight: 471
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool requireOpenPassword: false
    property string openPassword: ""
    property string openVerify: ""
    property bool allowPrinting: false
    property bool allowCopying: false
    property bool allowPageChanges: false
    property bool allowAnnotations: false
    property bool allowFormFields: false
    property string ownerPassword: ""
    property string ownerVerify: ""
    property bool canApply: false

    signal resetClicked()
    signal cancelClicked()
    signal applyClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color cbOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbMark: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#767575" : "#b8b8b8"

    // Require Password To Open Document (20,4 299×16)
    Item {
        x: 20; y: 4; width: 299; height: 16
        Rectangle { x: 0; y: 0; width: 16; height: 16; radius: 4.5; color: root.requireOpenPassword ? root.cbOn : root.cbOff }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Require Password To Open Document"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.requireOpenPassword = !root.requireOpenPassword }
    }

    // Open Password / Verify fields
    Text { x: 18; y: 32; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 27; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }
    Text { x: 41; y: 64; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 59; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }

    // Separator 1 (12,106.5 315×1)
    Rectangle { x: 12; y: 106.5; width: 315; height: 1; color: root.sepColor }

    // Permissions section
    Text { x: 18; y: 120; width: 120; height: 16; text: "Permissions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 18; y: 144; width: 303; height: 32
        text: "Allow the following changes to be made without entering the owner password."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap
    }

    Repeater {
        model: [
            { y: 184, label: "Printing" },
            { y: 206, label: "Copying Text or Graphics" },
            { y: 228, label: "Inserting, Deleting, or Rotating Pages" },
            { y: 250, label: "Adding Annotations or Signatures" },
            { y: 272, label: "Filling Existing Form Fields" }
        ]
        Item {
            x: 20; y: modelData.y; width: 299; height: 16
            Rectangle { x: 0; y: 0; width: 16; height: 16; radius: 4.5; color: root.cbOff }
            Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        }
    }

    // Separator 2 (12,299.5 315×1)
    Rectangle { x: 12; y: 299.5; width: 315; height: 1; color: root.sepColor }

    // Owner Password section
    Text { x: 18; y: 313; width: 140; height: 16; text: "Owner Password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 18; y: 345; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 340; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }
    Text { x: 41; y: 377; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 372; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }

    // Bottom buttons: Reset (111.5,427 58.5×24), Cancel (182,427 66×24), Apply (260,427 59×24)
    Rectangle {
        x: 111.5; y: 427; width: 58.5; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Reset"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetClicked() }
    }
    Rectangle {
        x: 182; y: 427; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 260; y: 427; width: 59; height: 24; radius: 7
        color: root.canApply ? root.btnFill : root.disFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.canApply ? root.bodyInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canApply; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
