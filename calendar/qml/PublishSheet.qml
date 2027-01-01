import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ Publish Calendar…, pixel-matched to macOS 27.3 Calendar's
// Publish.nib (531×297 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 531
    implicitHeight: 297

    property bool autoPublish: false
    property bool publishAlerts: false
    property bool publishTitlesNotes: true
    property bool publishAttachments: false

    signal published(string name, string baseUrl, string login, string password, var options)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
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
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"

    function open(defaultName) {
        nameInput.text = defaultName || "";
        urlInput.text = "";
        loginInput.text = "";
        pwInput.text = "";
        autoPublish = false;
        publishAlerts = false;
        publishTitlesNotes = true;
        publishAttachments = false;
        visible = true;
        Qt.callLater(() => nameInput.forceActiveFocus());
    }

    function dismiss() {
        pwInput.text = "";
        visible = false;
    }

    function submit() {
        sheet.published(
            nameInput.text.trim(),
            urlInput.text.trim(),
            loginInput.text.trim(),
            pwInput.text,
            {
                autoPublish: autoPublish,
                publishAlerts: publishAlerts,
                publishTitlesNotes: publishTitlesNotes,
                publishAttachments: publishAttachments
            }
        );
        dismiss();
    }

    anchors.fill: parent
    visible: false
    z: 45
    onVisibleChanged: if (!visible) { pwInput.text = ""; }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: pubMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(pubMenu.targetField && pubMenu.targetField.selectedText.length > 0 && pubMenu.targetField.echoMode !== TextInput.Password && pubMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: pubMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(pubMenu.targetField && pubMenu.targetField.selectedText.length > 0 && pubMenu.targetField.echoMode !== TextInput.Password && pubMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: pubMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(pubMenu.targetField && pubMenu.targetField.canPaste); onTriggered: pubMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(pubMenu.targetField && pubMenu.targetField.text.length > 0); onTriggered: pubMenu.targetField.selectAll() }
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
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component CheckBoxRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
            color: cb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Canvas {
                visible: cb.checked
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
            anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 531
        height: 297
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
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

        // Bold heading: Publish calendar (x=20, y=20.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 491
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Publish calendar")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Row 1: Publish calendar as:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 43.5; width: 208.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Publish calendar as:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 232; y: 43; width: 280; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim
            Text {
                visible: nameInput.text.length === 0
                anchors.left: parent.left; anchors.leftMargin: 7; anchors.right: parent.right; anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: qsTr("Calendar name")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: urlInput
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pubMenu.targetField = nameInput; pubMenu.open(); }
                }
            }
        }

        // Row 2: Base URL:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 74.5; width: 208.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Base URL:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 232; y: 74; width: 280; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim
            Text {
                visible: urlInput.text.length === 0
                anchors.left: parent.left; anchors.leftMargin: 7; anchors.right: parent.right; anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: "https://www.example.com/folder/"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }
            TextInput {
                id: urlInput
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: loginInput
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pubMenu.targetField = urlInput; pubMenu.open(); }
                }
            }
        }

        // Row 3: Login:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 105.5; width: 208.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Login:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 232; y: 105; width: 280; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: loginInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: loginInput
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: pwInput
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pubMenu.targetField = loginInput; pubMenu.open(); }
                }
            }
        }

        // Row 4: Password:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; y: 136.5; width: 208.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Password:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 232; y: 136; width: 280; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pubMenu.targetField = pwInput; pubMenu.open(); }
                }
            }
        }

        // 2×2 Checkboxes
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 173; width: 210
            label: qsTr("Publish changes automatically")
            checked: sheet.autoPublish
            onToggled: sheet.autoPublish = !sheet.autoPublish
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 245.5; y: 173; width: 145
            label: qsTr("Publish alerts")
            checked: sheet.publishAlerts
            onToggled: sheet.publishAlerts = !sheet.publishAlerts
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 199; width: 210
            label: qsTr("Publish titles and notes")
            checked: sheet.publishTitlesNotes
            onToggled: sheet.publishTitlesNotes = !sheet.publishTitlesNotes
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 245.5; y: 199; width: 160
            label: qsTr("Publish attachments")
            checked: sheet.publishAttachments
            onToggled: sheet.publishAttachments = !sheet.publishAttachments
        }

        // Bottom buttons: Cancel & Publish
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 355; y: 253; width: 72; height: 24; radius: 7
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
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 439; y: 253; width: 72; height: 24; radius: 7
            color: pubMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Publish")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: pubMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
