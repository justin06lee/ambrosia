import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ New Calendar Subscription… (⌥⌘S), pixel-matched to macOS 27.3 Calendar's
// Subscribe.nib (539×133 pt modal sheet: bold heading, "Calendar URL:" field
// with https://example.com/calendar.ics placeholder, live "Checking URL…"
// progress status, Cancel and primary blue Subscribe buttons).
Item {
    id: sheet

    property var window: null
    property bool matchNib: false
    property alias cardItem: card
    property bool checking: false
    property string errorText: ""

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: Theme.dark ? "#4b4a4a" : "#dcdcdc"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color placeholderInk: Theme.dark ? "#adadad" : "#898989"

    function open() {
        urlInput.text = "";
        checking = false;
        errorText = "";
        visible = true;
        urlInput.forceActiveFocus();
    }

    function dismiss() {
        checking = false;
        errorText = "";
        visible = false;
    }

    function subscribe(authUser, authPass) {
        const raw = urlInput.text.trim();
        if (raw === "" || checking) return;
        const normalized = raw.replace(/^webcal:\/\//i, "https://");
        checking = true;
        errorText = "";
        const xhr = new XMLHttpRequest();
        xhr.open("GET", normalized);
        if (authUser)
            xhr.setRequestHeader("Authorization", "Basic " + Qt.btoa(authUser + ":" + (authPass || "")));
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            checking = false;
            if (xhr.status >= 200 && xhr.status < 300 && xhr.responseText && xhr.responseText.indexOf("BEGIN:VCALENDAR") >= 0) {
                visible = false;
                if (sheet.window && sheet.window.takeIn)
                    sheet.window.takeIn([xhr.responseText]);
            } else if ((xhr.status === 401 || xhr.status === 403) && sheet.window && sheet.window.askAuth) {
                const host = normalized.replace(/^https?:\/\//i, "").split("/")[0];
                sheet.window.askAuth(
                    "Authentication failed for calendar",
                    "“" + host + "” rejected your login or password.",
                    (u, p) => sheet.subscribe(u, p)
                );
            } else {
                errorText = "Unable to read calendar feed from URL.";
            }
        };
        xhr.onerror = function() {
            checking = false;
            errorText = "Unable to reach calendar server.";
        };
        xhr.send();
    }

    anchors.fill: parent
    visible: false

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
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
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Heading: x=20, y=20, 14 pt Bold
        Text {
            x: 20; y: 20; width: 499
            text: "Enter the URL of the calendar you want to subscribe to."
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Calendar URL:" label: x=20, y=49, 13 pt Regular
        Text {
            x: 20; y: 49
            text: "Calendar URL:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // URL TextField: x=114, y=44, w=406, h=26, radius=6
        Rectangle {
            x: 114; y: 44; width: 406; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim

            Text {
                visible: urlInput.text === ""
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                text: "https://example.com/calendar.ics"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }

            TextInput {
                id: urlInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.subscribe()
                Keys.onEnterPressed: sheet.subscribe()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Status / error text: x=100, y=89
        Text {
            visible: sheet.checking || sheet.errorText !== ""
            x: 100; y: 89; width: 230
            elide: Text.ElideRight
            text: sheet.checking ? "Checking URL…" : sheet.errorText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sheet.errorText !== "" ? "#ff453a" : sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // Cancel button: x=337, y=89, w=85, h=24, radius=6
        Rectangle {
            x: 337; y: 89; width: 85; height: 24; radius: 6
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Subscribe button: x=434, y=89, w=85, h=24, radius=6, #017aff
        Rectangle {
            x: 434; y: 89; width: 85; height: 24; radius: 6
            color: subMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "Subscribe"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 500
                color: "#ffffff"
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: subMa
                anchors.fill: parent
                onClicked: sheet.subscribe()
            }
        }
    }
}
