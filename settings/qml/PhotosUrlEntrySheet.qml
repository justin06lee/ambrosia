// PhotosUrlEntrySheet.qml — macOS 26 Photos Go to URL combo box sheet
// Nib: Photos.app/IPXURLEntryViewController-view-480x124 (480x132)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string urlText: ""
    signal cancelClicked()
    signal goClicked(string url)

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"

    Text {
        x: 20; y: 20; width: 70; height: 16
        text: "Go to URL:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19; y: 43; width: 442; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6; y: 0; width: parent.width - 36; height: parent.height
            text: root.urlText
            onTextChanged: root.urlText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }

        // Combo box dropdown button on right end
        Rectangle {
            x: 413.5; y: 2; width: 25.5; height: 22; radius: 5
            color: root.comboBtnFill

            Canvas {
                id: comboChev
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(9.0, 9.2)
                    ctx.lineTo(12.75, 13.0)
                    ctx.lineTo(16.5, 9.2)
                    ctx.stroke()
                }
                Connections {
                    target: Theme
                    function onDarkChanged() { comboChev.requestPaint() }
                }
            }
        }
    }

    Rectangle {
        x: 316; y: 88; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 394; y: 88; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Go"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.goClicked(root.urlText)
        }
    }
}
