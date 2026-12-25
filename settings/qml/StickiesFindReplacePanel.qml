import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 558
    implicitHeight: 186
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string findText: ""
    property string replaceText: ""
    property int scopeMode: 0 // 0 = Current Note, 1 = All Notes
    property bool ignoreCase: false

    signal replaceAllRequested()
    signal replaceRequested()
    signal replaceAndFindRequested()
    signal previousRequested()
    signal nextRequested()

    onDarkChanged: ignoreCheck.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 75
        y: 20
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 111
        y: 14
        width: 428
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.findText
            onTextChanged: root.findText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 21
        y: 54
        text: "Replace With:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 111
        y: 48
        width: 428
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.replaceText
            onTextChanged: root.replaceText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 55
        y: 85
        text: "Options:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Current Note radio
    Item {
        x: 112
        y: 85
        width: 102
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.scopeMode === 0
                   ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                   : (root.dark ? "#343434" : "#dedede")

            Rectangle {
                visible: root.scopeMode === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 23
            y: 0
            text: "Current Note"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeMode = 0
        }
    }

    // All Notes radio
    Item {
        x: 221
        y: 85
        width: 82
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.scopeMode === 1
                   ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                   : (root.dark ? "#343434" : "#dedede")

            Rectangle {
                visible: root.scopeMode === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 23
            y: 0
            text: "All Notes"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeMode = 1
        }
    }

    // Ignore Case checkbox
    Item {
        x: 112
        y: 109
        width: 100
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.ignoreCase
                   ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                   : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: ignoreCheck
                anchors.fill: parent
                visible: root.ignoreCase
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 23
            y: 0
            text: "Ignore Case"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.ignoreCase = !root.ignoreCase
                ignoreCheck.requestPaint()
            }
        }
    }

    // Bottom buttons
    Rectangle {
        x: 20
        y: 142
        width: 91
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Replace All"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.replaceAllRequested()
        }
    }

    Rectangle {
        x: 123
        y: 142
        width: 72.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Replace"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.replaceRequested()
        }
    }

    Rectangle {
        x: 207.5
        y: 142
        width: 115
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Replace & Find"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.replaceAndFindRequested()
        }
    }

    Rectangle {
        x: 397
        y: 142
        width: 76.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Previous"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousRequested()
        }
    }

    Rectangle {
        x: 485.5
        y: 142
        width: 52.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Next"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextRequested()
        }
    }
}
