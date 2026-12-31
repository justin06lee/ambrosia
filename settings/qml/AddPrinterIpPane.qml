import QtQuick
import Ambrosia

// Add Printer IP Address pane (IP, 486x350).
// Pixel-matched against macOS 27.3 Golden Gate AddPrinter.app IP.plugin (IP.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 486
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool matchNib: false
    property string address: ""
    property int protocolIndex: 0
    property bool protocolMenuOpen: false
    property int protocolMenuIndex: 0
    property string queue: ""
    property string printerName: ""
    property string printerLocation: ""
    property string driverName: ""
    property bool inspectorEnabled: false
    property bool nameTyped: false

    function focusAddress() {
        addressInput.forceActiveFocus();
    }
    function buildUri() {
        const raw = (address || "").trim();
        if (raw === "")
            return "";
        if (raw.indexOf("://") >= 0)
            return raw;
        const q = (queue || "").trim().replace(/^\/+/, "");
        // Both AirPrint and Internet Printing Protocol - IPP use IPP Everywhere
        // (CUPS lpadmin -m everywhere).
        return "ipp://" + raw + "/" + (q !== "" ? q : "ipp/print");
    }

    readonly property var protocols: matchNib
        ? ["AirPrint", "Internet Printing Protocol - IPP", "Line Printer Daemon - LPD", "HP Jetdirect - Socket"]
        : ["AirPrint", "Internet Printing Protocol - IPP"]

    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"
    readonly property color popupFill: dark ? "#424141" : "#e9e9e9"
    readonly property color disPopupFill: dark ? "#393737" : "#f1f1f1"
    readonly property color popupText: dark ? "#e5e5e5" : "#262626"
    readonly property color disPopupText: dark ? "#7d7c7c" : "#a8a8a8"

    // Rounded NSBox card (24, 24, 438x174, radius 10)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 24
        y: 24
        width: 438
        height: 174
        radius: 10
        color: root.cardFill

        Text {
            anchors.left: parent.left; anchors.leftMargin: 11
            y: 16.5
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Address:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }

        // NSTextField bezel 1pt outside (102.5, 36, 343.5x24 -> local 77.5, 11, 345.5x26)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 77.5
            y: 11
            width: 345.5
            height: 26
            radius: 7.5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                id: addressInput
                objectName: "addPrinterIpAddress"
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.address
                onTextEdited: {
                    root.address = text;
                    const trimmed = text.trim();
                    root.inspectorEnabled = trimmed !== "";
                    if (!root.nameTyped)
                        root.printerName = trimmed.replace(/^[a-z]+:\/\//i, "").replace(/[/:].*$/, "");
                    if (root.driverName === "" && trimmed !== "")
                        root.driverName = "Generic IPP Everywhere";
                }
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.labelText
                clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 78.5
            y: 42.5
            width: 345
            text: qsTr("Enter host name or IP address.")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: root.labelText
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 11
            y: 67.5
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Protocol:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }

        Rectangle {
            id: protoPopupBtn
            anchors.left: parent.left; anchors.leftMargin: 78.5
            y: 63
            width: 343.5
            height: 24
            radius: 6
            color: root.protocolMenuOpen ? (root.dark ? "#4f4e4e" : "#dcdcdc") : root.popupFill
            activeFocusOnTab: true
            Accessible.role: Accessible.ComboBox
            Accessible.name: qsTr("Printer protocol")

            Text {
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: root.protocols[root.protocolIndex]
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.popupText
            }

            Canvas {
                id: chev
                anchors.left: parent.left; anchors.leftMargin: 324.5
                y: 5
                width: 14
                height: 14
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.popupText;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                    ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { chev.requestPaint(); }
                }
            }
            MouseArea {
                objectName: "addPrinterIpProtocol"
                anchors.fill: parent
                onClicked: {
                    if (root.protocolMenuOpen) {
                        root.protocolMenuOpen = false;
                    } else {
                        root.protocolMenuIndex = root.protocolIndex;
                        root.protocolMenuOpen = true;
                        protoPopupBtn.forceActiveFocus();
                    }
                }
            }
            Keys.onSpacePressed: (ev) => {
                if (!root.protocolMenuOpen) {
                    root.protocolMenuIndex = root.protocolIndex;
                    root.protocolMenuOpen = true;
                } else {
                    root.protocolIndex = root.protocolMenuIndex;
                    root.protocolMenuOpen = false;
                }
                ev.accepted = true;
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 11
            y: 100
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Queue:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 77.5
            y: 94
            width: 345.5
            height: 26
            radius: 7.5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.queue
                onTextEdited: root.queue = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.labelText
                clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 78.5
            y: 125.5
            width: 345
            text: qsTr("Leave blank for default queue.")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: root.labelText
        }
    }

    // PrinterInspector NSBox card (24, 206, 438x124, radius 10)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 24
        y: 206
        width: 438
        height: 124
        radius: 10
        color: root.cardFill

        Text {
            anchors.left: parent.left; anchors.leftMargin: 13.5; y: 17.5; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Name:")
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 81; y: 12; width: 342; height: 26; radius: 7.5
            color: root.fieldFill
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                objectName: "addPrinterIpName"
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerName
                onTextEdited: { root.nameTyped = true; root.printerName = text }
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.labelText; clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 13.5; y: 49; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Location:")
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 81; y: 44; width: 342; height: 26; radius: 7.5
            color: root.fieldFill
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerLocation
                onTextEdited: root.printerLocation = text
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.labelText; clip: true
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 13.5; y: 79.5; width: 60
            horizontalAlignment: Text.AlignRight
            text: qsTr("Use:")
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelText
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 83; y: 76; width: 338; height: 24; radius: 6
            color: root.inspectorEnabled ? root.popupFill : root.disPopupFill

            Text {
                anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
                text: root.driverName
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.inspectorEnabled ? root.popupText : root.disPopupText
            }
            Canvas {
                id: useChevIp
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
                    function onDarkChanged() { useChevIp.requestPaint() }
                    function onInspectorEnabledChanged() { useChevIp.requestPaint() }
                }
            }
        }
    }

    // Real dropdown popup menu for Protocol:
    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && root.protocolMenuOpen && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.protocolMenuOpen = false
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && root.protocolMenuOpen && !root.matchNib
        onActivated: {
            root.protocolIndex = root.protocolMenuIndex;
            root.protocolMenuOpen = false;
        }
    }
    Shortcut {
        sequence: "Down"
        enabled: root.visible && root.protocolMenuOpen && !root.matchNib
        onActivated: root.protocolMenuIndex = Math.min(root.protocols.length - 1, root.protocolMenuIndex + 1)
    }
    Shortcut {
        sequence: "Up"
        enabled: root.visible && root.protocolMenuOpen && !root.matchNib
        onActivated: root.protocolMenuIndex = Math.max(0, root.protocolMenuIndex - 1)
    }
    MouseArea {
        visible: root.protocolMenuOpen && !root.matchNib
        anchors.fill: parent
        z: 19
        onClicked: root.protocolMenuOpen = false
    }
    Rectangle {
        id: protoMenu
        objectName: "addPrinterIpProtocolMenu"
        visible: root.protocolMenuOpen && !root.matchNib
        z: 20
        anchors.left: parent.left; anchors.leftMargin: 24 + 78.5; y: 24 + 63 + 26
        width: 343.5
        height: root.protocols.length * 24 + 8
        radius: 6
        color: root.dark ? "#2c2a2a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#4a4848" : "#d0d0d0"
        Column {
            anchors.fill: parent
            anchors.margins: 4
            Repeater {
                model: root.protocols
                Rectangle {
                    required property int index
                    required property string modelData
                    objectName: "addPrinterIpProtocolItem_" + index
                    width: parent.width; height: 24; radius: 4
                    color: root.protocolMenuIndex === index ? (root.dark ? "#0d7eff" : "#007aff") : "transparent"
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 8; width: 14; height: parent.height
                        text: root.protocolIndex === index ? "✓" : ""
                        color: root.protocolMenuIndex === index ? "#ffffff" : root.popupText
                        font.family: Theme.uiFont; font.pixelSize: 12; verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 24; width: parent.width - 30; height: parent.height
                        text: modelData
                        color: root.protocolMenuIndex === index ? "#ffffff" : root.popupText
                        font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: root.protocolMenuIndex = index
                        onClicked: {
                            root.protocolIndex = index;
                            root.protocolMenuOpen = false;
                        }
                    }
                }
            }
        }
    }
}
