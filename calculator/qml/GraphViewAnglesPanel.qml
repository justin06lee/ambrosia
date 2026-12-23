import QtQuick
import Ambrosia

// Grapher 3D View Angles inspector pane, pixel-matched to macOS 27.3
// Grapher.app ViewAngles.nib (214×246 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 214
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var presets: []
    property string deltaX: ""
    onDeltaXChanged: if (deltaXField.text !== deltaX) deltaXField.text = deltaX
    property string deltaY: ""
    onDeltaYChanged: if (deltaYField.text !== deltaY) deltaYField.text = deltaY
    property string deltaZ: ""
    onDeltaZChanged: if (deltaZField.text !== deltaZ) deltaZField.text = deltaZ
    property string phi: ""
    onPhiChanged: if (phiField.text !== phi) phiField.text = phi
    property string theta: ""
    onThetaChanged: if (thetaField.text !== theta) thetaField.text = theta
    property string psi: ""
    onPsiChanged: if (psiField.text !== psi) psiField.text = psi
    property string zoom: ""
    onZoomChanged: if (zoomField.text !== zoom) zoomField.text = zoom

    signal newPresetClicked()
    signal modifyPresetClicked()
    signal renamePresetClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    // Saved view presets list well (5,5 204×103)
    Rectangle {
        x: 5; y: 5; width: 204; height: 103
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
        clip: true
        ListView {
            anchors.fill: parent; anchors.margins: 1
            model: root.presets
            delegate: Item {
                width: ListView.view.width; height: 20
                Text {
                    x: 6; anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                }
            }
        }
    }

    // Small action buttons: New | Modify | Rename (y=115, h=20, r=5)
    Rectangle {
        x: 5; y: 115; width: 62.5; height: 20; radius: 5
        color: newMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "New"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: newMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.newPresetClicked() }
    }
    Rectangle {
        x: 75.5; y: 115; width: 63; height: 20; radius: 5
        color: modMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Modify"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: modMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.modifyPresetClicked() }
    }
    Rectangle {
        x: 146.5; y: 115; width: 62.5; height: 20; radius: 5
        color: renMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Rename"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: renMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renamePresetClicked() }
    }

    // Separator (5,141.5 204×1)
    Rectangle { x: 5; y: 141.5; width: 204; height: 1; color: root.sepColor }

    component SmallField: Rectangle {
        property alias text: inp.text
        height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: inp
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    // Left column: ∆x, ∆y, ∆z
    Text { x: 7; y: 153; width: 19; height: 14; text: "∆x:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: deltaXField; x: 29; y: 148; width: 72.5; text: root.deltaX; onTextChanged: root.deltaX = text }

    Text { x: 7; y: 175; width: 19; height: 14; text: "∆y:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: deltaYField; x: 29; y: 170; width: 72.5; text: root.deltaY; onTextChanged: root.deltaY = text }

    Text { x: 7; y: 197; width: 19; height: 14; text: "∆z:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: deltaZField; x: 29; y: 192; width: 72.5; text: root.deltaZ; onTextChanged: root.deltaZ = text }

    // Right column: φ, θ, ψ
    Text { x: 114; y: 153; width: 15; height: 14; text: "φ:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: phiField; x: 132; y: 148; width: 77; text: root.phi; onTextChanged: root.phi = text }

    Text { x: 114; y: 175; width: 15; height: 14; text: "θ:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: thetaField; x: 132; y: 170; width: 77; text: root.theta; onTextChanged: root.theta = text }

    Text { x: 114; y: 197; width: 15; height: 14; text: "ψ:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: psiField; x: 132; y: 192; width: 77; text: root.psi; onTextChanged: root.psi = text }

    // Bottom Zoom row
    Text { x: 58; y: 223; width: 35.5; height: 14; horizontalAlignment: Text.AlignRight; text: "Zoom:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: zoomField; x: 100.5; y: 218; width: 55; text: root.zoom; onTextChanged: root.zoom = text }
}
