import QtQuick
import Ambrosia

// Bluetooth Passkey Entry sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PasskeyPanel.nib (442×215 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"
    property bool hostedInSheet: false
    property string passkey: ""
    property string deviceName: ""

    function focusInput() {
        passkeyInput.forceActiveFocus();
        passkeyInput.selectAll();
    }
    function submit() {
        root.continueClicked(root.passkey);
    }

    signal cancelClicked()
    signal continueClicked(string key)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelClicked()
    }

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        anchors.left: parent.left; anchors.leftMargin: 18; y: 20; width: 406; height: 64
        text: qsTr("The remote device requires a passkey in order to establish a secure connection. Please provide the passkey below and click Continue to complete the connection. Otherwise, click Cancel to reject the connection.")
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 116.5; y: 96; width: 57.5; height: 16
        text: qsTr("Passkey:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 179; y: 91; width: 146; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 1; y: 1; width: 144; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                id: passkeyInput
                objectName: "btPasskeyInput"
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: root.passkey; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                onTextEdited: root.passkey = text
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (!root.hostedInSheet) { root.submit(); event.accepted = true; } }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (!root.hostedInSheet) { root.submit(); event.accepted = true; } }
            }
        }
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 18; y: 124; width: 406; height: 28
        text: qsTr("If you're not sure what passkey to use, see the documentation that came with the device.")
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 238; y: 172; width: 86; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: qsTr("Cancel"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 336; y: 172; width: 86; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: qsTr("Continue"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked(root.passkey) }
    }
}
