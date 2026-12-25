// macOS 27.3 Golden Gate Automator Rename Finder Items Make Sequential tab pane — pixel-matched to
// RenameFinderItems main.nib Make Sequential tab (460x85) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 85
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property int targetMode: 0 // 0 = existing item name, 1 = new name
    property string newName: ""
    property string placement: "after name"
    property var placementOptions: ["after name", "before name"]
    property string startNumber: "1"
    property string separator: "dash"
    property var separatorOptions: ["dash", "period", "space", "underscore", "nothing"]
    property bool padNumbers: false
    property string digitCount: "2"

    onDkChanged: {
        placeChev.requestPaint()
        sepChev.requestPaint()
        padCheck.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Row 0
    Text {
        x: 0
        y: 6
        width: 79.5
        horizontalAlignment: Text.AlignRight
        text: "Add number to"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Radio 1: existing item name
    Item {
        x: 88
        y: 6
        width: 118
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.targetMode === 0
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Rectangle {
                visible: root.targetMode === 0
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 18
            y: 0.5
            text: "existing item name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.targetMode = 0
        }
    }

    // Radio 2: new name
    Item {
        x: 211.5
        y: 6
        width: 76
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.targetMode === 1
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Rectangle {
                visible: root.targetMode === 1
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 18
            y: 0.5
            text: "new name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.targetMode = 1
        }
    }

    // New name text field
    Rectangle {
        x: 296
        y: 1
        width: 135.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Text {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.newName.length === 0
            text: "item name"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.dk ? "#9e9e9e" : "#777777"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.newName
            onTextChanged: root.newName = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
    }

    // Row 1
    Text {
        x: 0
        y: 36
        width: 79.5
        horizontalAlignment: Text.AlignRight
        text: "Place number"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Placement popup
    Rectangle {
        x: 88
        y: 33
        width: 105.5
        height: 20
        radius: 5
        color: root.dk ? "#353333" : "#ebebeb"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.placement
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: placeChev
            x: 90
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4)
                ctx.lineTo(4, 1.5)
                ctx.lineTo(6.5, 4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7)
                ctx.lineTo(4, 9.5)
                ctx.lineTo(6.5, 7)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.placementOptions.indexOf(root.placement)
                root.placement = root.placementOptions[(idx + 1) % root.placementOptions.length]
            }
        }
    }

    Text {
        x: 230
        y: 36
        width: 100.5
        horizontalAlignment: Text.AlignRight
        text: "Start numbers at"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 334.5
        y: 31
        width: 97
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.startNumber
            onTextChanged: root.startNumber = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
    }

    // Row 2
    Text {
        x: 0
        y: 66
        width: 79.5
        horizontalAlignment: Text.AlignRight
        text: "separated by"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 88
        y: 63
        width: 105.5
        height: 20
        radius: 5
        color: root.dk ? "#353333" : "#ebebeb"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.separator
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: sepChev
            x: 90
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4)
                ctx.lineTo(4, 1.5)
                ctx.lineTo(6.5, 4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7)
                ctx.lineTo(4, 9.5)
                ctx.lineTo(6.5, 7)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.separatorOptions.indexOf(root.separator)
                root.separator = root.separatorOptions[(idx + 1) % root.separatorOptions.length]
            }
        }
    }

    // Checkbox: Make all numbers
    Item {
        x: 225.5
        y: 66
        width: 112
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: root.padNumbers
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: padCheck
                anchors.fill: parent
                visible: root.padNumbers
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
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
            y: 0.5
            text: "Make all numbers"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.padNumbers = !root.padNumbers
                padCheck.requestPaint()
            }
        }
    }

    Rectangle {
        x: 339.5
        y: 61
        width: 32
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.digitCount
            enabled: root.padNumbers
            onTextChanged: root.digitCount = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.padNumbers ? (root.dk ? "#fafafa" : "#060606") : (root.dk ? "#5a5959" : "#bdbdbd")
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 375.5
        y: 66.5
        text: "digits long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}
