import QtQuick
import Ambrosia

// Preview Print Panel accessory pane (470x164 pt, measured offscreen from
// macOS 27.3 Preview.app PVPrintPanel.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool autoRotate: true
    property bool showNotes: true
    property bool scaleToFit: false
    property string scalePercent: ""
    property bool fillEntirePaper: false
    property string copiesPerPage: "16"
    property bool activeControls: false
    property bool matchNib: false

    implicitWidth: 470
    implicitHeight: 164

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e3e3e3" : "#343434"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color ctrlOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color ctrlDot: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color disOn: dark ? "#323131" : "#f2f2f2"
    readonly property color disOff: dark ? "#2e2d2d" : "#f6f6f6"
    readonly property color disDot: dark ? "#6d6d6d" : "#c3c3c3"

    component RadioRow: Item {
        id: rb
        property bool checked: false
        property bool rowEnabled: true
        property string label: ""
        signal clicked()
        height: 16; width: 190

        Rectangle {
            width: 16; height: 16; radius: 8
            color: rb.rowEnabled
                ? (rb.checked ? root.ctrlOn : root.ctrlOff)
                : (rb.checked ? root.disOn : root.disOff)
            Rectangle {
                visible: rb.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: rb.rowEnabled ? root.ctrlDot : root.disDot
            }
        }
        Text {
            x: 22; y: 0.5; height: 16
            text: rb.label
            color: rb.rowEnabled ? root.ink : root.disInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            enabled: rb.rowEnabled
            onClicked: rb.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Auto Rotate checkbox (15, 22)
        Item {
            x: 15; y: 22; width: 160; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: (!root.matchNib && root.autoRotate) ? root.ctrlOn : root.ctrlOff
                Canvas {
                    visible: !root.matchNib && root.autoRotate; anchors.fill: parent
                    property color g: root.ctrlDot; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0.5; height: 16; text: "Auto Rotate"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            MouseArea { anchors.fill: parent; onClicked: root.autoRotate = !root.autoRotate }
        }

        // Show Notes checkbox (224, 20) — hidden in image nib
        Item {
            visible: !root.matchNib
            x: 224; y: 20; width: 140; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.showNotes ? root.ctrlOn : root.ctrlOff
                Canvas {
                    visible: root.showNotes; anchors.fill: parent
                    property color g: root.ctrlDot; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0.5; height: 16; text: "Show Notes"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            MouseArea { anchors.fill: parent; onClicked: root.showNotes = !root.showNotes }
        }

        // Scale: radio (15, 55)
        RadioRow {
            x: 15; y: 55
            checked: !root.scaleToFit
            label: "Scale:"
            onClicked: root.scaleToFit = false
        }

        // Scale percent field (223, 47, 71x26, r=7)
        Rectangle {
            x: 223; y: 47; width: 71; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                enabled: !root.scaleToFit
                text: root.scalePercent; onTextEdited: root.scalePercent = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; clip: true
            }
        }

        // Scale to Fit: radio (15, 77)
        RadioRow {
            x: 15; y: 77
            checked: root.scaleToFit
            label: "Scale to Fit:"
            onClicked: root.scaleToFit = true
        }

        // Sub-radios under Scale to Fit (224, 77 & 95)
        RadioRow {
            x: 224; y: 77
            checked: root.matchNib ? false : !root.fillEntirePaper
            rowEnabled: root.scaleToFit
            label: "Print Entire Image"
            onClicked: root.fillEntirePaper = false
        }
        RadioRow {
            x: 224; y: 95
            checked: root.matchNib ? true : root.fillEntirePaper
            rowEnabled: root.scaleToFit
            label: "Fill Entire Paper"
            onClicked: root.fillEntirePaper = true
        }

        // Copies per page: label & popup
        Text {
            x: 15; y: 126.5
            text: "Copies per page:"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 224; y: 122; width: 124; height: 24; radius: 7
            color: root.btnBg
            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root.matchNib ? "" : root.copiesPerPage; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            Canvas {
                x: parent.width - 17; y: 6; width: 9; height: 12
                property color s: root.ctrlDot; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.75; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
        }
    }
}
