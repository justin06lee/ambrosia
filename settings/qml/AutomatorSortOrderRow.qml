// macOS 27.3 Golden Gate Automator Sort Finder Items order row — pixel-matched to
// SortFinderItems main-view-378x39 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 378
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var criteria: [
        "name",
        "name (alphabetically)",
        "size",
        "kind",
        "creation date",
        "modification date"
    ]
    property int criterionIndex: 0
    property var orders: ["ascending", "descending"]
    property int orderIndex: 0

    signal sortChanged(string criterion, string order)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 13.5
        text: "by"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Criterion small popup (h=20 r=5)
    Rectangle {
        id: critPop
        x: 31
        y: 10
        width: 146
        height: 20
        radius: 5
        color: critMa.pressed
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: root.criteria[root.criterionIndex] || "name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: critChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { critChev.requestPaint() }
            }
        }

        MouseArea {
            id: critMa
            anchors.fill: parent
            onClicked: {
                root.criterionIndex = (root.criterionIndex + 1) % root.criteria.length
                root.sortChanged(root.criteria[root.criterionIndex], root.orders[root.orderIndex])
            }
        }
    }

    Text {
        x: 184.5
        y: 13.5
        text: "in"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Order small popup (h=20 r=5)
    Rectangle {
        id: ordPop
        x: 201.5
        y: 10
        width: 130
        height: 20
        radius: 5
        color: ordMa.pressed
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: root.orders[root.orderIndex] || "ascending"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: ordChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { ordChev.requestPaint() }
            }
        }

        MouseArea {
            id: ordMa
            anchors.fill: parent
            onClicked: {
                root.orderIndex = (root.orderIndex + 1) % root.orders.length
                root.sortChanged(root.criteria[root.criterionIndex], root.orders[root.orderIndex])
            }
        }
    }

    Text {
        x: 339
        y: 13.5
        text: "order"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}
