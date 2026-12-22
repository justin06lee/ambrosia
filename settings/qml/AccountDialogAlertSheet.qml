import QtQuick
import Ambrosia

// Account web dialog alert sheet (macOS 27.3 MMJSDialog, 485x131).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: root.matchNib ? "Label" : "Account Notice"
    property string bodyText: root.matchNib ? "Label" : "Continue to update your account settings."
    property string secondaryButtonText: root.matchNib ? "Button" : "Cancel"
    property string primaryButtonText: root.matchNib ? "Button" : "OK"

    signal secondaryClicked()
    signal primaryClicked()

    implicitWidth: 485
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 64x64 icon slot (empty in nib default)
    Item {
        x: 20
        y: 20
        width: 64
        height: 64
    }

    Text {
        x: 92
        y: 20
        width: 373
        text: root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 92
        y: 45
        width: 373
        text: root.bodyText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 313
        y: 87
        width: 70
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: root.secondaryButtonText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.secondaryClicked()
        }
    }

    Rectangle {
        x: 395
        y: 87
        width: 70
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: root.primaryButtonText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.primaryClicked()
        }
    }
}
