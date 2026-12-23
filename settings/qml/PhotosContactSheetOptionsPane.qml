// macOS 27.3 Golden Gate Photos Print Contact Sheet options tab pane (IPXLocalPrintController-ContactSheet_t0i1-238x121).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 238
    implicitHeight: 121

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property real columnsPos: 0.181
    property string columnsText: "4"
    property real marginPos: 0.255
    property string marginText: "0,35"
    property var units: ["in", "cm", "mm"]
    property int unitIndex: 0

    signal captionsRequested()
    signal unitChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Top hairline
    Rectangle {
        x: 0.5; y: 0; width: 237; height: 1
        color: root.dark ? "#181717" : "#ababab"
    }

    // Columns row
    Text {
        x: 2; y: 19; width: 58; horizontalAlignment: Text.AlignRight
        text: "Columns:"; font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"; renderType: Text.QtRendering
    }

    Item {
        x: 64; y: 19; width: 123; height: 20

        Rectangle {
            x: 0; y: 8.5; width: parent.width; height: 4; radius: 2
            color: root.dark ? "#393838" : "#e6e6e6"

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, (parent.width - 10) * root.columnsPos + 5)
                height: 4; radius: 2
                color: root.dark ? "#565454" : "#c5c5c5"
            }
        }

        Repeater {
            model: [4.0, 24.5, 49.0, 72.0, 94.5, 117.0]
            Rectangle {
                required property real modelData
                x: modelData; y: 15.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5b5a5a" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 10) * root.columnsPos
            y: 2
            width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setPos(mx) {
                var v = Math.max(0, Math.min(1, (mx - 5) / (parent.width - 10)))
                root.columnsPos = v
                root.columnsText = String(Math.round(1 + v * 15))
            }
            onPressed: function(m) { setPos(m.x) }
            onPositionChanged: function(m) { if (pressed) setPos(m.x) }
        }
    }

    Rectangle {
        x: 193; y: 16; width: 42; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#383636" : "#d9d9d9"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.columnsText
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true; clip: true; renderType: Text.QtRendering
            onTextEdited: root.columnsText = text
        }
    }

    // Margin row
    Text {
        x: 2; y: 46; width: 58; horizontalAlignment: Text.AlignRight
        text: "Margin:"; font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"; renderType: Text.QtRendering
    }

    Item {
        x: 64; y: 44; width: 123; height: 19

        Rectangle {
            x: 0; y: 7.5; width: parent.width; height: 4; radius: 2
            color: root.dark ? "#393838" : "#e6e6e6"

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, (parent.width - 17) * root.marginPos + 8.5)
                height: 4; radius: 2
                color: root.dark ? "#565454" : "#c5c5c5"
            }
        }

        Rectangle {
            x: (parent.width - 17) * root.marginPos
            y: 3
            width: 17; height: 13; radius: 6.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setPos(mx) {
                var v = Math.max(0, Math.min(1, (mx - 8.5) / (parent.width - 17)))
                root.marginPos = v
                root.marginText = (v * 1.4).toFixed(2).replace(".", ",")
            }
            onPressed: function(m) { setPos(m.x) }
            onPositionChanged: function(m) { if (pressed) setPos(m.x) }
        }
    }

    Rectangle {
        x: 193; y: 43; width: 42; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#383636" : "#d9d9d9"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.marginText
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true; clip: true; renderType: Text.QtRendering
            onTextEdited: root.marginText = text
        }
    }

    // Bottom row: Captions + unit popup
    Rectangle {
        x: 4; y: 79; width: 78; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"
        Text { anchors.centerIn: parent; text: "Captions"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.dark ? "#e0e0e0" : "#242424"; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.captionsRequested() }
    }

    Rectangle {
        x: 164; y: 79; width: 70; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"
        Text { x: 11.5; anchors.verticalCenter: parent.verticalCenter; text: root.units[root.unitIndex]; font.family: Theme.uiFont; font.pixelSize: 13; color: root.dark ? "#e0e0e0" : "#242424"; renderType: Text.QtRendering }
        Canvas {
            id: uChev
            width: 8; height: 12
            anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.unitIndex = (root.unitIndex + 1) % root.units.length; root.unitChanged(root.unitIndex) }
        }
    }
}
