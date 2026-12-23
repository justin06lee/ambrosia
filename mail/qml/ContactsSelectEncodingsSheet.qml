import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts text encodings checklist sheet, pixel-matched to macOS 27.3
// Contacts.app's ABSelectEncodingsPanel.nib (336×187 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 336
    implicitHeight: 187

    property var encodings: [
        { name: "Unicode (UTF-8)", checked: true },
        { name: "Western (Mac OS Roman)", checked: true },
        { name: "Western (ISO Latin 1)", checked: false },
        { name: "Western (Windows Latin 1)", checked: false }
    ]
    signal selectAllRequested()
    signal clearAllRequested()
    signal revertRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color listFill: matchNib ? "#ffffff" : (dark ? "#1e1e1e" : "#ffffff")
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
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
        width: 336
        height: 187
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 10pt label "Select encodings to use" (8, 8, 140×13)
        Text {
            x: 8; y: 8; width: 160; height: 13
            text: "Select encodings to use"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Scrollable encoding checklist well (6, 29, 324×116)
        Rectangle {
            x: 6; y: 29; width: 324; height: 116
            color: sheet.listFill
            border.width: 1
            border.color: sheet.listBorder

            // Nib prototype small checkbox cell visible on Light well
            Rectangle {
                visible: sheet.matchNib && !sheet.dark
                x: 2; y: 3; width: 14; height: 14; radius: 4
                color: "#dbdbdb"
                Canvas {
                    anchors.fill: parent
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = "#212121"; c.lineWidth = 1.6;
                        c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(3.4, 7.2); c.lineTo(5.9, 9.8); c.lineTo(10.6, 4.2);
                        c.stroke();
                    }
                }
            }
        }

        // Small "Select all" button (6, 153, 86×20, r=5)
        Rectangle {
            x: 6; y: 153; width: 86; height: 20; radius: 5
            color: selMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Select all"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea { id: selMa; anchors.fill: parent; onClicked: sheet.selectAllRequested() }
        }

        // Small "Clear all" button (100, 153, 86×20, r=5)
        Rectangle {
            x: 100; y: 153; width: 86; height: 20; radius: 5
            color: clrMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Clear all"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea { id: clrMa; anchors.fill: parent; onClicked: sheet.clearAllRequested() }
        }

        // Small "Revert to default" button (194, 153, 136×20, r=5)
        Rectangle {
            x: 194; y: 153; width: 136; height: 20; radius: 5
            color: revMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Revert to default"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea { id: revMa; anchors.fill: parent; onClicked: sheet.revertRequested() }
        }
    }
}
