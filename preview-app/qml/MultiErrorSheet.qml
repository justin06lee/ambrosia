import QtQuick
import QtQuick.Effects
import Ambrosia

// Multi-file error report sheet, pixel-matched to macOS 26 Preview's
// PVMultiErrorAlert.nib (480×324 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property var errors: []
    property string otherLabel: "Other"
    property var onOther: null
    property var onOk: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color mutedInk: Theme.dark ? "#a0a0a0" : "#666666"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(list, otherText, cbOther, cbOk) {
        errors = list || [];
        otherLabel = otherText || "Other";
        onOther = cbOther || null;
        onOk = cbOk || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onOther = null;
        onOk = null;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 324
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Scrollable error table well (x=20, y=20, w=440, h=243)
        Rectangle {
            x: 20
            y: 20
            width: 440
            height: 243
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.tableBorder
            clip: true

            // AppKit NSTableView horizontal row gridline in Light mode (y=141 => 121 inside well)
            Rectangle {
                visible: !Theme.dark && sheet.errors.length === 0
                x: 1
                y: 121
                width: parent.width - 2
                height: 1
                color: "#e5e5e5"
            }

            ListView {
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: sheet.errors
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 54

                    Text {
                        x: 12
                        y: 8
                        width: parent.width - 24
                        text: modelData.title || String(modelData)
                        color: sheet.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 12
                        y: 28
                        width: parent.width - 24
                        text: modelData.detail || ""
                        color: sheet.mutedInk
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: sheet.tableBorder
                    }
                }
            }
        }

        // Other button (x=20, y=280, w=66, h=24)
        Rectangle {
            x: 20
            y: 280
            width: 66
            height: 24
            radius: 6
            color: otherArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: sheet.otherLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: otherArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onOther;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }

        // Cancel button (x=316, y=280, w=66, h=24)
        Rectangle {
            x: 316
            y: 280
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=394, y=280, w=66, h=24)
        Rectangle {
            x: 394
            y: 280
            width: 66
            height: 24
            radius: 6
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onOk;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
