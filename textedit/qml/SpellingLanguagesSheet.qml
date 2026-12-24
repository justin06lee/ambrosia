import QtQuick
import Ambrosia

// AppKit Automatic Spelling Languages Setup Sheet (AppKit.framework/NSSpellChecker.nib, 354x408).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 354
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "Drag the languages into the order you prefer, and select those that should be used when spelling is being checked automatically by language."
    property string hintText: "To add an additional spelling dictionary, copy the dictionary files (.aff and .dic) to the Spelling folder in your Library folder."

    signal cancelClicked()
    signal doneClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color wellBorder: dk ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dk ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dk ? "#2c2c2c" : "#f4f5f5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 314
        height: 48
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // Bordered 20pt-row alternating language list well (20, 76, 314x224)
    Rectangle {
        x: 20
        y: 76
        width: 314
        height: 224
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.rowEven
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0
                    y: index * 20
                    width: parent.width
                    height: 20
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    Text {
        x: 20
        y: 308
        width: 304
        height: 48
        text: root.hintText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // Cancel (190, 364, 66x24)
    Rectangle {
        x: 190
        y: 364
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Done (268, 364, 66x24)
    Rectangle {
        x: 268
        y: 364
        width: 66
        height: 24
        radius: 6
        color: doneMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
