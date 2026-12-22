import QtQuick
import Ambrosia

// Finder Compress With Options Sheet (Finder.app/CompressWithOptions.nib, 454x100).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 454
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string selectedFormat: "Zip archive"
    property string optionText: "<<do not localize>>"
    property bool optionChecked: false

    signal formatPopupClicked()
    signal cancelClicked()
    signal compressClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#424141" : "#dbdbdb"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 24
        width: 131
        height: 16
        text: "Compression format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    // Format popup (155, 20, 279x24)
    Rectangle {
        x: 155
        y: 20
        width: 279
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFormat
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.8, 4.4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.6); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.formatPopupClicked()
        }
    }

    // Option checkbox (20, 62, 16x16)
    Item {
        x: 20
        y: 62
        width: 220
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.optionChecked ? root.cbOn : root.cbOff

            Canvas {
                visible: root.optionChecked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: root.optionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.optionChecked = !root.optionChecked
        }
    }

    // Cancel (270.5, 56, 66x24)
    Rectangle {
        x: 270.5
        y: 56
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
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

    // Compress (348.5, 56, 85.5x24)
    Rectangle {
        x: 348.5
        y: 56
        width: 85.5
        height: 24
        radius: 6
        color: compMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Compress"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textControl
            renderType: Text.QtRendering
        }

        MouseArea {
            id: compMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.compressClicked()
        }
    }
}
