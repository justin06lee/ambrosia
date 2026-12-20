// AppDataAccessPrivacySheet — Application data access permission sheet (macOS 27.3 Golden Gate UINSSystemPreferencesServiceViewController-view-659x283).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 659
    implicitHeight: 283
    width: 659
    height: 283
    color: dark ? "#242222" : "#ffffff"

    property string headerText: "This application has requested access to your data. You can update your prefrences in System Settings."
    property string cardMessage: "Allow this application to access your data in System Settings."

    signal openSystemSettings()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#414040" : "#eaeaea"
    readonly property color listInnerBorder: dark ? "#3f3e3e" : "#ededed"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color cardButtonFill: dark ? "#424141" : "#e9e9e9"
    readonly property color cardButtonInk: dark ? "#e5e5e5" : "#303030"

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
        border.width: 0.5
        border.color: root.listBorder

        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1
            color: "transparent"
            border.width: 0.5
            border.color: root.listInnerBorder
        }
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
