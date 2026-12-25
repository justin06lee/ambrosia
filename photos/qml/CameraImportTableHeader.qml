import QtQuick
import Ambrosia 1.0

// ImageKit camera import EXIF table header matched to macOS 27.3
// ImageKit.framework/CameraTableView.nib (1600x48).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int sortColumn: -1

    signal columnClicked(int index)

    implicitWidth: 1600
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#424242" : "#e5e5e5"
    readonly property color ruleColor: dark ? "#383838" : "#e5e5e5"
    readonly property color headerInk: dark ? "#ebebeb" : "#262626"

    readonly property var columns: [
        { title: "",              x: 0,    w: 77,  align: Text.AlignLeft },
        { title: "Name",          x: 78,   w: 121, align: Text.AlignLeft },
        { title: "Kind",          x: 200,  w: 72,  align: Text.AlignHCenter },
        { title: "Date",          x: 273,  w: 161, align: Text.AlignLeft },
        { title: "File Size",     x: 435,  w: 68,  align: Text.AlignRight },
        { title: "Width",         x: 504,  w: 62,  align: Text.AlignRight },
        { title: "Height",        x: 567,  w: 62,  align: Text.AlignRight },
        { title: "Location",      x: 630,  w: 130, align: Text.AlignHCenter },
        { title: "Aperture",      x: 761,  w: 76,  align: Text.AlignRight },
        { title: "Color Space",   x: 838,  w: 82,  align: Text.AlignHCenter },
        { title: "Shutter Speed", x: 921,  w: 98,  align: Text.AlignRight },
        { title: "Maker",         x: 1020, w: 202, align: Text.AlignHCenter },
        { title: "Model",         x: 1223, w: 361, align: Text.AlignHCenter }
    ]

    readonly property var dividerXs: [77, 199, 272, 434, 503, 566, 629, 760, 837, 920, 1019, 1222, 1588]

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Repeater {
        model: root.columns
        delegate: Item {
            required property var modelData
            required property int index
            x: modelData.x
            y: 0
            width: modelData.w
            height: 27

            Text {
                x: modelData.align === Text.AlignLeft ? 5.5 : 0
                y: 0
                width: modelData.align === Text.AlignLeft
                    ? parent.width - 10
                    : (modelData.align === Text.AlignRight ? parent.width - 6 : parent.width)
                height: parent.height
                text: modelData.title
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.headerInk
                horizontalAlignment: modelData.align
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.sortColumn = index
                    root.columnClicked(index)
                }
            }
        }
    }

    // 1pt vertical column header dividers (y=6.5..21.5)
    Repeater {
        model: root.dividerXs
        delegate: Rectangle {
            required property real modelData
            x: modelData
            y: 6.5
            width: 1
            height: 15
            color: root.sepColor
        }
    }

    // Header bottom rule + 0.5pt dark-mode hairline shadow
    Rectangle {
        x: 0
        y: 27
        width: parent.width
        height: 1
        color: root.ruleColor
    }
    Rectangle {
        x: 0
        y: 28
        width: parent.width
        height: 0.5
        color: root.dark ? "#2e2e2e" : "#e5e5e5"
    }
}
