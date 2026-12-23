// Reminders Populate Form Sheet (macOS 27.3 TTRMDebugPopulateWindowController-win-317x241)
// 317x241 pt Accounts / Lists / Reminders count form with computed Total, OK and Cancel buttons.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 317
    implicitHeight: 241
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string accountsText: "2"
    property string listsText: "5"
    property string remindersText: "6"
    readonly property int computedTotal: {
        var a = parseInt(accountsText, 10) || 0
        var l = parseInt(listsText, 10) || 0
        var r = parseInt(remindersText, 10) || 0
        return a * l * r
    }

    signal okClicked()
    signal cancelClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnColor: dark ? "#353333" : "#ebebeb"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFg: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFg: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Row 1: Accounts
    Text {
        x: 20; y: 20.5
        text: "Accounts"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 103.5; y: 15; width: 62; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 7.5; width: parent.width - 15
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.accountsText
            color: root.fieldFg
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.accountsText = text
        }
    }

    // Row 2: Lists
    Text {
        x: 20; y: 64.5
        text: "Lists"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 103.5; y: 59; width: 62; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 7.5; width: parent.width - 15
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.listsText
            color: root.fieldFg
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.listsText = text
        }
    }

    // Row 3: Reminders
    Text {
        x: 20; y: 108.5
        text: "Reminders"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 103.5; y: 103; width: 62; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 7.5; width: parent.width - 15
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.remindersText
            color: root.fieldFg
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.remindersText = text
        }
    }

    // Row 4: Total
    Text {
        x: 20; y: 148.5
        text: "Total"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 104.5; y: 148.5
        text: String(root.computedTotal)
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // OK button (x=40, y=197, w=42.5, h=24, r=5)
    Rectangle {
        x: 40; y: 197; width: 42.5; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.btnFg
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }

    // Cancel button (x=211, y=197, w=66, h=24, r=5)
    Rectangle {
        x: 211; y: 197; width: 66; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnFg
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }
}
