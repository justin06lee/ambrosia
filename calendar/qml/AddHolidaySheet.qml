import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Add Holiday Calendar sheet, pixel-matched to macOS 27.3 Calendar's
// AddHoliday.nib (539×129 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    implicitWidth: 539
    implicitHeight: 129
    width: implicitWidth
    height: implicitHeight

    property string selectedRegion: ""
    onSelectedRegionChanged: if (regionInput.text !== selectedRegion) regionInput.text = selectedRegion
    property var regions: [
        "United States", "United Kingdom", "Canada", "Australia",
        "Japan", "South Korea", "Germany", "France", "Spain", "Italy"
    ]
    property bool dropdownOpen: false
    property var onAdd: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboPillFill: dark ? "#343333" : "#ececec"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        selectedRegion = regions[0];
        dropdownOpen = false;
        onAdd = cb || null;
        visible = true;
        regionInput.forceActiveFocus();
        regionInput.selectAll();
    }

    function dismiss() {
        visible = false;
        dropdownOpen = false;
        onAdd = null;
    }

    function submit() {
        const cb = onAdd;
        const reg = selectedRegion.trim() || regions[0];
        dismiss();
        if (cb)
            cb(reg);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.dropdownOpen) sheet.dropdownOpen = false;
            else sheet.dismiss();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea {
            anchors.fill: parent
            onClicked: sheet.dropdownOpen = false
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
        width: 539
        height: 129
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3b3b3b" : "#d0d0d0")
        clip: !sheet.dropdownOpen

        // Bold 14pt heading (NSTextField x=18 + 2pt = 20, y=20.5, w=499, h=17)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 499
            height: 17
            text: qsTr("Choose a holiday calendar to add.")
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 14 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // "Region:" label (x=20, y=46.5, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 46.5
            width: 50
            height: 16
            text: qsTr("Region:")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Tahoe NSComboBox (outer-rim: x=73.5, y=44, w=446.5, h=26, radius=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 73.5
            y: 44
            width: 446.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: regionInput
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 30
                y: 1
                height: parent.height - 2
                text: sheet.selectedRegion
                onTextChanged: sheet.selectedRegion = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; holidayRegMenu.open(); }
                }
                Platform.Menu {
                    id: holidayRegMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: regionInput.canUndo; onTriggered: regionInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: regionInput.canRedo; onTriggered: regionInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: regionInput.selectedText.length > 0; onTriggered: regionInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: regionInput.selectedText.length > 0; onTriggered: regionInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: regionInput.canPaste; onTriggered: regionInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: regionInput.text.length > 0; onTriggered: regionInput.selectAll() }
                }
            }

            // Right dropdown pill (491.5 - 73.5 = 418, y=4, w=23.5, h=17.5, radius=4)
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 418
                y: 4
                width: 23.5
                height: 17.5
                radius: 4
                color: comboArea.pressed ? sheet.ctrlPressed : sheet.comboPillFill

                Canvas {
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    y: 5.5
                    width: 10
                    height: 6
                    property color ink: sheet.btnInk
                    onInkChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink;
                        c.lineWidth = 1.45;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(1.2, 1.2);
                        c.lineTo(4.7, 4.7);
                        c.lineTo(8.2, 1.2);
                        c.stroke();
                    }
                }

                MouseArea {
                    id: comboArea
                    anchors.fill: parent
                    onClicked: sheet.dropdownOpen = !sheet.dropdownOpen
                }
            }
        }

        // Dropdown menu when open
        Rectangle {
            visible: sheet.dropdownOpen
            anchors.left: parent.left
            anchors.leftMargin: 74
            y: 72
            width: 445
            height: Math.min(sheet.regions.length * 24 + 8, 160)
            radius: 7
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1
            border.color: sheet.fieldRim
            z: 20

            ListView {
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                model: sheet.regions
                delegate: Rectangle {
                    required property string modelData
                    width: ListView.view.width
                    height: 24
                    radius: 4
                    color: itemHover.hovered ? (Theme.dark ? "#067eff" : "#0078f9") : "transparent"

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        text: modelData
                        color: itemHover.hovered ? "#ffffff" : sheet.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                    }

                    HoverHandler { id: itemHover }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            sheet.selectedRegion = modelData;
                            sheet.dropdownOpen = false;
                        }
                    }
                }
            }
        }

        // Cancel button (x=363, y=85, w=72, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 363
            y: 85
            width: 72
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
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Add button (x=447, y=85, w=72, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 447
            y: 85
            width: 72
            height: 24
            radius: 7
            color: addArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Add")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: addArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.dropdownOpen
        target: card
    }
}
