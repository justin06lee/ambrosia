import QtQuick
import Ambrosia

// macOS "hello" Screen Saver Options sheet (ConfigureSheet settled 240x166pt).
// Measured against macOS 27.3 Hello Screen Saver ConfigureSheet in Dark and Light modes.
Item {
    id: root
    implicitWidth: 240
    implicitHeight: 166
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string themeName: ""
    property bool showAllLanguages: true
    property bool matchSystemAppearance: true

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e3e2e2" : "#212121"
    readonly property color checkText: dark ? "#e3e2e2" : "#212121"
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

    Text {
        x: 20
        y: 24
        width: 47.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Theme:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 73.5
        y: 20
        width: 57.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.themeName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: themeChevron
            x: 37.5
            y: 5
            width: 12
            height: 14
            property color col: root.btnText
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                ctx.stroke();
            }
        }
    }

    component HelloCheck: Item {
        id: hc
        property string label: ""
        property bool checked: true
        signal toggled(bool value)

        x: 20
        width: 205
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: hc.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: hcCanvas
                anchors.fill: parent
                visible: hc.checked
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
            x: 22.5
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: hc.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: hc.toggled(!hc.checked)
        }
    }

    HelloCheck {
        y: 64
        label: "Show “hello” in all languages"
        checked: root.showAllLanguages
        onToggled: function(v) { root.showAllLanguages = v }
    }

    HelloCheck {
        y: 86
        label: "Match system appearance"
        checked: root.matchSystemAppearance
        onToggled: function(v) { root.matchSystemAppearance = v }
    }

    Rectangle {
        x: 76
        y: 122
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 154
        y: 122
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
