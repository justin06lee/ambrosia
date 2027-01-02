import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ New Calendar Subscription… (⌥⌘S), pixel-matched to macOS 27.3 Calendar's
// Subscribe.nib (539×133 pt modal sheet: bold heading, "Calendar URL:" field
// with https://example.com/calendar.ics placeholder, live "Checking URL…"
// progress status, Cancel and primary blue Subscribe buttons).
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
    implicitHeight: 133
    property bool checking: false
    property string errorText: ""
    property var activeXhr: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : btnFace
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"

    function abortPending() {
        if (activeXhr) {
            const old = activeXhr;
            activeXhr = null;
            try { old.abort(); } catch (e) {}
        }
    }

    function open(initialUrl) {
        abortPending();
        urlInput.text = initialUrl ? String(initialUrl) : "";
        checking = false;
        errorText = "";
        visible = true;
        urlInput.forceActiveFocus();
        if (urlInput.text !== "")
            urlInput.selectAll();
    }

    function dismiss() {
        abortPending();
        checking = false;
        errorText = "";
        visible = false;
    }

    function hostLabel(normalizedUrl) {
        const authority = normalizedUrl.replace(/^https?:\/\//i, "").split(/[/?#]/)[0];
        const bare = authority.indexOf("@") >= 0 ? authority.slice(authority.lastIndexOf("@") + 1) : authority;
        return bare || "Subscribed Calendar";
    }

    function encodeBasicAuth(user, pass) {
        const raw = String(user) + ":" + String(pass || "");
        try {
            return Qt.btoa(raw);
        } catch (e) {
            let utf8 = "";
            const enc = encodeURIComponent(raw);
            for (let i = 0; i < enc.length; i++) {
                if (enc[i] === "%" && i + 2 < enc.length) {
                    utf8 += String.fromCharCode(parseInt(enc.slice(i + 1, i + 3), 16));
                    i += 2;
                } else {
                    utf8 += enc[i];
                }
            }
            return Qt.btoa(utf8);
        }
    }

    function subscribe(authUser, authPass) {
        const raw = urlInput.text.trim();
        if (raw === "" || checking) return;
        const normalized = raw.replace(/^webcals?:\/\//i, "https://");
        if (!/^https?:\/\/[^\s]+$/i.test(normalized)) {
            errorText = qsTr("Enter an http://, https://, or webcal:// URL.");
            return;
        }
        abortPending();
        checking = true;
        errorText = "";
        const xhr = new XMLHttpRequest();
        activeXhr = xhr;
        try {
            xhr.open("GET", normalized);
        } catch (e) {
            activeXhr = null;
            checking = false;
            errorText = qsTr("Invalid calendar subscription URL.");
            return;
        }
        if (authUser)
            xhr.setRequestHeader("Authorization", "Basic " + encodeBasicAuth(authUser, authPass));
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (sheet.activeXhr !== xhr) return;
            sheet.activeXhr = null;
            checking = false;
            const body = xhr.responseText || "";
            if (xhr.status >= 200 && xhr.status < 300 && body.length > 0 && body.length <= (16 << 20) && body.indexOf("BEGIN:VCALENDAR") >= 0) {
                visible = false;
                const host = hostLabel(normalized);
                if (sheet.window && sheet.window.takeIn)
                    sheet.window.takeIn([{ name: host, text: body, subscriptionUrl: normalized }]);
            } else if ((xhr.status === 401 || xhr.status === 403) && sheet.window && sheet.window.askAuth) {
                const host = hostLabel(normalized);
                sheet.window.askAuth(
                    qsTr("Authentication failed for calendar"),
                    qsTr("“%1” rejected your login or password.").arg(host),
                    (u, p) => sheet.subscribe(u, p)
                );
            } else if (body.length > (16 << 20)) {
                errorText = qsTr("Calendar feed is too large.");
            } else {
                errorText = qsTr("Unable to read calendar feed from URL.");
            }
        };
        xhr.onerror = function() {
            if (sheet.activeXhr !== xhr) return;
            sheet.activeXhr = null;
            checking = false;
            errorText = qsTr("Unable to reach calendar server.");
        };
        xhr.send();
    }

    anchors.fill: parent
    visible: false

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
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

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 539
        height: 133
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

        // Heading: x=20, y=20.5, 14 pt Bold
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 499
            text: qsTr("Enter the URL of the calendar you want to subscribe to.")
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: 700
            font.variableAxes: ({ opsz: 14 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Calendar URL:" label: x=20, y=49.5, 13 pt Regular
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 49.5
            text: qsTr("Calendar URL:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // URL TextField: x=114, y=44, w=406, h=26, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 114; y: 44; width: 406; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim

            Text {
                visible: urlInput.text === ""
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: "https://example.com/calendar.ics"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }

            TextInput {
                id: urlInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: TextInput.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.subscribe(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.subscribe(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; subUrlMenu.open(); }
                }
                Platform.Menu {
                    id: subUrlMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: urlInput.canUndo; onTriggered: urlInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: urlInput.canRedo; onTriggered: urlInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: urlInput.selectedText.length > 0; onTriggered: urlInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: urlInput.selectedText.length > 0; onTriggered: urlInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: urlInput.canPaste; onTriggered: urlInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: urlInput.text.length > 0; onTriggered: urlInput.selectAll() }
                }
            }
        }

        // Status / error text: x=100, y=87.5 in matchNib; full left width when live error is shown
        Text {
            visible: sheet.checking || sheet.errorText !== ""
            anchors.left: parent.left
            anchors.leftMargin: (!sheet.matchNib && sheet.errorText !== "") ? 20 : 100
            y: (!sheet.matchNib && sheet.errorText !== "") ? 88 : 87.5
            width: (!sheet.matchNib && sheet.errorText !== "") ? 309 : 230
            wrapMode: (!sheet.matchNib && sheet.errorText !== "") ? Text.WordWrap : Text.NoWrap
            maximumLineCount: (!sheet.matchNib && sheet.errorText !== "") ? 2 : 1
            elide: Text.ElideRight
            text: sheet.checking ? (sheet.matchNib ? "Checking URL..." : qsTr("Checking URL…")) : sheet.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: (!sheet.matchNib && sheet.errorText !== "") ? 11 : 13
            font.variableAxes: ({ opsz: (!sheet.matchNib && sheet.errorText !== "") ? 11 : 13 })
            color: sheet.errorText !== "" ? "#ff453a" : sheet.ink
            renderType: Text.NativeRendering
        }

        // Cancel button: x=337, y=89, w=85, h=24, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 337; y: 89; width: 85; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Subscribe button: x=434, y=89, w=85, h=24, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 434; y: 89; width: 85; height: 24; radius: 7
            color: subMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.btnPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Subscribe")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: subMa
                anchors.fill: parent
                onClicked: sheet.subscribe()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
