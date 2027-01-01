import QtQuick
import QtQuick.Effects
import Ambrosia

// Duplicate Photo import conflict sheet, pixel-matched to macOS 27.3 Photos'
// IPXImportDuplicatePanelController.nib (382×312 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 382
    implicitHeight: 312
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: !matchNib
    property bool showThumbs: !matchNib
    property alias cardItem: card

    property string headingText: matchNib ? "Title - Do Not Localize" : qsTr("Duplicate Photo")
    property string importingName: matchNib ? "" : "Importing File Name"
    property string existingName: matchNib ? "" : "Existing File Name"
    property string importingSource: ""
    property string existingSource: ""
    property bool applyToAll: false
    property var onDecide: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function ask(impName, impSrc, exName, exSrc, cb) {
        headingText = qsTr("Duplicate Photo");
        importingName = impName || "Importing Photo";
        existingName = exName || "Existing Photo";
        importingSource = impSrc || "";
        existingSource = exSrc || "";
        applyToAll = false;
        onDecide = cb || null;
        visible = true;
    }

    function finish(action) {
        const cb = onDecide;
        const all = applyToAll;
        visible = false;
        onDecide = null;
        if (cb) cb(action, all);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.finish("cancel")
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.finish("cancel")
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 382
        height: 312
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Centered bold heading (y=18.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 18.5; width: parent.width - 40
            horizontalAlignment: Text.AlignHCenter
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Left column: Importing
        Text {
            anchors.left: parent.left; anchors.leftMargin: 30.5; y: 54.5; width: 145
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Importing")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.showThumbs
            anchors.left: parent.left; anchors.leftMargin: 31; y: 82; width: 145; height: 108; radius: 6
            color: sheet.dark ? "#141414" : "#f0f0f0"
            border.width: 1; border.color: sheet.dark ? "#303030" : "#dcdcdc"
            clip: true
            Image {
                anchors.fill: parent
                source: sheet.importingSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 31; y: 199; width: 145; elide: Text.ElideMiddle
            horizontalAlignment: Text.AlignHCenter
            text: sheet.importingName
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        // Right column: Existing
        Text {
            anchors.left: parent.left; anchors.leftMargin: 200.5; y: 54.5; width: 145
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Existing")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.showThumbs
            anchors.left: parent.left; anchors.leftMargin: 201; y: 82; width: 145; height: 108; radius: 6
            color: sheet.dark ? "#141414" : "#f0f0f0"
            border.width: 1; border.color: sheet.dark ? "#303030" : "#dcdcdc"
            clip: true
            Image {
                anchors.fill: parent
                source: sheet.existingSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 201; y: 199; width: 145; elide: Text.ElideMiddle
            horizontalAlignment: Text.AlignHCenter
            text: sheet.existingName
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        // Apply to all duplicates checkbox (x=206, y=232)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 206; y: 232; width: 162; height: 16
            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.applyToAll ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    visible: sheet.applyToAll
                    anchors.fill: parent
                    property color tickColor: sheet.checkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.2, 8.2);
                        ctx.lineTo(6.9, 11.0);
                        ctx.lineTo(11.9, 5.2);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16
                verticalAlignment: Text.AlignVCenter
                text: qsTr("Apply to all duplicates")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.applyToAll = !sheet.applyToAll }
        }

        // Bottom buttons: Cancel, Don’t Import, Import (y=268, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 268; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.finish("cancel") }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 185.5; y: 268; width: 100.5; height: 24; radius: 7
            color: skipMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Don’t Import")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: skipMa; anchors.fill: parent; onClicked: sheet.finish("skip") }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 298; y: 268; width: 64; height: 24; radius: 7
            color: impMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Import")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: impMa; anchors.fill: parent; onClicked: sheet.finish("import") }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
