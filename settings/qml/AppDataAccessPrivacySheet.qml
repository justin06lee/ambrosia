// AppDataAccessPrivacySheet — Application data access permission sheet (macOS 26 UINSSystemPreferencesServiceViewController-view-586x283).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 659
    implicitHeight: 283
    width: 659
    height: 283
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string headerText: "This application has requested access to your data. You can update your prefrences in System Settings."
    property string cardMessage: "Allow this application to access your data in System Settings."

    signal openSystemSettings()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color listFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: Theme.dark ? "#353535" : "#dddddd"
    readonly property color cardFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color cardButtonFill: Theme.dark ? "#363636" : "#dcdcdc"
    readonly property color cardButtonInk: Theme.dark ? "#e0e0e0" : "#222222"

    // 2-line prompt header
    Text {
        x: 20
        y: 20
        width: 540
        text: root.headerText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Left bordered app/service list well
    Rectangle {
        x: 20
        y: 63
        width: 200
        height: 200
        color: root.listFill
        border.width: 1
        border.color: root.listBorder
    }

    // Right rounded guidance card
    Rectangle {
        x: 228
        y: 63
        width: 411
        height: 200
        radius: 10
        color: root.cardFill

        Text {
            x: 20
            y: 20
            width: 371
            height: 16
            text: root.cardMessage
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 20
            y: 156
            width: 169.5
            height: 24
            radius: 6
            color: root.cardButtonFill

            Text {
                anchors.centerIn: parent
                text: "Open System Settings…"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.cardButtonInk
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.openSystemSettings()
            }
        }
    }
}
