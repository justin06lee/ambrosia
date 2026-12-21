// ProblemReportFilerSheet — Diagnostic problem report filing sheet (macOS 27.3 RadarFilerSheet-win-509x240).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 509
    implicitHeight: 240
    width: 509
    height: 240
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string emailAddress: ""
    property string comments: ""

    signal cancelled()
    signal submitReport(string email, string comments)

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: root.dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color textAreaFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color textAreaBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color buttonFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color buttonInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property int remainingChars: Math.max(0, 20 - root.comments.length)

    Text {
        x: 20
        y: 20
        width: 220
        height: 16
        text: "Originator\u2019s Apple email address:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19
        y: 43
        width: 471
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.emailAddress
            onTextChanged: root.emailAddress = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Text {
        x: 20
        y: 86
        width: 230
        height: 16
        text: "Comments for problem description:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 308.5
        y: 91
        width: 180.5
        height: 11
        visible: root.remainingChars > 0
        text: "Please enter at least " + root.remainingChars + " more characters"
        font.family: Theme.uiFont
        font.pixelSize: 9
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20
        y: 110
        width: 469
        height: 72
        color: root.textAreaFill
        border.width: 1
        border.color: root.textAreaBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 5
            text: root.comments
            onTextChanged: root.comments = text
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.labelInk
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    Text {
        x: 20
        y: 202
        width: 240
        height: 14
        text: "Email address and comments are required."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 307.5
        y: 196
        width: 66
        height: 24
        radius: 6
        color: root.buttonFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 385.5
        y: 196
        width: 103.5
        height: 24
        radius: 6
        color: root.buttonFill

        Text {
            anchors.centerIn: parent
            text: "Create Radar"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.submitReport(root.emailAddress, root.comments)
        }
    }
}
