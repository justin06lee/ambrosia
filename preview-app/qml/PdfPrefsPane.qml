import QtQuick
import Ambrosia

// Preview Settings PDF preference pane, pixel-matched to macOS 27.3
// Preview's PVPreferences.nib PDF tab (500×180 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool pointEqualsPixel: true
    property bool startOnLastViewed: true
    property string defaultViewMode: "Continuous Scroll"
    property bool useLogicalPageNumbers: false

    signal defaultViewClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color optionInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color offFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color onFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color onInk: dark ? "#e5e5e5" : "#262626"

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
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.optionInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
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
                    if (!ctx) return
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
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.optionInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text { x: 15; y: 20.5; width: 138; height: 16; text: "Define 100% scale as:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfRadio { y: 20; width: 260; selected: root.pointEqualsPixel; label: "1 point equals 1 screen pixel"; onClicked: root.pointEqualsPixel = true }
    PdfRadio { y: 38; width: 270; selected: !root.pointEqualsPixel; label: "Size on screen equals size on printout"; onClicked: root.pointEqualsPixel = false }

    Text { x: 15; y: 77.5; width: 138; height: 16; text: "When opening PDFs:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfCheck { y: 77; width: 240; checked: root.startOnLastViewed; label: "Start on the last viewed page"; onToggled: root.startOnLastViewed = !root.startOnLastViewed }

    Text { x: 15; y: 101.5; width: 138; height: 16; text: "Default View:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 161.5; y: 101.5; width: 65; height: 16; text: "Display as"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 231.5; y: 97; width: 154.5; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: 124; height: 24
            text: root.defaultViewMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.75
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

    Text { x: 15; y: 144.5; width: 138; height: 16; text: "Viewing documents:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PdfCheck { y: 144; width: 270; checked: root.useLogicalPageNumbers; label: "Use logical page numbers (e.g., \u201civ\u201d)"; onToggled: root.useLogicalPageNumbers = !root.useLogicalPageNumbers }
}
