import QtQuick
import Ambrosia

// Speech / Accessibility Select Voices sheet (VoiceCustomization, 444x403).
// Pixel-matched against macOS 27.3 SpeechObjects.framework (VoiceCustomization.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 444
    implicitHeight: 403
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var voices: []
    property bool canConfirm: false

    signal playClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedFill: dark ? "#4c4b4b" : "#dedede"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisText: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color searchFill: dark ? "#181818" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#adadad" : "#8a8a8a"
    readonly property color iconColor: dark ? "#a8a8a8" : "#808080"
    readonly property color emptyColor: dark ? "#8e8e8e" : "#9e9e9e"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 20; y: 24; width: 110
        text: "Select voices:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); font.weight: Font.Bold
        color: root.labelText
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 248; y: 19; width: 173; height: 26; radius: 13
        color: root.searchFill
        border.width: 1; border.color: root.searchBorder

        Canvas {
            id: searchIcon
            x: 8; y: 6; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.iconColor.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round";
                ctx.beginPath(); ctx.arc(5.5, 5.5, 4, 0, Math.PI * 2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(8.5, 8.5); ctx.lineTo(12, 12); ctx.stroke();
            }
        }

        TextInput {
            x: 25; width: parent.width - 33; anchors.verticalCenter: parent.verticalCenter
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); color: root.labelText
            renderType: Text.NativeRendering
            clip: true
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "Search"
                font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); color: root.placeholderColor
                renderType: Text.NativeRendering
            }
        }
    }

    Rectangle {
        x: 20; y: 52; width: 404; height: 277
        color: root.tblBorder

        Rectangle {
            x: 1; y: 1; width: 402; height: 275
            color: root.tblFill
            clip: true

            Text {
                visible: root.voices.length === 0
                x: 0; y: 129.5; width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "No Results Found"
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.emptyColor
                renderType: Text.NativeRendering
            }

            ListView {
                anchors.fill: parent
                visible: root.voices.length > 0
                model: root.voices
                delegate: Item {
                    required property var modelData
                    width: 402; height: 22
                    Text {
                        x: 10; anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.labelText
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    Rectangle {
        x: 20; y: 359; width: 70; height: 24; radius: 6
        color: playMa.pressed ? root.btnPressedFill : root.btnFill
        Text { anchors.centerIn: parent; text: "Play"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnText; renderType: Text.NativeRendering }
        MouseArea { id: playMa; anchors.fill: parent; onClicked: root.playClicked() }
    }

    Rectangle {
        x: 272; y: 359; width: 70; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnText; renderType: Text.NativeRendering }
        MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 354; y: 359; width: 70; height: 24; radius: 6
        color: root.canConfirm ? (okMa.pressed ? root.btnPressedFill : root.btnFill) : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.canConfirm ? root.btnText : root.btnDisText
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: okMa
            anchors.fill: parent; enabled: root.canConfirm
            onClicked: root.okClicked()
        }
    }
}
