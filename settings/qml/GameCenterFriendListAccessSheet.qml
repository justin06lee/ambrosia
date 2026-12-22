// GameCenterFriendListAccessSheet.qml — macOS 27.3 Game Center Friend List Access details sheet
// Nib: GameCenterAccountsUIPlugin.bundle/GameCenterAccountFriendListAccessDetailViewController.nib (550x631)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 550
    implicitHeight: 631
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "Do not localize" : "Choose which games can access your Game Center friends list:"
    property var games: []

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblStripe: dark ? "#292929" : "#f4f5f5"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"

    color: bgColor

    Text {
        x: 18; y: 20; width: 514
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bordered 51pt-row alternating zebra list well (x=20..530, y=52..571)
    Rectangle {
        x: 20; y: 52; width: 510; height: 519
        color: root.tblFill
        border.width: 1
        border.color: root.tblBorder

        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            Repeater {
                model: 6
                Rectangle {
                    x: 0
                    y: 51 + index * 102
                    width: parent.width
                    height: 51
                    color: root.tblStripe
                }
            }

            ListView {
                anchors.fill: parent
                model: root.games
                delegate: Item {
                    width: ListView.view.width
                    height: 51
                    Text {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: root.labelColor
                    }
                }
            }
        }
    }

    Rectangle {
        x: 474; y: 587; width: 56; height: 24; radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
