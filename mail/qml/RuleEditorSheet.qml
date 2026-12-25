import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Mail Rule Editor sheet (556x225 pt, measured offscreen from macOS 27.3
// Mail.app RulesPreferences.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string description: "Rule Description"
    property string matchMode: "any"
    property var conditions: []
    property var actions: []

    signal accepted(string description, string matchMode, var conditions, var actions)
    signal cancelled()
    signal helpRequested()

    implicitWidth: 556
    implicitHeight: 225

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#848280" : "#787878")
        : (dark ? "#3e3e3e" : "#eaeaea")
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 19; y: 24.5
            text: "Description:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        // Rule description text field (89.5, 19, 447.5x24, r=6)
        Rectangle {
            x: 89.5; y: 19
            width: 447.5; height: 24
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim

            TextInput {
                id: descInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.description
                onTextEdited: root.description = text
                color: root.btnInk
                selectionColor: Theme.textHighlight
                selectedTextColor: root.btnInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                clip: true
                Keys.onReturnPressed: root.accepted(root.description, root.matchMode, root.conditions, root.actions)
                Keys.onEnterPressed: root.accepted(root.description, root.matchMode, root.conditions, root.actions)
                Keys.onEscapePressed: root.cancelled()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            descInput.forceActiveFocus();
                            ruleDescCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: ruleDescCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: "Undo"; enabled: descInput.canUndo; onTriggered: { descInput.undo(); root.description = descInput.text; } }
                    Platform.MenuItem { text: "Redo"; enabled: descInput.canRedo; onTriggered: { descInput.redo(); root.description = descInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: descInput.selectedText.length > 0; onTriggered: { descInput.cut(); root.description = descInput.text; } }
                    Platform.MenuItem { text: "Copy"; enabled: descInput.selectedText.length > 0; onTriggered: descInput.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: descInput.canPaste; onTriggered: { descInput.paste(); root.description = descInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: descInput.text.length > 0; onTriggered: descInput.selectAll() }
                }
            }
        }

        Text {
            x: 19; y: 55.5
            text: "If"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        // any / all small popup (34.5, 52, 58x20, r=5)
        Rectangle {
            id: modePop
            x: 34.5; y: 52
            width: 58; height: 20
            radius: 5
            color: modeMa.pressed ? root.btnPressed : root.btnBg

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: root.matchMode
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 14; y: 5
                width: 8; height: 10
                property color strokeColor: root.btnInk
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.5;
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
            x: 100.5; y: 55.5
            text: "of the following conditions are met:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        // Conditions scroll box (32, 80, 504x30)
        Rectangle {
            x: 32; y: 80
            width: 504; height: 30
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim
        }

        Text {
            x: 19; y: 122.5
            text: "Perform the following actions:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        // Actions scroll box (32, 144, 504x30)
        Rectangle {
            x: 32; y: 144
            width: 504; height: 30
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim
        }

        // Small circular help button (20, 185, 20x20, r=10)
        Rectangle {
            x: 20; y: 185
            width: 20; height: 20
            radius: 10
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: root.helpRequested()
            }
        }

        // Small Cancel button (388, 185, 70x20, r=5)
        Rectangle {
            x: 388; y: 185
            width: 70; height: 20
            radius: 5
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // Small OK button (466, 185, 70x20, r=5)
        Rectangle {
            x: 466; y: 185
            width: 70; height: 20
            radius: 5
            color: okMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "OK"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: root.accepted(root.description, root.matchMode, root.conditions, root.actions)
            }
        }
    }

    Keys.onEscapePressed: root.cancelled()
}
