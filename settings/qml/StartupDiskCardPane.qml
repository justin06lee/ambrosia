// StartupDiskCardPane.qml — macOS 27.3 Startup Disk main grouped card pane
// Nib: StartupDisk.appex/SDMainView.nib (560x313)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 560
    implicitHeight: 313
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headerText: matchNib ? "<<DNL>>" : "Select the system you want to use to start up your computer:"
    property string footerNote: matchNib ? "<<DNL>>" : "You have selected Ambrosia on the disk \"Ambrosia HD\"."
    property string secondaryActionText: matchNib ? "<<DNL>>" : "Target Disk Mode\u2026"

    signal secondaryActionRequested()
    signal restartRequested()
    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardRule: dark ? "#454343" : "#dedede"
    readonly property color cardBtnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardBtnPressed: dark ? "#4c4b4b" : "#d8d8d8"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryLabelColor: dark ? "#dad9d9" : "#515151"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color helpFill: dark ? "#353333" : "#ebebeb"
    readonly property color helpGlyph: dark ? "#e0e0e0" : "#242424"

    color: bgColor

    // Grouped card (NSBox)
    Rectangle {
        x: 20; y: 20; width: 520; height: 229; radius: 10
        color: root.cardFill

        Text {
            x: 8; y: 12; width: 496
            text: root.headerText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }

        Rectangle {
            x: 10; y: 39.5; width: 500; height: 1
            color: root.cardRule
        }

        Rectangle {
            x: 10; y: 184.5; width: 500; height: 1
            color: root.cardRule
        }

        Text {
            x: 8; y: 200; width: 322.5
            text: root.footerNote
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.secondaryLabelColor
        }

        Rectangle {
            x: 336.5; y: 195; width: 83; height: 24; radius: 6
            color: secMa.pressed ? root.cardBtnPressed : root.cardBtnFill
            Text {
                anchors.centerIn: parent
                text: root.secondaryActionText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.controlTextColor
            }
            MouseArea {
                id: secMa
                anchors.fill: parent
                onClicked: root.secondaryActionRequested()
            }
        }

        Rectangle {
            x: 431.5; y: 195; width: 78.5; height: 24; radius: 6
            color: restMa.pressed ? root.cardBtnPressed : root.cardBtnFill
            Text {
                anchors.centerIn: parent
                text: "Restart\u2026"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.controlTextColor
            }
            MouseArea {
                id: restMa
                anchors.fill: parent
                onClicked: root.restartRequested()
            }
        }
    }

    // Circular ? help button
    Rectangle {
        x: 516; y: 269; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.cardBtnPressed : root.helpFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.helpGlyph
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
