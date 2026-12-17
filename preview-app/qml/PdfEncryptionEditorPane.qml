import QtQuick
import Ambrosia

// PDF Encryption & Permissions editor, pixel-matched to macOS 26
// PDFKit.framework PDFEncryptionOptionsEditor.nib (339×471 pt).
Rectangle {
    id: root

    implicitWidth: 339
    implicitHeight: 471
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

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

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color cbOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbMark: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#5f5f5f" : "#a3a3a3"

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

    // Separator 1 (20,106.5 299×1)
    Rectangle { x: 20; y: 106.5; width: 299; height: 1; color: root.sepColor }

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

    // Separator 2 (20,299.5 299×1)
    Rectangle { x: 20; y: 299.5; width: 299; height: 1; color: root.sepColor }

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
        x: 111.5; y: 427; width: 58.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Reset"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetClicked() }
    }
    Rectangle {
        x: 182; y: 427; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 260; y: 427; width: 59; height: 24; radius: 6
        color: root.canApply ? root.btnFill : root.disFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.canApply ? root.bodyInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canApply; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
