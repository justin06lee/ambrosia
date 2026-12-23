import QtQuick
import Ambrosia

// Accessibility Voice Control Commands sheet (CommandCustomizationView, 593x362).
// Pixel-matched against macOS 27.3 SpeechObjects/DictationServices (CommandCustomizationView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 593
    implicitHeight: 362
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var commands: []
    property int selectedIndex: -1

    signal doneClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color searchFill: dark ? "#171717" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#777777"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"

    Rectangle {
        x: 15; y: 19; width: 236; height: 26; radius: 13
        color: root.searchFill
        border.width: 1; border.color: root.searchBorder

        Canvas {
            id: cmdSearchIcon
            x: 8; y: 6; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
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
        x: 16; y: 52; width: 234; height: 253
        color: root.tblBorder

        Rectangle {
            x: 1; y: 1; width: 232; height: 251
            color: root.tblFill
            clip: true

            ListView {
                anchors.fill: parent
                model: root.commands
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: 232; height: 22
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
        x: 258; y: 20; width: 315; height: 285; radius: 10
        color: root.cardFill
    }

    Rectangle {
        x: 517; y: 319; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
