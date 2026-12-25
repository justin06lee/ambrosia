// macOS 27.3 Golden Gate Mail Smart Mailbox attachment type criterion row (SmartMailboxCriterionView.nib 538x28).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 28

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var fields: ["Attachment type", "Contains attachments", "Message is read"]
    property int fieldIndex: 0
    property var attachmentTypes: ["Document", "Image", "Movie", "Music", "PDF", "Presentation", "Spreadsheet"]
    property int attachmentTypeIndex: 0
    signal ruleChanged()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component SmallPopup: Rectangle {
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 10
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (parent.currentIndex >= 0 && parent.currentIndex < parent.items.length) ? parent.items[parent.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(11)
        }

        Canvas {
            id: chev
            x: parent.width - 17.5
            y: 3
            width: 12
            height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2); ctx.lineTo(5.5, 2.7); ctx.lineTo(8.0, 5.2)
                ctx.moveTo(3.0, 8.8); ctx.lineTo(5.5, 11.3); ctx.lineTo(8.0, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    parent.picked((parent.currentIndex + 1) % parent.items.length)
                }
            }
        }
    }

    SmallPopup {
        x: 10; y: 4; width: 127
        items: root.fields
        currentIndex: root.fieldIndex
        onPicked: function(i) { root.fieldIndex = i; root.ruleChanged() }
    }

    Text {
        x: 143
        y: 7.5
        text: "is"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fbfbfb" : "#050505"
        font.letterSpacing: Theme.trackingFor(11)
    }

    SmallPopup {
        x: 158; y: 4; width: 106
        items: root.attachmentTypes
        currentIndex: root.attachmentTypeIndex
        onPicked: function(i) { root.attachmentTypeIndex = i; root.ruleChanged() }
    }
}
