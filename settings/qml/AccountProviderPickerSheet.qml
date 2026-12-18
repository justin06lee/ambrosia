// AccountProviderPickerSheet.qml — macOS 26 AccountsUI Setup Manager account provider picker sheet
// Nib: AccountsUI.framework/ACUISetupManagerViewController-view-420x206 (420x208)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 208
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string providerKind: ""
    property string selectedProvider: ""
    signal helpClicked()
    signal cancelClicked()
    signal continueClicked(string provider)

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color disabledBtnFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledBtnInk: Theme.dark ? "#5c5c5c" : "#afafaf"

    Text {
        x: 20; y: 20; width: 380; height: 17
        text: "Choose a " + root.providerKind + " account provider..."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Help (?) circle button
    Rectangle {
        x: 15; y: 164; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    // Cancel button
    Rectangle {
        x: 208; y: 164; width: 90; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    // Continue button (disabled until a provider is chosen)
    Rectangle {
        x: 310; y: 164; width: 90; height: 24; radius: 6
        color: root.selectedProvider !== "" ? root.btnFill : root.disabledBtnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.selectedProvider !== "" ? root.ctrlInk : root.disabledBtnInk
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.selectedProvider !== ""
            onClicked: root.continueClicked(root.selectedProvider)
        }
    }
}
