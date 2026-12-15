import QtQuick
import Ambrosia
import Messages

Row {
    id: lights
    required property Window window
    spacing: 8

    readonly property bool active: window.looksActive
    property bool hovered: hover.hovered
    HoverHandler { id: hover }

    Repeater {
        model: [
            { kind: "close", fill: "#ff5f57", rim: "#e0443e", glyph: "×" },
            { kind: "min",   fill: "#febc2e", rim: "#d89e24", glyph: "−" },
            { kind: "max",   fill: "#28c840", rim: "#1aab29", glyph: "+" },
        ]
        Rectangle {
            required property var modelData
            width: 14; height: 14; radius: 7
            color: lights.active || lights.hovered ? modelData.fill : (Look.dark ? "#444446" : "#d1d1d4")
            border.width: 0.5
            border.color: lights.active || lights.hovered ? modelData.rim : (Look.dark ? "#555558" : "#bdbdc0")
            Text {
                anchors.centerIn: parent
                visible: lights.hovered
                text: modelData.glyph
                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold
                color: "#4a000000"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (modelData.kind === "close") lights.window.close();
                    else if (modelData.kind === "min") lights.window.showMinimized();
                    else if (lights.window.visibility === Window.Maximized) lights.window.showNormal();
                    else lights.window.showMaximized();
                }
            }
        }
    }
}
