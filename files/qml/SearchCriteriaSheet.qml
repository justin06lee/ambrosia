import QtQuick
import Ambrosia

// Finder Search Attributes ("Other…") sheet (643x393 pt, measured offscreen
// from macOS 26 Finder.app SearchCriteriaSheet.nib).
Item {
    id: root

    property bool dark: false
    property string query: ""
    property var attributes: []

    signal accepted(var attributes)
    signal cancelled()

    implicitWidth: 643
    implicitHeight: 393

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: dark ? "#333333" : "#c8c8c8"
    readonly property color searchGlyph: dark ? "#9a9a9a" : "#767676"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRim: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#2e2e2e" : "#ffffff"
    readonly property color colTick: dark ? "#424242" : "#e5e5e5"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 17
            text: "Select a search attribute:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Rounded pill search field (439, 12, 185x26, r=13)
        Rectangle {
            x: 439; y: 12
            width: 185; height: 26
            radius: 13
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim

            Canvas {
                x: 8; y: 6
                width: 14; height: 14
                property color s: root.searchGlyph
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s;
                    c.lineWidth = 1.4;
                    c.lineCap = "round";
                    c.beginPath();
                    c.arc(5.5, 5.5, 4.2, 0, Math.PI * 2);
                    c.moveTo(8.8, 8.8);
                    c.lineTo(12.2, 12.2);
                    c.stroke();
                }
            }

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 26
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                text: root.query
                onTextEdited: root.query = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
                clip: true
            }
        }

        // Search attributes table (20, 49, 603x280)
        Rectangle {
            x: 20; y: 49
            width: 603; height: 280
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim

            Text { x: 11; y: 8; text: "Attribute"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 162; y: 8; text: "Description"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 519; y: 8; text: "In Menu"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }

            // Column ticks (176, 523, 600 in window => 156, 503, 580 inside box)
            Repeater {
                model: [156, 503, 580]
                delegate: Rectangle {
                    required property real modelData
                    x: modelData; y: 7
                    width: 1; height: 16
                    color: root.colTick
                }
            }

            Rectangle { x: 1; y: 28; width: 601; height: 1; color: root.hdrSep }
            Rectangle { visible: root.dark; x: 1; y: 29; width: 601; height: 0.5; color: root.hdrSubSep }

            ListView {
                x: 1; y: 30; width: 601; height: 249; clip: true
                model: root.attributes
                delegate: Item {
                    required property var modelData
                    width: ListView.view.width; height: 22
                    Text { x: 10; width: 140; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.name || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                    Text { x: 161; width: 336; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.description || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                }
            }
        }

        Rectangle {
            x: 479; y: 349; width: 66; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 557; y: 349; width: 66; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.attributes) }
        }
    }
}
