// macOS 27.3 Golden Gate Mail Smart Mailbox compact before-date criterion row (SmartMailboxCriterionView.nib 538x18).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 18
    clip: true

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var fields: ["Date received", "Date sent", "Date last viewed"]
    property int fieldIndex: 0
    property var operators: ["is before the date", "is after the date", "is on the date"]
    property int operatorIndex: 0
    property string dateValue: "9/   1/2007"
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
        x: 10; y: -1; width: 126
        items: root.fields
        currentIndex: root.fieldIndex
        onPicked: function(i) { root.fieldIndex = i; root.ruleChanged() }
    }

    SmallPopup {
        x: 142; y: -1; width: 132
        items: root.operators
        currentIndex: root.operatorIndex
        onPicked: function(i) { root.operatorIndex = i; root.ruleChanged() }
    }

    Rectangle {
        x: 279; y: -2; width: 70; height: 22; radius: 5.5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#e0e0e0"

        Rectangle {
            visible: root.dark
            anchors.fill: parent
            anchors.margins: 3
            radius: 3
            color: "#171717"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.dateValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fbfbfb" : "#050505"
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: { root.dateValue = text; root.ruleChanged() }
        }
    }

    Rectangle {
        x: 352; y: -1; width: 17; height: 20; radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Rectangle {
            x: 3; y: 9.5; width: parent.width - 6; height: 1
            color: root.dark ? "#514f4f" : "#cbcbcb"
        }

        Canvas {
            id: stpCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#bcbcbc" : "#727272"
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.5, 6.2); ctx.lineTo(8.5, 3.3); ctx.lineTo(11.5, 6.2)
                ctx.moveTo(5.5, 13.8); ctx.lineTo(8.5, 16.7); ctx.lineTo(11.5, 13.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ruleChanged()
        }
    }
}
