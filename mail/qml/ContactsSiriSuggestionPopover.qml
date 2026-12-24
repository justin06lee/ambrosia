import QtQuick
import Ambrosia

// Contacts Siri Suggested Value Popover (AddressBook.framework/ABSuggestedValueViewController.nib, 327x185).
// Pixel-matched against macOS 27.3 Golden Gate AddressBook.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 327
    implicitHeight: 185
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string sourceHeading: "Siri Found in"
    property string fromValue: "<do not localize>"
    property string subjectValue: "<do not localize>"
    property string timestampValue: "<do not localize>"

    signal ignoreClicked()
    signal addToContactClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#c2c1c1" : "#555555"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11
        width: 295
        height: 15
        text: root.sourceHeading
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textMuted
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Rule (16, 30.5, 295x1)
    Rectangle {
        x: 16
        y: 30.5
        width: 295
        height: 1
        color: root.ruleColor
    }

    // From: <sender>
    Text {
        x: 16
        y: 37
        width: 36
        height: 15
        text: "From:"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 56.5
        y: 36
        width: 254
        height: 16
        text: root.fromValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Subject: <subject>
    Text {
        x: 16
        y: 52
        width: 50
        height: 15
        text: "Subject:"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 71
        y: 51
        width: 240
        height: 16
        text: root.subjectValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Date / subtitle line
    Text {
        x: 16
        y: 67
        width: 295
        height: 14
        text: root.timestampValue
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Ignore button (141, 157, 58.5x20)
    Rectangle {
        x: 141
        y: 157
        width: 58.5
        height: 20
        radius: 5
        color: ignMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Ignore"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ignMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignoreClicked()
        }
    }

    // Add to Contact button (207.5, 157, 111.5x20)
    Rectangle {
        x: 207.5
        y: 157
        width: 111.5
        height: 20
        radius: 5
        color: addMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Add to Contact"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addToContactClicked()
        }
    }
}
