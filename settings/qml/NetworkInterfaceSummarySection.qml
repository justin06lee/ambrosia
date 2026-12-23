import QtQuick
import Ambrosia

// AVB Network Interface summary disclosure section (AACInterfaceInfoViewController-view-701x94, 701x94pt).
// Measured against macOS 27.3 AVB Audio Configuration AACInterfaceInfoViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 701
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool expanded: true
    property string interfaceName: "placeholder"
    property string bsdName: "placeholder"
    property string interfaceType: "placeholder"
    property string macAddress: "placeholder"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#d2d2d2" : "#404040"
    readonly property color valueColor: dark ? "#fbfbfb" : "#050505"
    readonly property color chevColor: dark ? "#8c8b8b" : "#969696"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Disclosure triangle button (0, 0, 13x14)
    Item {
        x: 0
        y: 0
        width: 150
        height: 14

        Canvas {
            id: netChev
            x: 0
            y: 0
            width: 13
            height: 14
            property color strokeColor: root.chevColor
            property bool isOpen: !root.expanded
            onStrokeColorChanged: requestPaint()
            onIsOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                if (!isOpen) {
                    ctx.moveTo(5.0, 3.0);
                    ctx.lineTo(8.5, 6.5);
                    ctx.lineTo(5.0, 10.0);
                } else {
                    ctx.moveTo(3.0, 5.0);
                    ctx.lineTo(6.5, 8.5);
                    ctx.lineTo(10.0, 5.0);
                }
                ctx.stroke();
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Network Interface"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            color: root.labelColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Item {
        visible: root.expanded
        anchors.fill: parent

        Repeater {
            model: [
                { lbl: "Name:", val: root.interfaceName, yy: 20 },
                { lbl: "BSD Name:", val: root.bsdName, yy: 40 },
                { lbl: "Interface Type:", val: root.interfaceType, yy: 60 },
                { lbl: "MAC Address:", val: root.macAddress, yy: 80 }
            ]
            delegate: Item {
                x: 0
                y: modelData.yy
                width: root.width
                height: 14

                Text {
                    x: 19
                    y: 0
                    width: 150
                    height: 14
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.lbl
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelColor
                }

                Text {
                    x: 175
                    y: 0
                    width: 504
                    height: 14
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.val
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.valueColor
                    elide: Text.ElideRight
                }
            }
        }
    }
}
