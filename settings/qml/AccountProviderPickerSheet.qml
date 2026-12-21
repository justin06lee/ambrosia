// AccountProviderPickerSheet.qml — macOS 27.3 AccountsUI Setup Manager account provider picker sheet
// Nib: AccountsUI.framework/ACUISetupManagerViewController-view-420x208 (420x208)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 208
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string providerKind: ""
    property string selectedProvider: ""
    signal helpClicked()
    signal cancelClicked()
    signal continueClicked(string provider)

    readonly property color labelInk: root.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color disabledBtnFill: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledBtnInk: root.dark ? "#6f6e6e" : "#9a9a9a"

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
        x: 208; y: 164; width: 90; height: 24; radius: 7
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
        x: 310; y: 164; width: 90; height: 24; radius: 7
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
