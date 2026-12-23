// CalendarAlertInstanceRow.qml — macOS 27.3 Calendar event inspector alert instance row
// Nib: CalendarUI / AlarmInstance-view-229x22 (229x22)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 229
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string labelText: "alert:"
    property var options: ["x minutes before", "At time of event", "5 minutes before", "15 minutes before", "1 hour before"]
    property int currentIndex: 0
    signal optionChanged(int index)
    signal addAlertClicked()

    color: isDark ? "#242222" : "#ffffff"

    onIsDarkChanged: {
        chevCanvas.requestPaint()
        plusCanvas.requestPaint()
    }

    Text {
        x: 12
        y: 4.5
        text: root.labelText
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    Item {
        x: 48
        y: 1
        width: 144
        height: 20

        Text {
            x: 2
            y: 3.5
            width: 126
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.options.length)
                  ? root.options[root.currentIndex]
                  : ""
            color: root.isDark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
        }

        Canvas {
            id: chevCanvas
            x: 133
            y: 5
            width: 7
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c0c0c0" : "#444444"
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.2, 3.6)
                ctx.lineTo(3.2, 1.5)
                ctx.lineTo(5.2, 3.6)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.2, 6.4)
                ctx.lineTo(3.2, 8.5)
                ctx.lineTo(5.2, 6.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.options.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.options.length
                    root.optionChanged(root.currentIndex)
                }
            }
        }
    }

    Rectangle {
        id: plusCircle
        x: 202
        y: 6
        width: 9
        height: 9
        radius: 4.5
        color: plusArea.pressed
               ? (root.isDark ? "#434141" : "#dbdbdb")
               : (root.isDark ? "#353333" : "#ebebeb")

        Canvas {
            id: plusCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(1.0, 4.5)
                ctx.lineTo(8.0, 4.5)
                ctx.moveTo(4.5, 1.0)
                ctx.lineTo(4.5, 8.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: plusArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addAlertClicked()
        }
    }
}
