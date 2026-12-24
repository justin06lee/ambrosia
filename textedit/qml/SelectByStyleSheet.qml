import QtQuick
import Ambrosia

// AppKit Select Similar Styles Sheet (AppKit.framework/NSFontOptionsPanel.nib, 288x148).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 288
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property bool byFontFamily: true
    property bool byFont: true
    property bool byStyle: true
    property bool byRuler: true
    property int scopeIndex: 0 // 0 = entire document, 1 = existing selection

    signal cancelClicked()
    signal selectClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: matchNib ? (dk ? "#424141" : "#dbdbdb") : "#017aff"
    readonly property color cbMark: matchNib ? textControl : "#ffffff"
    readonly property color chkText: dk ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component CheckItem: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbOn : root.cbOff

            Canvas {
                visible: parent.parent.checked
                property color ink: root.cbMark
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    CheckItem { x: 20; y: 20; width: 130; label: "Select by font family"; checked: root.byFontFamily; onToggled: root.byFontFamily = !root.byFontFamily }
    CheckItem { x: 20; y: 40; width: 130; label: "Select by font"; checked: root.byFont; onToggled: root.byFont = !root.byFont }
    CheckItem { x: 172.5; y: 20; width: 100; label: "Select by style"; checked: root.byStyle; onToggled: root.byStyle = !root.byStyle }
    CheckItem { x: 172.5; y: 40; width: 100; label: "Select by ruler"; checked: root.byRuler; onToggled: root.byRuler = !root.byRuler }

    component RadioItem: Item {
        property string label: ""
        property bool selected: false
        signal chosen()
        x: 17
        width: 220
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 7
            color: parent.selected ? root.cbOn : root.cbOff

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.cbMark
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.chosen()
        }
    }

    RadioItem { y: 66; label: "Select within entire document"; selected: root.scopeIndex === 0; onChosen: root.scopeIndex = 0 }
    RadioItem { y: 82; label: "Select within existing selection"; selected: root.scopeIndex === 1; onChosen: root.scopeIndex = 1 }

    // Cancel (116, 112, 72x20)
    Rectangle {
        x: 116
        y: 112
        width: 72
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Select (196, 112, 72x20)
    Rectangle {
        x: 196
        y: 112
        width: 72
        height: 20
        radius: 5
        color: selMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Select"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: selMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectClicked()
        }
    }
}
