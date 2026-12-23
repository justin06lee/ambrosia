// WebSaveFormatAccessoryPane.qml — macOS 27.3 Golden Gate Save panel web page format accessory pane
// Nib: Safari.framework/FileFormatAccessoryView (564x124)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 564
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int formatIndex: 0

    readonly property var formats: ["Page Source", "Web Archive", "PNG"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 192.5; y: 22.5
        text: "Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Item {
        x: 247.5; y: 18.5; width: 124; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.formats[root.formatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: fmtChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { fmtChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.formatIndex = (root.formatIndex + 1) % root.formats.length
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 59
        text: "Saves only the source text of this page."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelText
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 80
        text: "Saves text, images, and other content of this page."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelText
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 101
        text: "Saves this page as image."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelText
    }
}
