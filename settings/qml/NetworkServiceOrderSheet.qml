// NetworkServiceOrderSheet.qml — macOS 27.3 Network Set Service Order sheet
// Nib: Network.appex/ANPServiceOrderSheet.nib (359x299)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 359
    implicitHeight: 299
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false

    property string locationName: matchNib ? "Item1" : "Automatic"
    // Each entry may be a string or { id, name } (or { uuid, name }) so callers get ordered IDs back.
    property var services: matchNib ? [] : ["Wi-Fi", "Ethernet", "Thunderbolt Bridge", "USB 10/100/1000 LAN"]
    property int selectedIndex: -1
    property string errorText: ""

    function labelOf(item) {
        if (item === null || item === undefined) return "";
        if (typeof item === "string") return item;
        return String(item.name || item.id || item.uuid || "");
    }
    function orderedIds() {
        const out = [];
        for (let i = 0; i < (services ? services.length : 0); ++i) {
            const it = services[i];
            if (it && typeof it === "object") {
                const key = it.id || it.uuid || "";
                if (key) out.push(String(key));
            }
        }
        return out;
    }
    function moveSelected(delta) {
        if (!services || selectedIndex < 0 || selectedIndex >= services.length)
            return;
        const target = selectedIndex + delta;
        if (target < 0 || target >= services.length)
            return;
        const copy = services.slice();
        const item = copy.splice(selectedIndex, 1)[0];
        copy.splice(target, 0, item);
        services = copy;
        selectedIndex = target;
    }

    signal cancelled()
    signal accepted()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }
    Shortcut {
        sequence: "Alt+Up"
        enabled: root.visible && !root.matchNib && root.selectedIndex > 0
        onActivated: root.moveSelected(-1)
    }
    Shortcut {
        sequence: "Alt+Down"
        enabled: root.visible && !root.matchNib && root.selectedIndex >= 0 && root.selectedIndex < (root.services ? root.services.length - 1 : 0)
        onActivated: root.moveSelected(1)
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

    color: bgColor

    // Location row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 44; y: 14; width: 60
        text: qsTr("Location:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 108; y: 11.5; width: 205; height: 24; radius: 6
        color: locMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.left: parent.left; anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.locationName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.3)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(7.8, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.7)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(7.8, 7.7)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: locMa
            anchors.fill: parent
        }
    }

    // Service Order heading
    Text {
        anchors.left: parent.left; anchors.leftMargin: 18; y: 46; width: 91.5
        text: qsTr("Service Order:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bordered service list well
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20; y: 68; width: 319; height: 156
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            id: serviceList
            anchors.fill: parent
            anchors.margins: 1
            model: root.services
                ScrollKeeper { scopeKey: "services" }
            delegate: Rectangle {
                required property int index
                required property var modelData
                objectName: "netOrderRow_" + index
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.labelOf(parent.modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                    color: parent.index === root.selectedIndex ? "#ffffff" : root.labelColor
                }
                MouseArea {
                    anchors.fill: parent
                    property real startY: 0
                    onPressed: (e) => {
                        root.selectedIndex = parent.index;
                        startY = e.y;
                    }
                    onPositionChanged: (e) => {
                        if (!pressed) return;
                        if (e.y - startY > 18 && root.selectedIndex < root.services.length - 1) {
                            root.moveSelected(1);
                            startY = e.y;
                        } else if (startY - e.y > 18 && root.selectedIndex > 0) {
                            root.moveSelected(-1);
                            startY = e.y;
                        }
                    }
                }
            }
        }
    }

    // Instruction / inline error label
    Text {
        objectName: "netOrderErrorLabel"
        anchors.left: parent.left; anchors.leftMargin: 20; y: 232; width: 319
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.errorText !== "" ? root.errorText : qsTr("Drag services to change order.")
        font.family: Theme.uiFont
        font.pixelSize: root.errorText !== "" ? 11 : 13
        renderType: Text.NativeRendering
        color: root.errorText !== "" ? (root.dark ? "#ff453a" : "#ff3b30") : root.labelColor
    }

    // Up / Down reorder buttons (hidden in nib screenshot mode; real keyboard/click reorder)
    Rectangle {
        visible: !root.matchNib
        anchors.left: parent.left; anchors.leftMargin: 20; y: 256; width: 28; height: 24; radius: 6
        color: upMa.pressed ? root.btnPressed : root.btnFill
        enabled: root.selectedIndex > 0
        opacity: enabled ? 1.0 : 0.45
        Text { anchors.centerIn: parent; text: "↑"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.controlTextColor; renderType: Text.NativeRendering }
        MouseArea { id: upMa; objectName: "netOrderMoveUpBtn"; anchors.fill: parent; enabled: parent.enabled; onClicked: root.moveSelected(-1) }
    }
    Rectangle {
        visible: !root.matchNib
        anchors.left: parent.left; anchors.leftMargin: 54; y: 256; width: 28; height: 24; radius: 6
        color: downMa.pressed ? root.btnPressed : root.btnFill
        enabled: root.selectedIndex >= 0 && root.selectedIndex < (root.services ? root.services.length - 1 : 0)
        opacity: enabled ? 1.0 : 0.45
        Text { anchors.centerIn: parent; text: "↓"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.controlTextColor; renderType: Text.NativeRendering }
        MouseArea { id: downMa; objectName: "netOrderMoveDownBtn"; anchors.fill: parent; enabled: parent.enabled; onClicked: root.moveSelected(1) }
    }

    // Cancel & OK buttons
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 187; y: 256; width: 70; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            objectName: "netOrderCancelBtn"
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 269; y: 256; width: 70; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("OK")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            objectName: "netOrderOkBtn"
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
