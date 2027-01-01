import QtQuick
import QtQuick.Effects
import Ambrosia

// Selection list dialog sheet, pixel-matched to macOS 27.3 Music's
// SelectString.nib (354×297 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 354
    implicitHeight: 297

    property string heading: matchNib ? "Multiline Label" : qsTr("Select an item:")
    property var items: []
    property int selectedIndex: -1
    property var onSelect: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(title, list, cb) {
        heading = title || qsTr("Select an item:");
        items = list || [];
        selectedIndex = items.length > 0 ? 0 : -1;
        onSelect = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onSelect = null;
    }

    function submit() {
        const cb = onSelect;
        const val = (selectedIndex >= 0 && selectedIndex < items.length) ? items[selectedIndex] : "";
        dismiss();
        if (cb)
            cb(val, selectedIndex);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 354
        height: 297
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Multiline label (19, 10.5, 316×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 10.5
            width: 316
            height: 16
            text: sheet.heading
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Bordered scroll table box (20, 34, 314×189)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 34
            width: 314
            height: 189
            color: sheet.listBg
            border.width: 1
            border.color: sheet.listBorder
            clip: true

            ListView {
                anchors.fill: parent
                anchors.margins: 1
                model: sheet.items
                clip: true
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 22
                    color: index === sheet.selectedIndex ? sheet.accentBlue : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        height: parent.height
                        text: String(modelData)
                        textFormat: Text.PlainText
                        color: index === sheet.selectedIndex ? "#ffffff" : sheet.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.selectedIndex = index
                        onDoubleClicked: {
                            sheet.selectedIndex = index;
                            sheet.submit();
                        }
                    }
                }
            }
        }

        // Cancel button (176, 247, 66×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 176
            y: 247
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
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (250, 247, 84×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 250
            y: 247
            width: 84
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
