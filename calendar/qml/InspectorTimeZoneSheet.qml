import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Inspector Time Zone city picker sheet, pixel-matched to macOS 27.3 Calendar's
// InspectorTimeZoneView.nib (230×114 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 230
    implicitHeight: 114

    property string cityText: matchNib ? "<NO LOC>" : ""
    property string resolvedZone: matchNib ? "<NO LOC>" : ""
    property var cityOptions: [
        "Cupertino, United States",
        "New York, United States",
        "London, United Kingdom",
        "Tokyo, Japan",
        "Seoul, South Korea",
        "Sydney, Australia"
    ]
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboBtnFill: dark ? "#343333" : "#ececec"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color spinnerInk: dark ? "#a0a0a0" : "#a6a6a6"

    function open(initial, cb) {
        cityText = initial || "";
        resolvedZone = initial || "";
        onAccept = cb || null;
        visible = true;
        cityInput.forceActiveFocus();
        cityInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const val = cityText;
        dismiss();
        if (cb)
            cb(val);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !tzCityPop.menuOpen
        onActivated: sheet.dismiss()
    }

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
        width: 230
        height: 114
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
        clip: true

        // Bold 13pt heading "Type a city name:" (20, 8.5, 170×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 8.5
            width: 170
            height: 16
            text: qsTr("Type a city name:")
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // 16×16 spinner indicator (194, 8)
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 194
            y: 8
            width: 16
            height: 16
            property bool dark: sheet.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = sheet.spinnerInk;
                c.lineWidth = 1.6;
                c.lineCap = "round";
                for (let i = 0; i < 8; i++) {
                    const a = (i * Math.PI) / 4 - Math.PI / 2;
                    const t = ((8 - i) % 8) / 7.0;
                    c.globalAlpha = 0.25 + 0.75 * (1.0 - t);
                    c.beginPath();
                    c.moveTo(8 + Math.cos(a) * 3.5, 8 + Math.sin(a) * 3.5);
                    c.lineTo(8 + Math.cos(a) * 6.8, 8 + Math.sin(a) * 6.8);
                    c.stroke();
                }
                c.globalAlpha = 1.0;
            }
        }

        // Small outer-rim ComboBox (19, 31, 192×22, r=6)
        Rectangle {
            id: tzComboBox
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 31
            width: 192
            height: 22
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: cityInput
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.right: parent.right
                anchors.rightMargin: 26
                y: -0.5
                height: parent.height
                text: sheet.cityText
                onTextEdited: {
                    sheet.cityText = text;
                    sheet.resolvedZone = text;
                }
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; inspTzMenu.open(); }
                }
                Platform.Menu {
                    id: inspTzMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: cityInput.canUndo; onTriggered: cityInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: cityInput.canRedo; onTriggered: cityInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: cityInput.selectedText.length > 0; onTriggered: cityInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: cityInput.selectedText.length > 0; onTriggered: cityInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: cityInput.canPaste; onTriggered: cityInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: cityInput.text.length > 0; onTriggered: cityInput.selectAll() }
                }
            }

            PopupButton {
                id: tzCityPop
                objectName: "calInspTzPopup"
                anchors.fill: parent
                opacity: 0
                activeFocusOnTab: false
                dark: sheet.dark
                accessibleLabel: qsTr("City timezone")
                items: sheet.cityOptions
                current: sheet.cityText
                onChosen: (v) => {
                    sheet.cityText = String(v || sheet.cityText);
                    sheet.resolvedZone = sheet.cityText;
                }
                onMenuOpenChanged: if (!menuOpen) cityInput.forceActiveFocus()
            }

            // Inner dropdown pill opening real PopupButton menu over the field
            Rectangle {
                id: tzDropBtn
                anchors.right: parent.right
                anchors.rightMargin: 4.5
                y: 4
                width: 19
                height: 14
                radius: 4
                color: sheet.comboBtnFill

                Canvas {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    property bool dark: sheet.dark
                    onDarkChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = sheet.btnInk;
                        c.lineWidth = 1.45;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(2.0, 3.3);
                        c.lineTo(5.0, 6.4);
                        c.lineTo(8.0, 3.3);
                        c.stroke();
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tzCityPop.open()
                }
            }
        }

        // Resolved timezone caption (20, 60.5, 190×14, 11pt)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 60.5
            width: 190
            height: 14
            text: sheet.resolvedZone
            color: sheet.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Small Cancel button (53, 83, 72×20, r=5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 53
            y: 83
            width: 72
            height: 20
            radius: 5
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Small OK button (133, 83, 72×20, r=5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 133
            y: 83
            width: 72
            height: 20
            radius: 5
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: 0
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: sheet.activeControls ? Font.DemiBold : Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!tzCityPop.menuOpen) dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: tzCityPop.menuOpen
        target: card
    }
}
