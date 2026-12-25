import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 724
    implicitHeight: 249
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var lengthUnits: ["inch", "cm", "mm", "point"]
    property int lengthUnitIndex: 0
    property string adjustMargins: "100%"
    property string zoomFactor: "100%"
    property string tiffResolution: "360"
    property var undoOptions: ["No Limit", "10", "20", "50", "100"]
    property int docUndoIndex: 0
    property int eqUndoIndex: 0
    property bool autoDisplaySyntaxError: false
    property bool markSelectedCurvesWithHandles: false
    property string warnGraphCount: ""

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color popBg: dark ? "#363636" : "#dcdcdc"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#393939" : "#cacaca"
    readonly property color cbOff: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color cbOn: dark ? "#484646" : "#d5d5d5"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"
    readonly property color chevCol: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Card 1: Document (20, 22, 294x100)
    Text {
        x: 31; y: 8.5; z: 2
        text: "Document"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
    }
    Rectangle {
        x: 20; y: 22; width: 294; height: 100; radius: 10
        color: root.cardBg

        Text {
            x: 10; y: 15; width: 120; horizontalAlignment: Text.AlignRight
            text: "Default length unit:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 136; y: 10; width: 82; height: 24; radius: 6; color: root.popBg
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: root.lengthUnits[root.lengthUnitIndex]
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            Canvas {
                id: chev1
                x: 61; y: 4; width: 16; height: 16
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.lengthUnitIndex = (root.lengthUnitIndex + 1) % root.lengthUnits.length
            }
        }

        Text {
            x: 10; y: 44; width: 120; horizontalAlignment: Text.AlignRight
            text: "Adjust Margins:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 135; y: 37; width: 58; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter
                text: root.adjustMargins; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; clip: true
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                onTextEdited: root.adjustMargins = text
            }
        }

        Text {
            x: 10; y: 72; width: 120; horizontalAlignment: Text.AlignRight
            text: "Zoom Factor:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 135; y: 65; width: 58; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter
                text: root.zoomFactor; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; clip: true
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                onTextEdited: root.zoomFactor = text
            }
        }
    }

    // Card 2: Export (20, 144, 294x85)
    Text {
        x: 31; y: 130.5; z: 2
        text: "Export"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
    }
    Rectangle {
        x: 20; y: 144; width: 294; height: 85; radius: 10
        color: root.cardBg

        Text {
            x: 10; y: 16; width: 122; horizontalAlignment: Text.AlignRight
            text: "Resolution for TIFF:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 137; y: 9; width: 48; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter
                text: root.tiffResolution; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; clip: true
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                onTextEdited: root.tiffResolution = text
            }
        }
        Text {
            x: 190; y: 16
            text: "dpi"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
    }

    // Card 3: Levels of Undo (332, 22, 372x83)
    Text {
        x: 343; y: 8.5; z: 2
        text: "Levels of Undo"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
    }
    Rectangle {
        x: 332; y: 22; width: 372; height: 83; radius: 10
        color: root.cardBg

        Text {
            x: 10; y: 19; width: 101; horizontalAlignment: Text.AlignRight
            text: "Document:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 118; y: 14; width: 98; height: 24; radius: 6; color: root.popBg
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: root.undoOptions[root.docUndoIndex]
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            Canvas {
                id: chev2
                x: 77; y: 4; width: 16; height: 16
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.docUndoIndex = (root.docUndoIndex + 1) % root.undoOptions.length
            }
        }

        Text {
            x: 10; y: 48; width: 101; horizontalAlignment: Text.AlignRight
            text: "Equation Editor:"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 118; y: 43.5; width: 98; height: 24; radius: 6; color: root.popBg
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: root.undoOptions[root.eqUndoIndex]
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            Canvas {
                id: chev3
                x: 77; y: 4; width: 16; height: 16
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.eqUndoIndex = (root.eqUndoIndex + 1) % root.undoOptions.length
            }
        }
    }

    // Card 4: Interface (332, 127, 372x102)
    Text {
        x: 343; y: 113.5; z: 2
        text: "Interface"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
    }
    Rectangle {
        x: 332; y: 127; width: 372; height: 102; radius: 10
        color: root.cardBg

        Item {
            x: 14; y: 14; width: 250; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.autoDisplaySyntaxError ? root.cbOn : root.cbOff
                Canvas {
                    id: tick1; anchors.fill: parent; visible: root.autoDisplaySyntaxError
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                    }
                }
            }
            Text {
                x: 23; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
                text: "Automatically display syntax error"
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: { root.autoDisplaySyntaxError = !root.autoDisplaySyntaxError; tick1.requestPaint() }
            }
        }

        Item {
            x: 14; y: 42; width: 260; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.markSelectedCurvesWithHandles ? root.cbOn : root.cbOff
                Canvas {
                    id: tick2; anchors.fill: parent; visible: root.markSelectedCurvesWithHandles
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                    }
                }
            }
            Text {
                x: 23; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
                text: "Mark selected curves with handles"
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: { root.markSelectedCurvesWithHandles = !root.markSelectedCurvesWithHandles; tick2.requestPaint() }
            }
        }

        Text {
            x: 14; y: 74
            text: "Display warning when creating more than"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Rectangle {
            x: 269; y: 67; width: 42; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.warnGraphCount; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; clip: true
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                onTextEdited: root.warnGraphCount = text
            }
        }
        Text {
            x: 316; y: 74
            text: "graphs"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
    }

    onDarkChanged: {
        chev1.requestPaint()
        chev2.requestPaint()
        chev3.requestPaint()
        tick1.requestPaint()
        tick2.requestPaint()
    }
}
