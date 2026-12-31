import QtQuick
import Ambrosia

// Add Printer Default Browser pane (Uber, 486x400).
// Pixel-matched against macOS 27.3 Golden Gate AddPrinter.app Uber.plugin (Uber.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 486
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var printers: []
    readonly property var filteredPrinters: {
        const q = (searchQuery || "").trim().toLowerCase();
        const src = Array.isArray(printers) ? printers : [];
        if (q === "")
            return src;
        return src.filter(p => {
            const hay = ((p.name || "") + " " + (p.kind || "") + " " + (p.location || "") + " " + (p.address || "")).toLowerCase();
            return hay.indexOf(q) >= 0;
        });
    }
    property int selectedIndex: -1
    readonly property var selectedPrinter: (selectedIndex >= 0 && selectedIndex < filteredPrinters.length) ? filteredPrinters[selectedIndex] : null
    onSelectedPrinterChanged: {
        if (selectedPrinter) {
            printerName = selectedPrinter.name || "";
            printerLocation = selectedPrinter.location || "";
            driverName = selectedPrinter.driver || selectedPrinter.kind || "Generic IPP Everywhere";
            inspectorEnabled = true;
        } else {
            inspectorEnabled = false;
        }
    }
    property string printerName: ""
    property string printerLocation: ""
    property string driverName: ""
    property bool inspectorEnabled: false
    function focusSearch() { searchInput.forceActiveFocus(); }

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderText: dark ? "#989898" : "#808080"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardFieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color popupFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color disPopupFill: dark ? "#333232" : "#ededed"
    readonly property color popupText: dark ? "#e5e5e5" : "#303030"
    readonly property color disPopupText: dark ? "#7d7c7c" : "#a8a8a8"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerDiv: dark ? "#444444" : "#e5e5e5"
    readonly property color rowBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowAlt: dark ? "#2c2c2c" : "#f4f5f5"

    // Search capsule (1pt outside 24, 20, 438x24 -> 23, 19, 440x26, radius 13)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 23
        y: 19
        width: 440
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: mag
            anchors.left: parent.left; anchors.leftMargin: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.placeholderText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2);
                ctx.moveTo(8.9, 8.9);
                ctx.lineTo(12.2, 12.2);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { mag.requestPaint(); }
            }
        }

        Text {
            visible: root.searchQuery.length === 0
            anchors.left: parent.left; anchors.leftMargin: 25
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Search")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            id: searchInput
            objectName: "addPrinterDefaultSearch"
            anchors.left: parent.left; anchors.leftMargin: 25
            y: 4
            width: 405
            height: 18
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: { root.searchQuery = text; root.selectedIndex = -1; }
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Printer table (24, 52, 438x196)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 24
        y: 52
        width: 438
        height: 196
        color: root.rowBase
        border.width: 1
        border.color: root.tableBorder

        // Table header (25, 53, 436x28)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 1
            y: 1
            width: 436
            height: 28
            color: root.headerBg

            Text {
                anchors.left: parent.left; anchors.leftMargin: 10
                y: 7
                text: qsTr("Name")
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 300; y: 6; width: 1; height: 16; color: root.headerDiv }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 307
                y: 7
                text: qsTr("Kind")
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 407; y: 6; width: 1; height: 16; color: root.headerDiv }
            Rectangle { x: 0; y: 27; width: 436; height: 1; color: root.headerLine }
        }

        // Subtle 0.5pt hairline under header at y=81.0
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 1
            y: 29
            width: 436
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }

        // Striped 16pt rows (25, 81, 436x166)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 1
            y: 29.5
            width: 436
            height: 165.5
            clip: true

            Repeater {
                model: 11
                Rectangle {
                    x: 0
                    y: index * 16 - 0.5
                    width: 436
                    height: 16
                    color: (index % 2 === 1) ? root.rowAlt : root.rowBase
                }
            }

            ListView {
                anchors.fill: parent
                model: root.filteredPrinters
                delegate: Rectangle {
                    objectName: "addPrinterDefaultRow_" + index
                    width: ListView.view.width
                    height: 16
                    color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 307
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.kind || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // PrinterInspector NSBox card (24, 256, 438x124, r=10)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 24
        y: 256
        width: 438
        height: 124
        radius: 10
        color: root.cardFill

        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 17; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Name:")
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 81; y: 12; width: 342; height: 26; radius: 7.5
            color: root.fieldFill
            border.width: 1; border.color: root.cardFieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerName
                onTextEdited: root.printerName = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 49; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Location:")
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 81; y: 44; width: 342; height: 26; radius: 7.5
            color: root.fieldFill
            border.width: 1; border.color: root.cardFieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerLocation
                onTextEdited: root.printerLocation = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 79; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Use:")
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 83; y: 76; width: 338; height: 24; radius: 7
            color: root.inspectorEnabled ? root.popupFill : root.disPopupFill

            Text {
                anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter
                text: root.driverName
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.inspectorEnabled ? root.popupText : root.disPopupText
            }
            Canvas {
                id: useChev
                anchors.left: parent.left; anchors.leftMargin: 319; y: 5; width: 14; height: 14
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.inspectorEnabled ? root.popupText : root.disPopupText
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                    ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { useChev.requestPaint() }
                    function onInspectorEnabledChanged() { useChev.requestPaint() }
                }
            }
        }
    }
}
