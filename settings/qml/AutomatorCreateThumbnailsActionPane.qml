import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string thumbnailSize: "128"
    property string suffixText: ""
    property string previewFilename: "imagename_tn,jpg"

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#767676" : "#4e4e4e"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 453
    implicitHeight: 172

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 8; y: 13; width: 38; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Size:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }
    Rectangle {
        x: 52; y: 10; width: 58.5; height: 20; radius: 5
        color: szMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 9; anchors.verticalCenter: parent.verticalCenter; text: root.thumbnailSize; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 10; height: 12
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.4); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.4)
                ctx.moveTo(2.5, 7.6); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.6)
                ctx.stroke()
            }
        }
        MouseArea { id: szMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }
    Text {
        x: 116.5; y: 13; width: 40; height: 14; verticalAlignment: Text.AlignVCenter
        text: "pixels"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }

    Text {
        x: 8; y: 41; width: 38; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Suffix:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }
    Rectangle {
        x: 51; y: 36; width: 60.5; height: 24; radius: 5
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.suffixText; onTextEdited: root.suffixText = text
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk; clip: true
        }
    }

    Text {
        x: 250.5; y: 148; width: 120; height: 14; verticalAlignment: Text.AlignVCenter
        text: root.previewFilename
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.secondaryInk
    }
}
