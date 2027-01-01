import QtQuick
import QtQuick.Effects
import Ambrosia

// Multi-file error report sheet, pixel-matched to macOS 27.3 Preview's
// PVMultiErrorAlert.nib (480×324 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 480
    implicitHeight: 324

    property var errors: []
    property string otherLabel: "Other"
    property var onOther: null
    property var onOk: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#a0a0a0" : "#666666"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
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
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Scrollable error table well (x=20, y=20, w=440, h=243)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 440
            height: 243
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.tableBorder
            clip: true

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
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        y: 8
                        text: modelData.title || String(modelData)
                        textFormat: Text.PlainText
                        color: sheet.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        font.variableAxes: ({ opsz: 13 })
                        renderType: Text.NativeRendering
                        elide: Text.ElideRight
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        y: 28
                        text: modelData.detail || ""
                        textFormat: Text.PlainText
                        color: sheet.mutedInk
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        renderType: Text.NativeRendering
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
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 280
            width: 66
            height: 24
            radius: 7
            color: otherArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.otherLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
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
            anchors.left: parent.left
            anchors.leftMargin: 316
            y: 280
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=394, y=280, w=66, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 394
            y: 280
            width: 66
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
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

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
