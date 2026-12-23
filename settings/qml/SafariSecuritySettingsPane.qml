import QtQuick
import Ambrosia

// Safari Security Settings pane (SecurityPreferences-view-652x94, 652x94pt).
// Measured against macOS 27.3 Safari SecurityPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 652
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool warnFraudulent: true
    property bool enableJavaScript: true

    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SecRow: Item {
        id: row
        property real labelX: 125.5
        property real labelWidth: 105
        property string sectionLabel: ""
        property string checkLabel: ""
        property bool checked: true
        signal toggled(bool value)

        x: 0
        width: 652
        height: 16

        Text {
            x: row.labelX
            y: 0
            width: row.labelWidth
            height: 16
            text: row.sectionLabel
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }

        Rectangle {
            x: 236.5
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: row.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: secCheckCanvas
                anchors.fill: parent
                visible: row.checked
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 259
            y: 0
            height: 16
            text: row.checkLabel
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }

        MouseArea {
            x: 236.5
            y: -2
            width: 280
            height: 20
            onClicked: row.toggled(!row.checked)
        }
    }

    SecRow {
        y: 20
        labelX: 125.5
        labelWidth: 105
        sectionLabel: "Fraudulent sites:"
        checkLabel: "Warn when visiting a fraudulent website"
        checked: root.warnFraudulent
        onToggled: function(v) { root.warnFraudulent = v }
    }

    SecRow {
        y: 58
        labelX: 145.5
        labelWidth: 85
        sectionLabel: "Web content:"
        checkLabel: "Enable JavaScript"
        checked: root.enableJavaScript
        onToggled: function(v) { root.enableJavaScript = v }
    }

    Rectangle {
        x: 608
        y: 50
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
