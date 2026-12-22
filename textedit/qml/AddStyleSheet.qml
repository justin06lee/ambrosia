import QtQuick
import Ambrosia

// AppKit Add Favorite Style Sheet (AppKit.framework/NSFontOptionsPanel.nib, 251x158).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 251
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string styleName: ""
    property bool includeFont: false
    property bool includeRuler: false

    signal cancelClicked()
    signal addClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 211
        height: 14
        text: "Type a name for the style:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    // Style name text field (20, 42, 211x22)
    Rectangle {
        x: 19
        y: 41
        width: 213
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: root.styleName
                onTextEdited: root.styleName = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.QtRendering
            }
        }
    }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 20
        width: 211
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbOn : root.cbOff

            Canvas {
                visible: parent.parent.checked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    SmallCheck {
        y: 72
        label: "Include the font as part of the style"
        checked: root.includeFont
        onToggled: root.includeFont = !root.includeFont
    }

    SmallCheck {
        y: 92
        label: "Include the ruler as part of the style"
        checked: root.includeRuler
        onToggled: root.includeRuler = !root.includeRuler
    }

    // Cancel (79, 122, 72x20)
    Rectangle {
        x: 79
        y: 122
        width: 72
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.textControl
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Add (159, 122, 72x20)
    Rectangle {
        x: 159
        y: 122
        width: 72
        height: 20
        radius: 5
        color: addMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.textControl
            renderType: Text.QtRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addClicked()
        }
    }
}
