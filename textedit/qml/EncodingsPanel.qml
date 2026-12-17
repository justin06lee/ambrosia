import QtQuick
import QtQuick.Window
import Ambrosia
import TextEditor

// Customize Encodings List panel, pixel-matched to macOS 26 TextEdit's
// SelectEncodingsPanel.nib (336×187 pt content area under 24 pt PanelBar):
// scrollable checkable list of text encodings, Select all, Clear all, and
// Revert to default buttons.
Window {
    id: panel

    readonly property bool dark: Theme.dark
    property bool activeControls: true
    property var encodingsList: defaultEncodings()

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color btnFace: dark ? "#363636" : "#efefef"
    readonly property color btnPressed: dark ? "#464544" : "#dcdcdc"
    readonly property color cbOff: dark ? "#3d3d3d" : "#ebebeb"
    readonly property color cbOnBg: activeControls ? "#017aff" : (dark ? "#484848" : "#e2e2e2")
    readonly property color cbOnInk: activeControls ? "#ffffff" : (dark ? "#e7e7e7" : "#2c2c2c")
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"

    function defaultEncodings() {
        return [
            { name: "Unicode (UTF-8)", value: "utf-8", enabled: true },
            { name: "Unicode (UTF-16)", value: "utf-16", enabled: true },
            { name: "Western (Mac OS Roman)", value: "macroman", enabled: true },
            { name: "Western (ISO Latin 1)", value: "latin1", enabled: true },
            { name: "Western (Windows Latin 1)", value: "windows-1252", enabled: false },
            { name: "Japanese (Shift JIS)", value: "shift-jis", enabled: false },
            { name: "Simplified Chinese (GB 18030)", value: "gb18030", enabled: false },
            { name: "Korean (EUC-KR)", value: "euc-kr", enabled: false },
            { name: "Traditional Chinese (Big 5)", value: "big5", enabled: false },
            { name: "Cyrillic (Windows)", value: "windows-1251", enabled: false },
            { name: "Central European (ISO Latin 2)", value: "latin2", enabled: false }
        ];
    }

    function setAll(state) {
        encodingsList = encodingsList.map(e => ({ name: e.name, value: e.value, enabled: state }));
    }

    function toggleAt(idx) {
        const next = encodingsList.slice();
        next[idx] = { name: next[idx].name, value: next[idx].value, enabled: !next[idx].enabled };
        encodingsList = next;
    }

    title: "Customize Encodings List"
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 336
    height: 24 + 187
    minimumWidth: 336
    maximumWidth: 336
    minimumHeight: 211
    maximumHeight: 211
    color: "transparent"

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 10
        color: panel.ground
        border.width: 1
        border.color: panel.dark ? "#3a3a3a" : "#d8d8d8"
        clip: true

        // 24 pt utility title bar
        PanelBar {
            id: titleBar
            panel: panel
            title: "Customize Encodings List"
            dark: panel.dark
        }

        // Body: exact SelectEncodingsPanel.nib coordinates (336 × 187 pt)
        Item {
            id: body
            x: 0; y: 24
            width: 336
            height: 187

            Text {
                x: 9; y: 8; width: 320
                text: "Select the encodings you want to appear in text encoding menus."
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 400
                color: panel.ink
                renderType: Text.NativeRendering
            }

            // Scrollable bordered list (x=6, y=22, w=324, h=122)
            Rectangle {
                x: 6; y: 22; width: 324; height: 122
                color: panel.ground
                border.width: 1
                border.color: panel.boxRim

                ListView {
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true
                    model: panel.encodingsList
                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: ListView.view.width
                        height: 18

                        Rectangle {
                            id: cb
                            x: 1; y: 2; width: 14; height: 14; radius: 3.5
                            color: modelData.enabled ? panel.cbOnBg : panel.cbOff
                            Canvas {
                                visible: modelData.enabled
                                anchors.fill: parent
                                property color stroke: panel.cbOnInk
                                onStrokeChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    ctx.strokeStyle = stroke;
                                    ctx.lineWidth = 1.65;
                                    ctx.lineCap = "round";
                                    ctx.lineJoin = "round";
                                    ctx.beginPath();
                                    ctx.moveTo(3.4, 7.2);
                                    ctx.lineTo(5.9, 9.8);
                                    ctx.lineTo(10.6, 4.3);
                                    ctx.stroke();
                                }
                            }
                        }

                        Text {
                            x: 20
                            anchors.verticalCenter: cb.verticalCenter
                            text: modelData.name
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: panel.bodyInk
                            renderType: Text.NativeRendering
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: panel.toggleAt(index)
                        }
                    }
                }
            }

            // Select all (x=6, y=152, w=68, h=20, radius=5)
            Rectangle {
                x: 6; y: 152; width: 68; height: 20; radius: 5
                color: selAllMa.pressed ? panel.btnPressed : panel.btnFace
                Text {
                    anchors.centerIn: parent
                    text: "Select all"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: panel.bodyInk
                    renderType: Text.NativeRendering
                }
                MouseArea { id: selAllMa; anchors.fill: parent; onClicked: panel.setAll(true) }
            }

            // Clear all (x=82, y=152, w=63, h=20, radius=5)
            Rectangle {
                x: 82; y: 152; width: 63; height: 20; radius: 5
                color: clrAllMa.pressed ? panel.btnPressed : panel.btnFace
                Text {
                    anchors.centerIn: parent
                    text: "Clear all"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: panel.bodyInk
                    renderType: Text.NativeRendering
                }
                MouseArea { id: clrAllMa; anchors.fill: parent; onClicked: panel.setAll(false) }
            }

            // Revert to default (x=222.5, y=152, w=107.5, h=20, radius=5)
            Rectangle {
                x: 222.5; y: 152; width: 107.5; height: 20; radius: 5
                color: revMa.pressed ? panel.btnPressed : panel.btnFace
                Text {
                    anchors.centerIn: parent
                    text: "Revert to default"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: panel.bodyInk
                    renderType: Text.NativeRendering
                }
                MouseArea { id: revMa; anchors.fill: parent; onClicked: panel.encodingsList = panel.defaultEncodings() }
            }
        }
    }
}
