import QtQuick
import Ambrosia

// Terminal.app New Remote Connection window (ServiceBrowser, 422x400).
// Pixel-matched against macOS 27.3 Terminal.app (ServiceBrowser.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 422
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var services: []
    property var servers: []
    property int selectedService: -1
    property int selectedServer: -1
    property string username: ""
    property int protocolIndex: 0
    property bool protocolEnabled: false
    property string commandLine: ""

    readonly property var protocols: ["SSH 2 Protocol", "SSH 1 Protocol"]

    signal addServiceClicked()
    signal removeServiceClicked()
    signal addServerClicked()
    signal removeServerClicked()
    signal connectClicked()

    readonly property color labelText: dark ? "#e6e6e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboPillFill: dark ? "#343434" : "#ededed"
    readonly property color comboChevron: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color ruleColor: dark ? "#474646" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e6e6e5" : "#262626"
    readonly property color disPopupFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disPopupText: dark ? "#686868" : "#b2b2b2"
    readonly property color sqBorder: dark ? "#565656" : "#b4b4b4"
    readonly property color sqSharedDiv: dark ? "#808080" : "#b4b4b4"
    readonly property color sqTop: dark ? "#404040" : "#fafafa"
    readonly property color sqBot: dark ? "#393939" : "#f5f5f5"
    readonly property color sqGlyph: dark ? "#e2e2e2" : "#252525"

    // Column titles
    Text {
        x: 20
        y: 20
        text: "Service"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 211
        y: 20
        text: "Server"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Two-column Service / Server browser area (20, 44, 382x196)
    Rectangle {
        x: 20
        y: 44
        width: 382
        height: 196
        color: root.dark ? "#1e1e1e" : "#ffffff"
        clip: true

        ListView {
            x: 0
            y: 0
            width: 190
            height: 196
            model: root.services
            delegate: Rectangle {
                width: 190
                height: 20
                color: index === root.selectedService ? Theme.accent : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedService ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedService = index }
            }
        }

        ListView {
            x: 191
            y: 0
            width: 191
            height: 196
            model: root.servers
            delegate: Rectangle {
                width: 191
                height: 20
                color: index === root.selectedServer ? Theme.accent : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedServer ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedServer = index }
            }
        }
    }

    // Service + | - smallSquare buttons (20, 250, 43x20 outer)
    Rectangle {
        x: 20
        y: 250
        width: 43
        height: 20
        color: root.sqBorder

        Rectangle {
            x: 1; y: 1; width: 20; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.sqTop }
                GradientStop { position: 1.0; color: root.sqBot }
            }
            Rectangle { x: 5.5; y: 8.5; width: 9; height: 1; color: root.sqGlyph }
            Rectangle { x: 9.5; y: 4.5; width: 1; height: 9; color: root.sqGlyph }
            MouseArea { anchors.fill: parent; onClicked: root.addServiceClicked() }
        }
        Rectangle { x: 21; y: 1; width: 1; height: 18; color: root.sqSharedDiv }
        Rectangle {
            x: 22; y: 1; width: 20; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.sqTop }
                GradientStop { position: 1.0; color: root.sqBot }
            }
            Rectangle { x: 5.5; y: 8.5; width: 9; height: 1; color: root.sqGlyph }
            MouseArea { anchors.fill: parent; onClicked: root.removeServiceClicked() }
        }
    }

    // Server + | - smallSquare buttons (211, 250, 43x20 outer)
    Rectangle {
        x: 211
        y: 250
        width: 43
        height: 20
        color: root.sqBorder

        Rectangle {
            x: 1; y: 1; width: 20; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.sqTop }
                GradientStop { position: 1.0; color: root.sqBot }
            }
            Rectangle { x: 5.5; y: 8.5; width: 9; height: 1; color: root.sqGlyph }
            Rectangle { x: 9.5; y: 4.5; width: 1; height: 9; color: root.sqGlyph }
            MouseArea { anchors.fill: parent; onClicked: root.addServerClicked() }
        }
        Rectangle { x: 21; y: 1; width: 1; height: 18; color: root.sqSharedDiv }
        Rectangle {
            x: 22; y: 1; width: 20; height: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.sqTop }
                GradientStop { position: 1.0; color: root.sqBot }
            }
            Rectangle { x: 5.5; y: 8.5; width: 9; height: 1; color: root.sqGlyph }
            MouseArea { anchors.fill: parent; onClicked: root.removeServerClicked() }
        }
    }

    // Horizontal divider (20, 279.5, 382x1)
    Rectangle {
        x: 20
        y: 279.5
        width: 382
        height: 1
        color: root.ruleColor
    }

    // User label + field (18, 288 / outer bezel 59.5, 283, 111x26)
    Text {
        x: 20
        y: 288
        text: "User:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 59.5
        y: 283
        width: 111
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.username
            onTextEdited: root.username = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Protocol PopUpButton (177.5, 284, 224.5x24)
    Rectangle {
        x: 177.5
        y: 284
        width: 224.5
        height: 24
        radius: 6
        color: root.protocolEnabled ? root.btnFill : root.disPopupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.protocolEnabled ? root.btnText : root.disPopupText
        }

        Canvas {
            x: 205.5
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.protocolEnabled ? root.btnText : root.disPopupText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
                function onProtocolEnabledChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.protocolEnabled
            onClicked: root.protocolIndex = (root.protocolIndex + 1) % root.protocols.length
        }
    }

    // Full-width command NSComboBox (outer bezel 19, 313, 384x26)
    Rectangle {
        x: 19
        y: 313
        width: 384
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 1
            width: 346
            height: 24
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandLine
            onTextEdited: root.commandLine = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }

        Rectangle {
            x: 355.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = root.comboChevron;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(8.5, 7.0);
                    ctx.lineTo(11.75, 10.5);
                    ctx.lineTo(15.0, 7.0);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
    }

    // Connect button (326.5, 356, 75.5x24)
    Rectangle {
        x: 326.5
        y: 356
        width: 75.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Connect"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.connectClicked()
        }
    }
}
