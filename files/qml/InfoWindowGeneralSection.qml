import QtQuick
import Ambrosia

// Finder Get Info General Section (InfoWindowGeneralView.nib, 276x547).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 276
    implicitHeight: 547
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool expanded: false
    property string kindValue: "Kind Value"
    property string warningValue: "Warning Value"
    property string sizeValue: "Size Value"
    property string whereValue: "Where Value"
    property string serverValue: "Server Value"
    property string diskImageValue: "Disk Image Value"
    property string createdValue: "Date Created Value"
    property string modifiedValue: "Date Modified Value"
    property string versionValue: "Version Value"
    property string queryValue: "Query Value"
    property string formatValue: "Format Value"
    property string capacityValue: "Capacity Value"
    property string availableValue: "Available Value"
    property string usedValue: "Used Value"
    property string processorValue: "Processor Value"
    property string memoryValue: "Memory Value"
    property string startupDiskValue: "Startup Disk Value"
    property string sharedByValue: "Shared By Value"
    property string fullNameValue: "Full Name Value"
    property string copyrightValue: "Copyright Value"
    property string originalValue: "Original Value"

    property bool preferExternalGpu: false
    property bool overrideMalwareProtection: false
    property bool openUsingRosetta: false
    property bool preventAppNap: false
    property bool sharedFolder: false
    property bool stationeryPad: false
    property bool locked: false
    property bool scaleToFitBelowCamera: false

    signal selectNewOriginalClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color chevronColor: dk ? "#9c9b9b" : "#7f7f7f"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Disclosure header (7, 3, 13x13 chevron + 20, 2.5 "General:")
    Item {
        x: 0
        y: 0
        width: parent.width
        height: 16

        Canvas {
            x: 7
            y: 3
            width: 13
            height: 13
            property color ink: root.chevronColor
            property bool isOpen: root.expanded
            onInkChanged: requestPaint()
            onIsOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                if (isOpen) {
                    ctx.moveTo(3.2, 4.8);
                    ctx.lineTo(6.5, 8.4);
                    ctx.lineTo(9.8, 4.8);
                } else {
                    ctx.moveTo(4.8, 3.2);
                    ctx.lineTo(8.4, 6.5);
                    ctx.lineTo(4.8, 9.8);
                }
                ctx.stroke();
            }
        }

        Text {
            x: 22
            y: 2.5
            width: 80
            height: 14
            text: "General:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    component MetaRow: Item {
        property string keyText: ""
        property string valText: ""
        x: 0
        width: 276
        height: 14

        Text {
            x: 11
            y: 0
            width: 70
            height: 14
            text: parent.keyText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Text {
            x: 86
            y: 0
            width: 178
            height: 14
            text: parent.valText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
    }

    MetaRow { y: 24; keyText: "Kind:"; valText: root.kindValue }
    MetaRow { y: 38; keyText: ""; valText: root.warningValue }
    MetaRow { y: 66; keyText: "Size:"; valText: root.sizeValue }
    MetaRow { y: 80; keyText: "Where:"; valText: root.whereValue }
    MetaRow { y: 94; keyText: "Server:"; valText: root.serverValue }
    MetaRow { y: 108; keyText: "Disk image:"; valText: root.diskImageValue }
    MetaRow { y: 122; keyText: "Created:"; valText: root.createdValue }
    MetaRow { y: 136; keyText: "Modified:"; valText: root.modifiedValue }
    MetaRow { y: 150; keyText: "Version:"; valText: root.versionValue }
    MetaRow { y: 164; keyText: "Query:"; valText: root.queryValue }
    MetaRow { y: 178; keyText: "Format:"; valText: root.formatValue }
    MetaRow { y: 192; keyText: "Capacity:"; valText: root.capacityValue }
    MetaRow { y: 206; keyText: "Available:"; valText: root.availableValue }
    MetaRow { y: 220; keyText: "Used:"; valText: root.usedValue }
    MetaRow { y: 234; keyText: "Processor:"; valText: root.processorValue }
    MetaRow { y: 248; keyText: "Memory:"; valText: root.memoryValue }
    MetaRow { y: 262; keyText: "Startup disk:"; valText: root.startupDiskValue }
    MetaRow { y: 276; keyText: "Shared by:"; valText: root.sharedByValue }
    MetaRow { y: 304; keyText: "Full name:"; valText: root.fullNameValue }
    MetaRow { y: 318; keyText: "Copyright:"; valText: root.copyrightValue }
    MetaRow { y: 332; keyText: "Original:"; valText: root.originalValue }

    // Select New Original… button (72, 350, 132x20)
    Rectangle {
        x: 72
        y: 350
        width: 132
        height: 20
        radius: 5
        color: selMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Select New Original..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: selMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectNewOriginalClicked()
        }
    }

    component OptionCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 69
        width: 198
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.7, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 19
            y: 0
            width: parent.width - 19
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    OptionCheck { y: 384; label: "Prefer External GPU"; checked: root.preferExternalGpu; onToggled: root.preferExternalGpu = !root.preferExternalGpu }
    OptionCheck { y: 404; label: "Override Malware Protection"; checked: root.overrideMalwareProtection; onToggled: root.overrideMalwareProtection = !root.overrideMalwareProtection }
    OptionCheck { y: 424; label: "Open using Rosetta"; checked: root.openUsingRosetta; onToggled: root.openUsingRosetta = !root.openUsingRosetta }
    OptionCheck { y: 444; label: "Prevent App Nap"; checked: root.preventAppNap; onToggled: root.preventAppNap = !root.preventAppNap }
    OptionCheck { y: 464; label: "Shared folder"; checked: root.sharedFolder; onToggled: root.sharedFolder = !root.sharedFolder }
    OptionCheck { y: 484; label: "Stationery pad"; checked: root.stationeryPad; onToggled: root.stationeryPad = !root.stationeryPad }
    OptionCheck { y: 504; label: "Locked"; checked: root.locked; onToggled: root.locked = !root.locked }
    OptionCheck { y: 524; label: "Scale to fit below built-in camera"; checked: root.scaleToFitBelowCamera; onToggled: root.scaleToFitBelowCamera = !root.scaleToFitBelowCamera }

    // Bottom 1pt separator rule (0, 545.5)
    Rectangle {
        x: 0
        y: 545.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }
}
