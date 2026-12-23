import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 SharingPrefsExtension.appex DeviceSettingsPhotosTabContent.nib (700x401).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string searchText: ""
    property string searchPlaceholder: "Search %@"

    signal searchEdited(string text)

    implicitWidth: 700
    implicitHeight: 401

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#9e9e9e" : "#777777"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Pill search field (19, 19, 662x26 r=13)
    Rectangle {
        x: 19; y: 19; width: 662; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        Canvas {
            id: srchIcon
            x: 7; y: 5.5; width: 16; height: 15
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.placeholderInk;
                ctx.lineWidth = 1.35; ctx.lineCap = "round";
                ctx.beginPath(); ctx.arc(6.8, 6.5, 4.3, 0, Math.PI * 2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(10.0, 9.7); ctx.lineTo(13.3, 13.0); ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { srchIcon.requestPaint(); } }
        }
        TextInput {
            id: srchInput
            x: 24; y: 5; width: parent.width - 34; height: 16
            text: root.searchText
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onTextEdited: { root.searchText = text; root.searchEdited(text); }
            Text {
                anchors.fill: parent
                visible: srchInput.text.length === 0
                text: root.searchPlaceholder
                font: srchInput.font; color: root.placeholderInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Top summary strip scroll view (20, 59, 660x21)
    Rectangle {
        x: 20; y: 59; width: 660; height: 21
        color: root.rowOdd
        border.width: 1; border.color: root.tblBorder
    }

    // Bottom alternating-row outline view (20, 79, 660x302, 19pt rows)
    Rectangle {
        x: 20; y: 79; width: 660; height: 302
        color: root.rowEven
        border.width: 1; border.color: root.tblBorder
        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            Repeater {
                model: 16
                delegate: Rectangle {
                    required property int index
                    x: 0; y: index * 19; width: parent.width; height: 19
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }
}
