import QtQuick
import Ambrosia

// Preview Settings PDF preference pane, pixel-matched to macOS 26
// Preview's PVPreferences.nib PDF tab (500×180 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool pointEqualsPixel: true
    property bool startOnLastViewed: true
    property string defaultViewMode: "Continuous Scroll"
    property bool useLogicalPageNumbers: false

    signal defaultViewClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color offFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color onFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color onInk: Theme.dark ? "#dedede" : "#3a3a3a"

    component PdfRadio: Item {
        property bool selected: false
        property string label: ""
        signal clicked()
        x: 161.5; height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: parent.selected ? root.onFill : root.offFill

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.onInk
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component PdfCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 161.5; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.onFill : root.offFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.onInk
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text { x: 15; y: 20; width: 138; height: 16; text: "Define 100% scale as:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfRadio { y: 20; width: 260; selected: root.pointEqualsPixel; label: "1 point equals 1 screen pixel"; onClicked: root.pointEqualsPixel = true }
    PdfRadio { y: 38; width: 270; selected: !root.pointEqualsPixel; label: "Size on screen equals size on printout"; onClicked: root.pointEqualsPixel = false }

    Text { x: 15; y: 77; width: 138; height: 16; text: "When opening PDFs:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfCheck { y: 77; width: 240; checked: root.startOnLastViewed; label: "Start on the last viewed page"; onToggled: root.startOnLastViewed = !root.startOnLastViewed }

    Text { x: 15; y: 101; width: 138; height: 16; text: "Default View:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 161.5; y: 101; width: 65; height: 16; text: "Display as"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 231.5; y: 97; width: 154.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: 124; height: 24
            text: root.defaultViewMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.defaultViewClicked()
        }
    }

    Text { x: 15; y: 144; width: 138; height: 16; text: "Viewing documents:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfCheck { y: 144; width: 270; checked: root.useLogicalPageNumbers; label: "Use logical page numbers (e.g., \u201civ\u201d)"; onToggled: root.useLogicalPageNumbers = !root.useLogicalPageNumbers }
}
