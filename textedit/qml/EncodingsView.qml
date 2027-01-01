import QtQuick
import Ambrosia
import TextEditor

// Customize Encodings List view, pixel-matched to macOS 27.3 Golden Gate
// TextEdit's SelectEncodingsPanel.nib (336×211 pt: 24 pt PanelBar + 187 pt body).
Rectangle {
    id: view

    property var hostWindow: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property var encodingsList: defaultEncodings()

    readonly property color ground: dark ? "#232222" : "#ffffff"
    readonly property color listFill: dark ? "#232222" : "#ffffff"
    readonly property color boxRim: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFace: dark ? "#373737" : "#efefef"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color cbOff: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: activeControls ? (Theme.accentName === "blue" ? (dark ? "#147eff" : "#0278fa") : Theme.accent.bg) : (dark ? "#3e3e3e" : "#dbdbdb")
    readonly property color cbOnInk: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color ink: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color bodyInk: dark ? "#e1e1e1" : "#2b2b2b"
    readonly property color scrollTrack: dark ? "#303030" : "#f5f5f5"
    readonly property color scrollThumb: dark ? "#a9a9a9" : "#858585"

    function defaultEncodings() {
        return [
            { name: "Unicode (UTF-16)", value: "utf-16", enabled: true },
            { name: "Unicode (UTF-7)", value: "utf-7", enabled: false },
            { name: "Unicode (UTF-8)", value: "utf-8", enabled: true },
            { name: "Unicode (UTF-32)", value: "utf-32", enabled: false },
            { name: "Unicode (UTF-16BE)", value: "utf-16be", enabled: false },
            { name: "Unicode (UTF-16LE)", value: "utf-16le", enabled: false },
            { name: "Unicode (UTF-32BE)", value: "utf-32be", enabled: false },
            { name: "Unicode (UTF-32LE)", value: "utf-32le", enabled: false },
            { name: "Western (ASCII)", value: "ascii", enabled: false },
            { name: "Western (Mac OS Roman)", value: "macroman", enabled: true },
            { name: "Western (ISO Latin 1)", value: "latin1", enabled: true },
            { name: "Western (ISO Latin 3)", value: "latin3", enabled: false },
            { name: "Western (ISO Latin 9)", value: "latin9", enabled: false },
            { name: "Western (Windows Latin 1)", value: "windows-1252", enabled: true },
            { name: "Western (NextStep)", value: "nextstep", enabled: false },
            { name: "Traditional Chinese (Mac OS)", value: "mac-chinesetrad", enabled: false },
            { name: "Traditional Chinese (Big 5)", value: "big5", enabled: false },
            { name: "Traditional Chinese (EUC)", value: "euc-tw", enabled: false },
            { name: "Traditional Chinese (Windows, DOS)", value: "cp950", enabled: false },
            { name: "Simplified Chinese (Mac OS)", value: "mac-chinesesimp", enabled: false },
            { name: "Simplified Chinese (GB 18030)", value: "gb18030", enabled: false },
            { name: "Simplified Chinese (GB 2312)", value: "gb2312", enabled: false },
            { name: "Simplified Chinese (Windows, DOS)", value: "cp936", enabled: false },
            { name: "Japanese (Mac OS)", value: "mac-japanese", enabled: false },
            { name: "Japanese (ISO 2022-JP)", value: "iso-2022-jp", enabled: false },
            { name: "Japanese (Shift JIS)", value: "shift-jis", enabled: false },
            { name: "Japanese (EUC)", value: "euc-jp", enabled: false },
            { name: "Japanese (Windows, DOS)", value: "cp932", enabled: false },
            { name: "Korean (Mac OS)", value: "mac-korean", enabled: false },
            { name: "Korean (EUC)", value: "euc-kr", enabled: false },
            { name: "Korean (Windows, DOS)", value: "cp949", enabled: false },
            { name: "Central European (Mac OS)", value: "mac-centraleurroman", enabled: false },
            { name: "Central European (ISO Latin 2)", value: "latin2", enabled: false },
            { name: "Central European (Windows Latin 2)", value: "windows-1250", enabled: false },
            { name: "Cyrillic (Mac OS)", value: "mac-cyrillic", enabled: false },
            { name: "Cyrillic (ISO 8859-5)", value: "iso-8859-5", enabled: false },
            { name: "Cyrillic (KOI8-R)", value: "koi8-r", enabled: false },
            { name: "Cyrillic (Windows)", value: "windows-1251", enabled: false },
            { name: "Greek (ISO 8859-7)", value: "iso-8859-7", enabled: false },
            { name: "Greek (Windows)", value: "windows-1253", enabled: false },
            { name: "Turkish (ISO Latin 5)", value: "iso-8859-9", enabled: false },
            { name: "Turkish (Windows Latin 5)", value: "windows-1254", enabled: false },
            { name: "Hebrew (ISO 8859-8)", value: "iso-8859-8", enabled: false },
            { name: "Hebrew (Windows)", value: "windows-1255", enabled: false },
            { name: "Arabic (ISO 8859-6)", value: "iso-8859-6", enabled: false },
            { name: "Arabic (Windows)", value: "windows-1256", enabled: false },
            { name: "Thai (ISO 8859-11)", value: "iso-8859-11", enabled: false },
            { name: "Vietnamese (Windows)", value: "windows-1258", enabled: false }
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

    implicitWidth: 336
    implicitHeight: matchNib ? 187 : 211
    width: implicitWidth
    height: implicitHeight
    radius: matchNib ? 0 : 17
    color: view.ground
    border.width: (!matchNib && (Theme.increaseContrast || Theme.showBorders)) ? 1 : 0
    border.color: dark ? "#9a9a9a" : "#444444"
    clip: true

    // 24 pt utility title bar
    PanelBar {
        id: titleBar
        visible: !view.matchNib
        panel: view.hostWindow
        title: qsTr("Customize Encodings List")
        dark: view.dark
        zoomable: true
        forceActive: view.activeControls
        band: view.dark ? "#2d2c2b" : "#ffffff"
        line: view.dark ? "#373636" : "#e8e8e8"
    }

    // Body: exact SelectEncodingsPanel.nib coordinates (336 × 187 pt)
    Item {
        id: body
        anchors.left: parent.left
        y: view.matchNib ? 0 : 24
        width: 336
        height: 187

        Text {
            anchors.left: parent.left; anchors.leftMargin: 9
            anchors.right: parent.right; anchors.rightMargin: 9
            y: 8.5
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Select the encodings you want to appear in text encoding menus.")
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(10, text)
            font.variableAxes: ({ "opsz": 10 })
            color: view.ink
            renderType: Text.NativeRendering
        }

        // Scrollable bordered list (x=6, y=22, w=324, h=122)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 6
            anchors.right: parent.right; anchors.rightMargin: 6
            y: 22; height: 122
            color: view.listFill
            border.width: 1
            border.color: view.boxRim

            ListView {
                id: listView
                anchors.fill: parent
                anchors.margins: 1
                anchors.rightMargin: 13
                clip: true
                model: view.encodingsList
            ScrollKeeper { scopeKey: "encodings" }
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 20

                    Rectangle {
                        id: cb
                        anchors.left: parent.left
                        y: 2; width: 14; height: 14; radius: 3.5
                        color: modelData.enabled ? view.cbOnBg : view.cbOff
                        Canvas {
                            visible: modelData.enabled
                            anchors.fill: parent
                            property color stroke: view.cbOnInk
                            onStrokeChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                ctx.strokeStyle = stroke;
                                ctx.lineWidth = 2.0;
                                ctx.lineCap = "round";
                                ctx.lineJoin = "round";
                                ctx.beginPath();
                                ctx.moveTo(3.2, 7.6);
                                ctx.lineTo(5.8, 10.2);
                                ctx.lineTo(10.6, 3.8);
                                ctx.stroke();
                            }
                        }
                    }

                    Text {
                        anchors.left: cb.right
                        anchors.leftMargin: 4
                        anchors.right: parent.right
                        anchors.verticalCenter: cb.verticalCenter
                        anchors.verticalCenterOffset: 0.5
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: modelData.name
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(11, text)
                        font.variableAxes: ({ "opsz": 11 })
                        color: view.bodyInk
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: view.toggleAt(index)
                    }
                }
            }

            // macOS 27.3 narrow trailing scrollbar track + thumb inside the list box
            Rectangle {
                visible: !view.matchNib
                anchors.right: parent.right
                anchors.rightMargin: 4.5
                y: 3
                width: 6.5
                height: parent.height - 6
                radius: 3.25
                color: view.scrollTrack

                Rectangle {
                    width: parent.width
                    radius: 3.25
                    color: view.scrollThumb
                    height: Math.max(16, Math.round(parent.height * Math.min(1, listView.visibleArea.heightRatio)))
                    y: Math.round(parent.height * Math.max(0, Math.min(1 - listView.visibleArea.heightRatio, listView.visibleArea.yPosition)))
                }
            }
        }

        // Select all (x=6, y=152, w=68, h=20, radius=5)
        Rectangle {
            id: selAllBtn
            anchors.left: parent.left; anchors.leftMargin: 6
            y: 152; width: 68; height: 20; radius: 5
            color: selAllMa.pressed ? view.btnPressed : view.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Select all")
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: view.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: selAllMa; anchors.fill: parent; onClicked: view.setAll(true) }
        }

        // Clear all (x=82, y=152, w=63, h=20, radius=5)
        Rectangle {
            anchors.left: selAllBtn.right; anchors.leftMargin: 8
            y: 152; width: 63; height: 20; radius: 5
            color: clrAllMa.pressed ? view.btnPressed : view.btnFace
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -1
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Clear all")
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: view.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: clrAllMa; anchors.fill: parent; onClicked: view.setAll(false) }
        }

        // Revert to default (x=222.5, y=152, w=107.5, h=20, radius=5)
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 6
            y: 152; width: 107.5; height: 20; radius: 5
            color: revMa.pressed ? view.btnPressed : view.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Revert to default")
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: view.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: revMa; anchors.fill: parent; onClicked: view.encodingsList = view.defaultEncodings() }
        }
    }
}
