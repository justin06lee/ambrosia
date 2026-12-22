// AccountContactActionRow.qml — macOS 27.3 Apple Account Recovery/Legacy Contact table row
// Nib: AOSUI.framework/AOSUIAccountContactsTableRow.nib (442x38)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 442
    implicitHeight: 38
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string contactName: matchNib ? "<DNL>" : "Alex Rivera"
    property string contactStatus: matchNib ? "<DNL>" : "Recovery Contact"
    property string actionTitle: matchNib ? "<DNL>" : "Details"

    signal actionClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 46; y: 2; width: 307.5
        elide: Text.ElideRight
        text: root.contactName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 46; y: 22; width: 307.5
        elide: Text.ElideRight
        text: root.contactStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Rectangle {
        x: 363.5; y: 7; width: 66.5; height: 24; radius: 6
        color: actMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.actionTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: actMa
            anchors.fill: parent
            onClicked: root.actionClicked()
        }
    }
}
