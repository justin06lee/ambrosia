// macOS 27.3 Golden Gate Mail Smart Mailbox "Date received is exactly N years ago" row (SmartMailboxCriterionView.nib 538x28).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 28

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var fields: ["Date received", "Date sent", "Date last viewed"]
    property int fieldIndex: 0
    property var operators: ["is exactly", "is more than", "is less than"]
    property int operatorIndex: 0
    property string countValue: "7"
    property var units: ["years", "months", "weeks", "days"]
    property int unitIndex: 0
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
        x: 10; y: 4; width: 131
        items: root.fields
        currentIndex: root.fieldIndex
        onPicked: function(i) { root.fieldIndex = i; root.ruleChanged() }
    }

    SmallPopup {
        x: 147; y: 4; width: 89
        items: root.operators
        currentIndex: root.operatorIndex
        onPicked: function(i) { root.operatorIndex = i; root.ruleChanged() }
    }

    Rectangle {
        x: 241; y: 2; width: 38; height: 24; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.countValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fbfbfb" : "#050505"
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: { root.countValue = text; root.ruleChanged() }
        }
    }

    SmallPopup {
        x: 284; y: 4; width: 79
        items: root.units
        currentIndex: root.unitIndex
        onPicked: function(i) { root.unitIndex = i; root.ruleChanged() }
    }

    Text {
        x: 370
        y: 7
        text: "ago"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dark ? "#fbfbfb" : "#050505"
        font.letterSpacing: Theme.trackingFor(11)
    }
}
