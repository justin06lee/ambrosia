import QtQuick
import Ambrosia
import Mail

// Mail Rule Editor sheet (556x218 pt, measured offscreen from macOS 26
// Mail.app RulesPreferences.nib).
Item {
    id: root

    property bool dark: false
    property string description: "Rule Description"
    property string matchMode: "any"
    property var conditions: []
    property var actions: []

    signal accepted(string description, string matchMode, var conditions, var actions)
    signal cancelled()
    signal helpRequested()

    implicitWidth: 556
    implicitHeight: 218

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: dark ? "#333333" : "#c8c8c8"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#353535" : "#e5e5e5"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 19; y: 17
            text: "Description:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Rule description text field (89.5, 12, 447.5x24, r=6)
        Rectangle {
            x: 89.5; y: 12
            width: 447.5; height: 24
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.description
                onTextEdited: root.description = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }

        Text {
            x: 19; y: 48
            text: "If"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // any / all small popup (34.5, 45, 58x20, r=5)
        Rectangle {
            id: modePop
            x: 34.5; y: 45
            width: 58; height: 20
            radius: 5
            color: modeMa.pressed ? root.btnPressed : root.btnBg

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.matchMode
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 14; y: 5
                width: 8; height: 10
                property color strokeColor: root.ink
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.25;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(1.5, 3.5); ctx.lineTo(4, 1.2); ctx.lineTo(6.5, 3.5);
                    ctx.moveTo(1.5, 6.5); ctx.lineTo(4, 8.8); ctx.lineTo(6.5, 6.5);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: modeMa
                anchors.fill: parent
                onClicked: root.matchMode = (root.matchMode === "any" ? "all" : "any")
            }
        }

        Text {
            x: 100.5; y: 48
            text: "of the following conditions are met:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Conditions scroll box (32, 73, 504x30)
        Rectangle {
            x: 32; y: 73
            width: 504; height: 30
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim
        }

        Text {
            x: 19; y: 115
            text: "Perform the following actions:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Actions scroll box (32, 137, 504x30)
        Rectangle {
            x: 32; y: 137
            width: 504; height: 30
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim
        }

        // Small circular help button (20, 178, 20x20, r=10)
        Rectangle {
            x: 20; y: 178
            width: 20; height: 20
            radius: 10
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: 500
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: root.helpRequested()
            }
        }

        // Small Cancel button (388, 178, 70x20, r=5)
        Rectangle {
            x: 388; y: 178
            width: 70; height: 20
            radius: 5
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // Small OK button (466, 178, 70x20, r=5)
        Rectangle {
            x: 466; y: 178
            width: 70; height: 20
            radius: 5
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "OK"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: root.accepted(root.description, root.matchMode, root.conditions, root.actions)
            }
        }
    }
}
