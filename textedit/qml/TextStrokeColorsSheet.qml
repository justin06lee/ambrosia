import QtQuick
import Ambrosia

// AppKit Text Colors & Stroke Options Sheet (AppKit.framework/NSFontOptionsPanel.nib, 402x138).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 402
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property int strokeMode: 0 // 0 = Fill Interior, 1 = Stroke Outline, 2 = Both
    property color textColor: "#1537ff"
    property color backgroundColor: "#1537ff"
    property color outlineColor: "#1537ff"
    property color underlineColor: "#1537ff"
    property color strikethroughColor: "#1537ff"

    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color wellOuter: dk ? "#393838" : "#e6e6e6"
    readonly property color wellInnerRim: dk ? "#3557ff" : "#0017df"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: matchNib ? (dk ? "#424141" : "#dbdbdb") : "#017aff"
    readonly property color cbMark: matchNib ? textControl : "#ffffff"
    readonly property color trackFilled: dk ? "#545454" : "#c5c5c5"
    readonly property color trackUnfilled: dk ? "#393838" : "#e6e6e6"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component WellColumn: Item {
        property string label: ""
        property color swatchColor: "#1537ff"
        property real wellX: 0
        y: 20
        height: 40

        Rectangle {
            x: parent.wellX
            y: 0
            width: 50
            height: 25
            radius: 12.5
            color: root.wellOuter

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: 9.5
                color: root.wellInnerRim

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: 8.5
                    color: swatchColor
                }
            }
        }

        Text {
            x: parent.wellX - 18
            y: 26
            width: 86
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    WellColumn { wellX: 31.0; label: "Text"; swatchColor: root.textColor }
    WellColumn { wellX: 103.5; label: "Background"; swatchColor: root.backgroundColor }
    WellColumn { wellX: 176.0; label: "Outline"; swatchColor: root.outlineColor }
    WellColumn { wellX: 248.5; label: "Underline"; swatchColor: root.underlineColor }
    WellColumn { wellX: 321.0; label: "Strikethrough"; swatchColor: root.strikethroughColor }

    component RadioBtn: Item {
        property string label: ""
        property bool selected: false
        signal chosen()
        y: 72
        height: 14
        width: 96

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
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.chosen()
        }
    }

    RadioBtn { x: 20; label: "Fill Interior"; selected: root.strokeMode === 0; onChosen: root.strokeMode = 0 }
    RadioBtn { x: 119; label: "Stroke Outline"; selected: root.strokeMode === 1; onChosen: root.strokeMode = 1 }
    RadioBtn { x: 218; label: "Both"; selected: root.strokeMode === 2; onChosen: root.strokeMode = 2 }

    // Stroke width horizontal slider (20, 105, 125x14)
    Rectangle {
        x: 20
        y: 110
        width: 125
        height: 4
        radius: 2
        color: root.trackUnfilled
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: 62
            height: 4
            radius: 2
            color: root.trackFilled
        }
    }

    Rectangle {
        x: 73.5
        y: 105
        width: 17.5
        height: 14
        radius: 7
        color: "#ffffff"
        border.width: root.dk ? 0 : 0.5
        border.color: "#e2e2e2"
    }

    // OK (310, 102, 72x20)
    Rectangle {
        x: 310
        y: 102
        width: 72
        height: 20
        radius: 5
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
