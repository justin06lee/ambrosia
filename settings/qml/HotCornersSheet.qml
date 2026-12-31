import QtQuick
import QtQuick.Shapes
import Ambrosia
import Settings

// Desktop & Dock's Hot Corners…: what pushing the pointer into each corner of
// the screen does, measured from macOS 26 (630×193 pt: 598×96 box with 4
// beveled 227×24 pop-up buttons flanking the 100×70 display thumbnail with
// white corner arrows).
Sheet {
    id: sheet

    sheetWidth: 630
    margin: 16
    below: 16
    onAccepted: close()

    readonly property var actions: [
        { text: "–", value: "none" },
        { text: qsTr("Mission Control"), value: "overview" },
        { text: qsTr("Application Windows"), value: "windows" },
        { text: qsTr("Desktop"), value: "desktop" },
        { text: qsTr("Notification Center"), value: "notifications" },
        { text: qsTr("Quick Note"), value: "quicknote" },
        { text: qsTr("Control Center"), value: "controlcenter" },
        { text: qsTr("Spotlight"), value: "search" },
        { text: qsTr("Put Display to Sleep"), value: "sleep" },
        { text: qsTr("Lock Screen"), value: "lock" },
    ]
    // Read again each time it opens; the choices then set them.
    property int reads: 0
    onOpenChanged: reads++

    component Corner: PopUpButton {
        required property string corner
        filled: true
        width: 227
        items: sheet.actions
        current: { sheet.reads; return Windowing.hotCorner(corner); }
        onChosen: (value) => { Windowing.setHotCorner(corner, value); sheet.reads++; }
    }

    Box {
        width: parent.width
        Item {
            // Physical display corners stay in physical left/right geometry even in RTL.
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            width: parent.width
            height: 96
            Corner {
                corner: "TopLeft"
                x: 13
                y: 13
            }
            Corner {
                corner: "TopRight"
                x: parent.width - 13 - width
                y: 13
            }
            Corner {
                corner: "BottomLeft"
                x: 13
                y: 59
            }
            Corner {
                corner: "BottomRight"
                x: parent.width - 13 - width
                y: 59
            }
            // The screen thumbnail (100×70), its four corners marked by crisp white triangles.
            Rectangle {
                id: screenPreview
                anchors.centerIn: parent
                width: 100
                height: 70
                border.width: 1
                border.color: Look.dark ? "#161515" : "#444444"
                clip: true
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#5f708d" }
                    GradientStop { position: 0.55; color: "#c48c60" }
                    GradientStop { position: 1.0; color: "#2d2a34" }
                }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: -1
                        fillColor: "#ffffff"
                        PathSvg {
                            path: "M 3 3 L 13 3 L 3 13 Z "
                                + "M 97 3 L 87 3 L 97 13 Z "
                                + "M 3 67 L 13 67 L 3 57 Z "
                                + "M 97 67 L 87 67 L 97 57 Z"
                        }
                    }
                }
            }
        }
    }

    trailing: PushButton {
        text: qsTr("Done")
        primary: true
        onClicked: sheet.close()
    }
}
