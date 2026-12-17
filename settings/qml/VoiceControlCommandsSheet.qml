import QtQuick
import Ambrosia

// Accessibility Voice Control Commands sheet (CommandCustomizationView, 593x362).
// Pixel-matched against macOS 26 SpeechObjects.framework (CommandCustomizationView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 593
    implicitHeight: 362
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var commands: []
    property int selectedIndex: -1

    signal doneClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color searchFill: dark ? "#161616" : "#ffffff"
    readonly property color searchBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderColor: dark ? "#6f6f6f" : "#9c9c9c"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"

    Rectangle {
        x: 15; y: 19; width: 239; height: 26; radius: 13
        color: root.searchFill
        border.width: 1; border.color: root.searchBorder

        Canvas {
            id: cmdSearchIcon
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
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
            clip: true
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "Search"
                font.family: Theme.uiFont; font.pixelSize: 13; color: root.placeholderColor
            }
        }
    }

    Rectangle {
        x: 16; y: 52; width: 237; height: 253
        color: root.tblBorder

        Rectangle {
            x: 1; y: 1; width: 235; height: 251
            color: root.tblFill
            clip: true

            ListView {
                anchors.fill: parent
                model: root.commands
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: 235; height: 22
                    color: root.selectedIndex === index
                           ? (root.dark ? "#1b59b5" : "#0063e1")
                           : "transparent"
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        font.family: Theme.uiFont; font.pixelSize: 13
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    Rectangle {
        x: 261; y: 20; width: 312; height: 285; radius: 10
        color: root.cardFill
    }

    Rectangle {
        x: 517; y: 319; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
