import QtQuick
import Ambrosia

// Grapher.app Root Finder Display options card (RootFinder, 300x144).
// Pixel-matched against macOS 26 Grapher.app (RootFinder.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 144
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showGradient: false
    property color positionColor: "#ff2600"
    property color gradientColor: "#0433ff"

    signal positionColorClicked()
    signal gradientColorClicked()
    signal strokeClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color cardCheckFill: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color cardCheckActiveFill: dark ? "#434343" : "#cdcdcd"
    readonly property color cardCheckGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color cardBtnFill: dark ? "#363636" : "#dcdcdc"
    readonly property color cardBtnText: dark ? "#dfdfdf" : "#232323"

    // Group box title
    Text {
        x: 27
        y: 8
        text: "Display"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelText
    }

    // NSBox rounded card (20, 22, 260x102)
    Rectangle {
        x: 20
        y: 22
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
