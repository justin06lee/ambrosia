import QtQuick
import Ambrosia

// Photos Export Failure sheet, pixel-matched to macOS 26 Photos'
// IPXExportFailureWindow.nib (680×535 pt).
Rectangle {
    id: root

    implicitWidth: 680
    implicitHeight: 535
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: ""
    property string message: ""
    property string details: ""
    property var failures: []
    property string revealLabel: "Reveal in Finder"
    property string okLabel: "OK"

    signal revealClicked()
    signal accepted()

    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadow: Theme.dark ? "#343434" : "#eaeaea"
    readonly property color colDivider: Theme.dark ? "#414141" : "#e5e5e5"
    readonly property color headerInk: Theme.dark ? "#ffffff" : "#343434"
    readonly property color bodyInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"

    Text {
        visible: root.heading.length > 0
        x: 18; y: 20; width: 644; height: 34
        text: root.heading
        color: root.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        wrapMode: Text.WordWrap
    }

    Text {
        visible: root.message.length > 0
        x: 18; y: 62; width: 630; height: 34
        text: root.message
        color: root.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        visible: root.details.length > 0
        x: 18; y: 104; width: 630; height: 34
        text: root.details
        color: root.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    // Bordered table (x=20, y=146, w=640, h=312)
    Rectangle {
        x: 20; y: 146; width: 640; height: 312
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        // Table header row (height 28 pt -> bottom border at y=28 inside table = 174 root)
        Item {
            x: 1; y: 1; width: 638; height: 27

            Text {
                x: 10; y: 6; width: 140; height: 15
                text: "Filenames"
                color: root.headerInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                x: 157; y: 6; width: 1; height: 16
                color: root.colDivider
            }

            Text {
                x: 163; y: 6; width: 460; height: 15
                text: "Errors"
                color: root.headerInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Header bottom hairline + 0.5pt shadow
        Rectangle {
            x: 1; y: 28; width: 638; height: 1
            color: root.headerLine
        }
        Rectangle {
            x: 1; y: 29; width: 638; height: 0.5
            color: root.headerShadow
        }

        ListView {
            x: 1; y: 30; width: 638; height: 281
            clip: true
            model: root.failures
            delegate: Item {
                width: 638; height: 22
                Text {
                    x: 10; y: 3; width: 144; height: 16
                    text: modelData.filename || ""
                    color: root.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    x: 163; y: 3; width: 465; height: 16
                    text: modelData.error || ""
                    color: root.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    // "Reveal in Finder" button (x=443, y=491, w=120, h=24, r=6)
    Rectangle {
        x: 443; y: 491; width: 120; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.revealLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.revealClicked()
        }
    }

    // "OK" button (x=575, y=491, w=85, h=24, r=6)
    Rectangle {
        x: 575; y: 491; width: 85; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.okLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
