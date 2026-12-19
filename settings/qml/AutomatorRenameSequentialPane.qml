import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 76
    clip: true

    property bool dk: Theme.dark
    property int targetMode: 0 // 0 = existing item name, 1 = new name
    property string newName: ""
    property string placement: "after name"
    property var placementOptions: ["after name", "before name"]
    property string startNumber: ""
    property string separator: "dash"
    property var separatorOptions: ["dash", "period", "space", "underscore", "nothing"]
    property bool padNumbers: false
    property string digitCount: ""

    onDkChanged: {
        placeChev.requestPaint()
        sepChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Row 0 (top-clipped in NSTabView pane, matching macOS 26 Automator Rename Finder Items)
    Text {
        x: 2
        y: -4
        text: "Add number to"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // Radio 1: existing item name
    Item {
        x: 88
        y: -3
        width: 118
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.targetMode === 0
                   ? (root.dk ? "#484848" : "#e2e2e2")
                   : (root.dk ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: root.targetMode === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e7e7e7" : "#2c2c2c"
            }
        }

        Text {
            x: 19
            y: 0
            text: "existing item name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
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
        y: -3
        width: 76
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.targetMode === 1
                   ? (root.dk ? "#484848" : "#e2e2e2")
                   : (root.dk ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: root.targetMode === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e7e7e7" : "#2c2c2c"
            }
        }

        Text {
            x: 19
            y: 0
            text: "new name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.targetMode = 1
        }
    }

    // New name text field (top-clipped)
    Rectangle {
        x: 296
        y: -8
        width: 135.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.newName
            onTextChanged: root.newName = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }

    // Row 1
    Text {
        x: 8
        y: 27
        text: "Place number"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // Placement popup
    Rectangle {
        x: 88
        y: 24
        width: 105.5
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.placement
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: placeChev
            x: 90
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#222222"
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
        x: 243
        y: 27
        text: "Start numbers at"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 334.5
        y: 22
        width: 97
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.startNumber
            onTextChanged: root.startNumber = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }

    // Row 2
    Text {
        x: 12
        y: 57
        text: "separated by"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 88
        y: 54
        width: 105.5
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.separator
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: sepChev
            x: 90
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#222222"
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
        y: 57
        width: 112
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: root.padNumbers
                   ? (root.dk ? "#484848" : "#e2e2e2")
                   : (root.dk ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: padCheck
                anchors.fill: parent
                visible: root.padNumbers
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e7e7e7" : "#2c2c2c"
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
            x: 19
            y: 0
            text: "Make all numbers"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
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
        y: 52
        width: 32
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.digitCount
            onTextChanged: root.digitCount = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }

    Text {
        x: 376
        y: 57
        text: "digits long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }
}
