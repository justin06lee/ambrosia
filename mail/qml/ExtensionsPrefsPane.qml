import QtQuick
import Ambrosia
import Mail

// Mail Extensions preferences pane (772x516 pt, measured offscreen from
// macOS 26 Mail.app ExtensionsPreferences.nib).
Item {
    id: root

    property bool dark: false
    property var extensions: []
    property int selectedIndex: -1
    property string extensionName: "<Do Not Localize> Extension Name"
    property string extensionDescription: "<Do Not Localize> Multi-line Extension Description"
    property string permissionsText: ""
    property string securityExtension: ""
    property bool emptyState: false

    signal uninstallRequested()
    signal moreExtensionsRequested()
    signal helpRequested()

    implicitWidth: 772
    implicitHeight: 516

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color leftRim: dark ? "#9a9a9a" : "#808080"
    readonly property color rightRim: "#f9f9fe"
    readonly property color divider: dark ? "#393939" : "#e5e5e5"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color innerBtnBg: dark ? "#303030" : "#ebebeb"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Left extensions list box (20, 35, 205x374)
        Rectangle {
            x: 20; y: 35
            width: 205; height: 374
            color: root.boxBg
            border.width: 1
            border.color: root.leftRim

            ListView {
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: root.extensions
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 36
                    color: index === root.selectedIndex ? (root.dark ? "#2c4a75" : "#0066ff") : "transparent"
                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name || ""
                        color: index === root.selectedIndex ? "#ffffff" : root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }

        // Right extension detail box (235, 35, 517x374)
        Rectangle {
            x: 235; y: 35
            width: 517; height: 374
            color: root.boxBg
            border.width: 1
            border.color: root.rightRim

            // Empty state
            Text {
                visible: root.emptyState
                anchors.centerIn: parent
                text: "No Extensions"
                color: root.dark ? "#8e8e93" : "#7f7f7f"
                font.family: Theme.uiFont
                font.pixelSize: 20
                font.weight: 500
                renderType: Text.NativeRendering
            }

            // Selected extension header
            Item {
                visible: !root.emptyState
                anchors.fill: parent

                // Extension name (x=314, y=51 in window => x=79, y=16 inside box)
                Text {
                    x: 79; y: 16
                    text: root.extensionName
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 700
                    renderType: Text.NativeRendering
                }

                // Extension description (x=314, y=71 in window => x=79, y=36 inside box)
                Text {
                    x: 79; y: 36
                    width: 424
                    wrapMode: Text.WordWrap
                    text: root.extensionDescription
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }

                // Uninstall button (x=314, y=104 in window => x=79, y=69 inside box, 70x24, r=6)
                Rectangle {
                    x: 79; y: 69
                    width: 70; height: 24
                    radius: 6
                    color: uninstMa.pressed ? root.btnPressed : root.innerBtnBg
                    Text {
                        anchors.centerIn: parent
                        text: "Uninstall"
                        color: root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: uninstMa
                        anchors.fill: parent
                        onClicked: root.uninstallRequested()
                    }
                }

                // Horizontal separator (x=236, y=142.5, w=517 in window)
                Rectangle {
                    x: 1; y: 107.5
                    width: 517; height: 1
                    color: root.divider
                }

                // Permissions / details text body
                Text {
                    x: 21; y: 129
                    width: 477
                    wrapMode: Text.WordWrap
                    text: root.permissionsText
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.NativeRendering
                }
            }
        }

        // Message security extension label + popup
        Text {
            x: 20; y: 443
            text: "Message security extension:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 200; y: 439
            width: 333; height: 24
            radius: 6
            color: root.btnBg

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.securityExtension
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 17; y: 6
                width: 9; height: 12
                property color strokeColor: root.ink
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(1.5, 4.2); ctx.lineTo(4.5, 1.4); ctx.lineTo(7.5, 4.2);
                    ctx.moveTo(1.5, 7.8); ctx.lineTo(4.5, 10.6); ctx.lineTo(7.5, 7.8);
                    ctx.stroke();
                }
            }
        }

        // More Extensions… button (581.5, 477, 134.5x24, r=6)
        Rectangle {
            x: 581.5; y: 477
            width: 134.5; height: 24
            radius: 6
            color: moreMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "More Extensions…"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: moreMa
                anchors.fill: parent
                onClicked: root.moreExtensionsRequested()
            }
        }

        // Circular help button (728, 477, 24x24, r=12)
        Rectangle {
            x: 728; y: 477
            width: 24; height: 24
            radius: 12
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.weight: 500
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: root.helpRequested()
            }
        }
    }
}
