// macOS 27.3 Preview Print dialog options accessory pane (PVPrintPanel-view-470x164).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 470
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool autoRotate: true
    property bool showNotes: true
    property int scaleMode: 0
    property string scalePercent: ""
    property int fitMode: 0
    property var copiesOptions: ["16", "1", "2", "4", "6", "9"]
    property int copiesIndex: 0
    signal optionsChanged()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        height: 16; width: 150

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component RadioControl: Item {
        property string label: ""
        property bool selected: false
        signal picked()
        height: 16; width: 165

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.selected
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }

    CheckControl {
        x: 15; y: 24
        label: "Auto Rotate"
        checked: root.autoRotate
        onToggled: { root.autoRotate = !root.autoRotate; root.optionsChanged() }
    }

    CheckControl {
        x: 224; y: 24
        label: "Show Notes"
        checked: root.showNotes
        onToggled: { root.showNotes = !root.showNotes; root.optionsChanged() }
    }

    RadioControl {
        x: 15; y: 55
        label: "Scale:"
        selected: root.scaleMode === 0
        onPicked: { root.scaleMode = 0; root.optionsChanged() }
    }

    RadioControl {
        x: 15; y: 77
        label: "Scale to Fit:"
        selected: root.scaleMode === 1
        onPicked: { root.scaleMode = 1; root.optionsChanged() }
    }

    Rectangle {
        x: 223; y: 51; width: 71; height: 26; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextEdited: { root.scalePercent = text; root.optionsChanged() }
        }
    }

    RadioControl {
        x: 224; y: 81
        label: "Print Entire Image"
        selected: root.fitMode === 0
        onPicked: { root.fitMode = 0; root.optionsChanged() }
    }

    RadioControl {
        x: 224; y: 99
        label: "Fill Entire Paper"
        selected: root.fitMode === 1
        onPicked: { root.fitMode = 1; root.optionsChanged() }
    }

    Text {
        x: 15; y: 126
        text: "Copies per page:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 224; y: 122; width: 124; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.copiesOptions[root.copiesIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: cpChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.copiesIndex = (root.copiesIndex + 1) % root.copiesOptions.length
                root.optionsChanged()
            }
        }
    }
}
