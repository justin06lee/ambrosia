import QtQuick
import Ambrosia

// Grapher.app Root Finder Display options card (RootFinder, 300x146).
// Pixel-matched against macOS 27.3 Grapher.app (RootFinder.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showGradient: false
    property color positionColor: "#ff2600"
    property color gradientColor: "#0433ff"

    signal positionColorClicked()
    signal gradientColorClicked()
    signal strokeClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardCheckFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCheckActiveFill: dark ? "#484646" : "#d5d5d5"
    readonly property color cardCheckGlyph: dark ? "#e3e3e3" : "#212121"
    readonly property color cardBtnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardBtnText: dark ? "#e0e0e0" : "#242424"

    // Group box title
    Text {
        x: 31.5
        y: 10
        text: "Display"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelText
    }

    // NSBox rounded card (20, 24, 260x102)
    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 102
        radius: 10
        color: root.cardFill

        // Position checkbox (card-local 14, 12)
        Item {
            x: 14
            y: 12
            width: 90
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 4
                color: root.showPosition ? root.cardCheckActiveFill : root.cardCheckFill

                Canvas {
                    visible: root.showPosition
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.reset();
                        ctx.strokeStyle = root.cardCheckGlyph;
                        ctx.lineWidth = 1.9;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                    Connections {
                        target: root
                        function onDarkChanged() { parent.requestPaint(); }
                    }
                }
            }
            Text {
                x: 22
                y: 0
                text: "Position"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.cardBtnText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.showPosition = !root.showPosition
            }
        }

        // Red pill NSColorWell (card-local 193, 10, 53x20)
        Rectangle {
            x: 193
            y: 10
            width: 53
            height: 20
            radius: 10
            color: root.cardCheckFill

            Rectangle {
                x: 3
                y: 3
                width: 47
                height: 14
                radius: 7
                color: root.positionColor
                border.width: 1
                border.color: root.dark ? "#ff4620" : "#df0600"
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.positionColorClicked()
            }
        }

        // Gradient checkbox (card-local 14, 40)
        Item {
            x: 14
            y: 40
            width: 90
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 4
                color: root.showGradient ? root.cardCheckActiveFill : root.cardCheckFill

                Canvas {
                    visible: root.showGradient
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.reset();
                        ctx.strokeStyle = root.cardCheckGlyph;
                        ctx.lineWidth = 1.9;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                    Connections {
                        target: root
                        function onDarkChanged() { parent.requestPaint(); }
                    }
                }
            }
            Text {
                x: 22
                y: 0
                text: "Gradient"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.cardBtnText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.showGradient = !root.showGradient
            }
        }

        // Blue pill NSColorWell (card-local 193, 38, 53x20)
        Rectangle {
            x: 193
            y: 38
            width: 53
            height: 20
            radius: 10
            color: root.cardCheckFill

            Rectangle {
                x: 3
                y: 3
                width: 47
                height: 14
                radius: 7
                color: root.gradientColor
                border.width: 1
                border.color: root.dark ? "#2453ff" : "#0013df"
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.gradientColorClicked()
            }
        }

        // Stroke small push button (card-local 93, 70, 74x20)
        Rectangle {
            x: 93
            y: 70
            width: 74
            height: 20
            radius: 5
            color: root.cardBtnFill

            Text {
                anchors.centerIn: parent
                text: "Stroke"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.cardBtnText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.strokeClicked()
            }
        }
    }
}
