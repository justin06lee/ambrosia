import QtQuick
import Ambrosia

// Speech / Accessibility Select Voices sheet (VoiceCustomization, 444x403).
// Pixel-matched against macOS 26 SpeechObjects.framework (VoiceCustomization.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 444
    implicitHeight: 403
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var voices: []
    property bool canConfirm: false

    signal playClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color btnDisFill: dark ? "#262626" : "#ececec"
    readonly property color btnDisText: dark ? "#636363" : "#a6a6a6"
    readonly property color searchFill: dark ? "#161616" : "#ffffff"
    readonly property color searchBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderColor: dark ? "#6f6f6f" : "#9c9c9c"
    readonly property color emptyColor: dark ? "#515151" : "#b3b3b3"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 20; y: 24; width: 110
        text: "Select voices:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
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
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.placeholderColor.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round";
                ctx.beginPath(); ctx.arc(5.5, 5.5, 4, 0, Math.PI * 2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(8.5, 8.5); ctx.lineTo(12, 12); ctx.stroke();
            }
        }

        TextInput {
            x: 25; width: parent.width - 33; anchors.verticalCenter: parent.verticalCenter
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText
            clip: true
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "Search"
                font.family: Theme.uiFont; font.pixelSize: 12; color: root.placeholderColor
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
                        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
                    }
                }
            }
        }
    }

    Rectangle {
        x: 20; y: 359; width: 70; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Play"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.playClicked() }
    }

    Rectangle {
        x: 272; y: 359; width: 70; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 354; y: 359; width: 70; height: 24; radius: 6
        color: root.canConfirm ? root.btnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.canConfirm ? root.btnText : root.btnDisText
        }
        MouseArea {
            anchors.fill: parent; enabled: root.canConfirm
            onClicked: root.okClicked()
        }
    }
}
