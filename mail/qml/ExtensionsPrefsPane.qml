import QtQuick
import Ambrosia

// Mail Extensions preferences pane (772x513 pt, measured offscreen from
// macOS 27.3 Mail.app ExtensionsPreferences.nib).
Item {
    id: root

    property bool dark: Theme.dark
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
    implicitHeight: 513

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color leftRim: dark ? "#a7a7a7" : "#929292"
    readonly property color rightRim: "#f9f9fe"
    readonly property color divider: dark ? "#474646" : "#eaeaea"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color innerBtnBg: dark ? "#363636" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Left extensions list box (20, 32, 205x374)
        Rectangle {
            x: 20; y: 32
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
                        textFormat: Text.PlainText
                        color: index === root.selectedIndex ? "#ffffff" : root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ opsz: 13 })
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }

        // Right extension detail box (235, 32, 517x374)
        Rectangle {
            x: 235; y: 32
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

                // Extension name (x=314, y=50.5 in window => x=79, y=16.5 inside box)
                Text {
                    x: 79; y: 16.5
                    text: root.extensionName
                    textFormat: Text.PlainText
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 700
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                }

                // Extension description (x=314, y=71 in window => x=79, y=36.5 inside box)
                Text {
                    x: 79; y: 36.5
                    width: 424
                    wrapMode: Text.WordWrap
                    text: root.extensionDescription
                    textFormat: Text.PlainText
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                }

                // Uninstall button (x=314, y=101 in window => x=79, y=69 inside box, 70x24, r=7)
                Rectangle {
                    x: 79; y: 69
                    width: 70; height: 24
                    radius: 7
                    color: uninstMa.pressed ? root.btnPressed : root.innerBtnBg
                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 1.5
                        text: "Uninstall"
                        color: root.btnInk
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: uninstMa
                        anchors.fill: parent
                        onClicked: root.uninstallRequested()
                    }
                }

                // Horizontal separator (x=236, y=139.5, w=515 inside box)
                Rectangle {
                    x: 1; y: 107.5
                    width: 515; height: 1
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
            x: 20; y: 438.5
            text: "Message security extension:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 200; y: 436
            width: 333; height: 24
            radius: 7
            color: root.btnBg

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: root.securityExtension
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 19.5; y: 4.5
                width: 12; height: 15
                property color strokeColor: root.btnInk
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }
        }

        // More Extensions… button (581.5, 474, 134.5x24, r=7)
        Rectangle {
            x: 581.5; y: 474
            width: 134.5; height: 24
            radius: 7
            color: moreMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "More Extensions…"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: moreMa
                anchors.fill: parent
                onClicked: root.moreExtensionsRequested()
            }
        }

        // Circular help button (728, 474, 24x24, r=12)
        Rectangle {
            x: 728; y: 474
            width: 24; height: 24
            radius: 12
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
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
