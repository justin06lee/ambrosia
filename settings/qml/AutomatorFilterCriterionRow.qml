import QtQuick
import Ambrosia

// macOS 27 Automator Filter Criterion Row — pixel-matched to AMWhoseViewItem-view-627x24 (627x24pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property var properties: ["property", "Name", "Kind", "Date Modified", "Size"]
    property int propertyIndex: 0
    property var qualifiers: ["qualifier", "contains", "is", "begins with", "ends with"]
    property int qualifierIndex: 0
    property string valueText: ""
    signal addRow()
    signal removeRow()

    width: 627
    height: 24
    implicitWidth: 627
    implicitHeight: 24
    color: dark ? "#242222" : "#ffffff"
    clip: true

    // Property popup
    Rectangle {
        x: 2
        y: 2
        width: 130
        height: 20
        radius: 5
        color: propArea.pressed
            ? (root.dark ? "#484747" : "#dfdfdf")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: root.properties[root.propertyIndex] || "property"
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: propChev
            x: 114
            y: 4.5
            width: 11
            height: 11
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.0)
                ctx.lineTo(5.5, 1.2)
                ctx.lineTo(8.5, 4.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.0)
                ctx.lineTo(5.5, 9.8)
                ctx.lineTo(8.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: propArea
            anchors.fill: parent
            onClicked: root.propertyIndex = (root.propertyIndex + 1) % root.properties.length
        }
    }

    // Qualifier popup (1pt lower as measured in AMWhoseViewItem nib)
    Rectangle {
        x: 140
        y: 3
        width: 130
        height: 20
        radius: 5
        color: qualArea.pressed
            ? (root.dark ? "#484747" : "#dfdfdf")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: root.qualifiers[root.qualifierIndex] || "qualifier"
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: qualChev
            x: 114
            y: 4.5
            width: 11
            height: 11
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.0)
                ctx.lineTo(5.5, 1.2)
                ctx.lineTo(8.5, 4.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.0)
                ctx.lineTo(5.5, 9.8)
                ctx.lineTo(8.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: qualArea
            anchors.fill: parent
            onClicked: root.qualifierIndex = (root.qualifierIndex + 1) % root.qualifiers.length
        }
    }

    // Value text field (height 24 at y 1 -> bottom rim clipped by root height 24)
    Rectangle {
        x: 277
        y: 1
        width: 293
        height: 24
        radius: 5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            id: valInput
            x: 6
            y: 3
            width: parent.width - 12
            height: 18
            text: root.valueText
            onTextChanged: root.valueText = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "No Selection"
                visible: valInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dark ? "#9e9e9e" : "#777777"
            }
        }
    }

    // Remove (-) circular button
    Rectangle {
        x: 577
        y: 2
        width: 20
        height: 20
        radius: 10
        color: remArea.pressed
            ? (root.dark ? "#484747" : "#dfdfdf")
            : (root.dark ? "#353333" : "#ebebeb")

        Canvas {
            id: minusCanvas
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.fillRect(7.5, 9.5, 5, 1.2)
            }
        }

        MouseArea {
            id: remArea
            anchors.fill: parent
            onClicked: root.removeRow()
        }
    }

    // Add (+) circular button
    Rectangle {
        x: 605
        y: 2
        width: 20
        height: 20
        radius: 10
        color: addArea.pressed
            ? (root.dark ? "#484747" : "#dfdfdf")
            : (root.dark ? "#353333" : "#ebebeb")

        Canvas {
            id: plusCanvas
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.fillRect(6.5, 9.4, 7, 1.2)
                ctx.fillRect(9.4, 6.5, 1.2, 7)
            }
        }

        MouseArea {
            id: addArea
            anchors.fill: parent
            onClicked: root.addRow()
        }
    }
}
