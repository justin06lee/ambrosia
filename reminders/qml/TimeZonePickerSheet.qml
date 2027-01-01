import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Reminders Time Zone Picker sheet, pixel-matched to macOS 27.3 Reminders'
// TTRMTimeZonePickerSheet.nib (692×421 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string selectedTimeZone: "Pacific Standard Time"
    property string selectedCity: "Cupertino — United States"
    onSelectedCityChanged: if (remCityInput.text !== selectedCity) remCityInput.text = selectedCity
    property var cities: [
        { city: "Cupertino — United States", tz: "Pacific Standard Time", x: 0.16, y: 0.38 },
        { city: "New York — United States", tz: "Eastern Standard Time", x: 0.28, y: 0.36 },
        { city: "London — United Kingdom", tz: "Greenwich Mean Time", x: 0.48, y: 0.28 },
        { city: "Paris — France", tz: "Central European Time", x: 0.50, y: 0.31 },
        { city: "Tokyo — Japan", tz: "Japan Standard Time", x: 0.85, y: 0.39 },
        { city: "Seoul — South Korea", tz: "Korea Standard Time", x: 0.82, y: 0.38 },
        { city: "Sydney — Australia", tz: "Australian Eastern Daylight Time", x: 0.89, y: 0.78 },
    ]
    property bool dropdownOpen: false
    property bool searching: matchNib
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboPillFill: dark ? "#343434" : "#ededed"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(currentTz, cb) {
        if (currentTz)
            selectedTimeZone = currentTz;
        dropdownOpen = false;
        onAccept = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        dropdownOpen = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const tz = selectedTimeZone;
        const city = selectedCity;
        dismiss();
        if (cb) cb(tz, city);
    }

    implicitWidth: 692
    implicitHeight: 421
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
        MouseArea { anchors.fill: parent; onClicked: sheet.dropdownOpen = false }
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
        width: 692
        height: 421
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

        // 64×64 icon slot (20, 15)
        Canvas {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 15; width: 64; height: 64
            onPaint: {
                const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = "#3ba9ea";
                c.beginPath(); c.roundedRect(3, 8, 58, 44, 6, 6); c.fill();
                c.beginPath(); c.roundedRect(3, 4, 24, 14, 5, 5); c.fill();
                const g = c.createLinearGradient(0, 14, 0, 56);
                g.addColorStop(0, "#75cffb"); g.addColorStop(1, "#4cb7f1");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 14, 58, 42, 6, 6); c.fill();
            }
        }

        // Bold 13pt heading (NSTextField x=89 + 2pt = 91, y=15.5, w=581, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 91; y: 15.5; width: 581; height: 16
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Select a new time zone.")
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // 11pt instruction (x=91, y=39, w=581, h=14)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 91; y: 39; width: 581; height: 14
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Click on your part of the world, and then choose a city from the pop-up menu.")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Live world time-zone band selector (x=92, y=61, w=580, h=245)
        Rectangle {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 92; y: 61; width: 580; height: 245; radius: 6
            color: sheet.dark ? "#172536" : "#d8e9fa"
            border.width: 1; border.color: sheet.dark ? "#2c3d52" : "#b4cfe8"
            clip: true

            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                Repeater {
                    model: sheet.cities
                    Rectangle {
                        required property var modelData
                        anchors.left: parent.left
                        anchors.leftMargin: Math.round(modelData.x * parent.width) - 5
                        y: Math.round(modelData.y * parent.height) - 5
                        width: 10; height: 10; radius: 5
                        color: sheet.selectedCity === modelData.city ? "#ff3b30" : (sheet.dark ? "#5ac8fa" : "#017aff")
                        border.width: 1.5; border.color: "#ffffff"
                        MouseArea {
                            anchors.fill: parent; anchors.margins: -6
                            onClicked: {
                                sheet.selectedCity = modelData.city;
                                sheet.selectedTimeZone = modelData.tz;
                            }
                        }
                    }
                }
            }
        }

        // Time zone: (x=208, y=314.5, w=76.5, AlignRight) + value (x=293, y=314.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 208; y: 314.5; width: 76.5; height: 16
            text: qsTr("Time zone:"); color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 293; y: 314.5; width: 238; height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.selectedTimeZone; color: sheet.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Closest city: (x=208, y=338.5, w=76.5, AlignRight) + ComboBox (292, 333, 240, 26)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 208; y: 338.5; width: 76.5; height: 16
            text: qsTr("Closest city:"); color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 292; y: 333; width: 240; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim

            TextInput {
                id: remCityInput
                anchors.left: parent.left; anchors.leftMargin: 7; y: 1.5; width: parent.width - 35; height: parent.height - 2
                horizontalAlignment: TextInput.AlignLeft
                text: sheet.selectedCity; onTextChanged: sheet.selectedCity = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; remCityMenu.open(); }
                }
                Platform.Menu {
                    id: remCityMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: remCityInput.canUndo; onTriggered: remCityInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: remCityInput.canRedo; onTriggered: remCityInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: remCityInput.selectedText.length > 0; onTriggered: remCityInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: remCityInput.selectedText.length > 0; onTriggered: remCityInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: remCityInput.canPaste; onTriggered: remCityInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: remCityInput.text.length > 0; onTriggered: remCityInput.selectAll() }
                }
            }

            // Inner dropdown pill (212.5, 4, 23.5×17.5, radius=4)
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 212.5; y: 4; width: 23.5; height: 17.5; radius: 4
                color: comboA.pressed ? sheet.ctrlPressed : sheet.comboPillFill
                Canvas {
                    anchors.left: parent.left; anchors.leftMargin: 7; y: 5.5; width: 10; height: 6
                    property color ink: sheet.btnInk
                    onInkChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.75; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(1.2, 1.2); c.lineTo(4.7, 4.7); c.lineTo(8.2, 1.2); c.stroke();
                    }
                }
                MouseArea { id: comboA; anchors.fill: parent; onClicked: sheet.dropdownOpen = !sheet.dropdownOpen }
            }
        }

        // City lookup spinner beside combo box (x=539, y=338.5, 15×15)
        Canvas {
            visible: sheet.searching
            anchors.left: parent.left; anchors.leftMargin: 539; y: 338.5; width: 15; height: 15
            property bool darkMode: sheet.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); if (!c) return;
                c.clearRect(0, 0, width, height);
                c.lineCap = "round"; c.lineWidth = 1.6;
                const shades = darkMode
                    ? ["#6d6c6c", "#5d5c5c", "#515050", "#464545", "#3d3c3c", "#353434", "#2f2e2e", "#2b2a2a"]
                    : ["#bdbdbd", "#c9c9c9", "#d4d4d4", "#dfdfdf", "#e7e7e7", "#eeeeee", "#f3f3f3", "#f7f7f7"];
                for (let i = 0; i < 8; i++) {
                    const ang = (-Math.PI / 2) + i * (Math.PI / 4);
                    c.strokeStyle = shades[(8 - i) % 8];
                    c.beginPath();
                    c.moveTo(7.5 + Math.cos(ang) * 3.4, 7.5 + Math.sin(ang) * 3.4);
                    c.lineTo(7.5 + Math.cos(ang) * 6.4, 7.5 + Math.sin(ang) * 6.4);
                    c.stroke();
                }
            }
        }

        // City dropdown popup
        Rectangle {
            visible: sheet.dropdownOpen
            anchors.left: parent.left; anchors.leftMargin: 293; y: 361; width: 238; height: Math.min(sheet.cities.length * 24 + 8, 148)
            radius: 7; color: sheet.dark ? "#2a2a2a" : "#ffffff"; border.width: 1; border.color: sheet.fieldRim; z: 20
            ListView {
                anchors.fill: parent; anchors.margins: 4; clip: true
                model: sheet.cities
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width; height: 24; radius: 4
                    color: hov.hovered ? "#017aff" : "transparent"
                    Text {
                        anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                        horizontalAlignment: Text.AlignLeft
                        text: modelData.city; color: hov.hovered ? "#ffffff" : sheet.labelInk
                        font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
                    }
                    HoverHandler { id: hov }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            sheet.selectedCity = modelData.city;
                            sheet.selectedTimeZone = modelData.tz;
                            sheet.dropdownOpen = false;
                        }
                    }
                }
            }
        }

        // Cancel (515, 378, 72×24)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left; anchors.leftMargin: 515; y: 378; width: 72; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : 0
            border.color: "#017aff"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK (599, 378, 72×24)
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left; anchors.leftMargin: 599; y: 378; width: 72; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: okA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : 0
            border.color: "#017aff"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.dropdownOpen
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet.dropdownOpen) sheet.dropdownOpen = false; else dismiss(); }
}
