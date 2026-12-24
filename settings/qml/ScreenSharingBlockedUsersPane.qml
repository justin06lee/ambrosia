import QtQuick
import Ambrosia

// macOS 27.3 Screen Sharing — Blocked Users preferences pane (BlockPreferencesModule-view-404x370, 404×370)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false
    property bool allowRequests: true
    property var requestModes: [qsTr("Everyone"), qsTr("Contacts Only")]
    property int requestModeIndex: 0
    property var blockedUsers: []
    property int selectedIndex: -1

    signal settingsEdited()
    signal userAdded()
    signal userRemoved(int index)

    implicitWidth: 404
    implicitHeight: 370
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    onDarkChanged: {
        allowTickCanvas.requestPaint()
        modeChevronCanvas.requestPaint()
        addRemoveCanvas.requestPaint()
    }
    onAllowRequestsChanged: allowTickCanvas.requestPaint()

    // Top row: checkbox + label + popup
    Rectangle {
        x: 16
        y: 15
        width: 16
        height: 16
        radius: 4.5
        color: root.allowRequests
            ? (root.matchNib ? (root.dark ? "#3e3e3e" : "#d4d4d4") : "#017aff")
            : (root.dark ? "#343434" : "#dedede")

        Canvas {
            id: allowTickCanvas
            anchors.fill: parent
            visible: root.allowRequests
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.matchNib ? (root.dark ? "#e3e2e2" : "#212121") : "#ffffff"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 5.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allowRequests = !root.allowRequests
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 38
        y: 15
        text: qsTr("Allow screen sharing requests from:")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allowRequests = !root.allowRequests
                root.settingsEdited()
            }
        }
    }

    // Everyone popup (263, 11, 124.5×24, r=6)
    Rectangle {
        x: 263
        y: 11
        width: 124.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.requestModes[Math.max(0, Math.min(root.requestModeIndex, root.requestModes.length - 1))]
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: modeChevronCanvas
            x: parent.width - 20
            y: 4
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.5, 6.2)
                ctx.lineTo(7.5, 3.2)
                ctx.lineTo(10.5, 6.2)
                ctx.moveTo(4.5, 9.8)
                ctx.lineTo(7.5, 12.8)
                ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.requestModeIndex = (root.requestModeIndex + 1) % root.requestModes.length
                root.settingsEdited()
            }
        }
    }

    // Section heading
    Text {
        x: 16.5
        y: 58.5
        text: qsTr("Block the following users from screen sharing with you:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Blocked users zebra table (16, 82, 372×244)
    Rectangle {
        x: 16
        y: 82
        width: 372
        height: 244
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#404040" : "#e8e8e8"
        clip: true

        // 7 alternating 36pt zebra bands inside border
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 7
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 36
                    width: parent.width
                    height: 36
                    color: (index % 2 === 1)
                        ? (root.dark ? "#292929" : "#f4f5f5")
                        : (root.dark ? "#1e1e1e" : "#ffffff")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.blockedUsers
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 36
                    color: index === root.selectedIndex
                        ? (root.dk ? "#0a58ca" : "#0064e1")
                        : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ opsz: 13 })
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Square gradient +|- button (16, 334, 45×20)
    Item {
        x: 16
        y: 334
        width: 45
        height: 20

        Canvas {
            id: addRemoveCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var dk = root.dark
                var grad = ctx.createLinearGradient(0, 1, 0, height - 1)
                if (dk) {
                    grad.addColorStop(0, "#454343")
                    grad.addColorStop(1, "#3f3d3d")
                } else {
                    grad.addColorStop(0, "#fafafa")
                    grad.addColorStop(1, "#f5f5f5")
                }
                ctx.fillStyle = grad
                ctx.fillRect(0.5, 0.5, width - 1, height - 1)

                ctx.strokeStyle = dk ? "#5b5959" : "#b4b4b4"
                ctx.lineWidth = 1
                ctx.strokeRect(0.5, 0.5, width - 1, height - 1)

                // Center divider
                ctx.fillStyle = dk ? "#848383" : "#b4b4b4"
                ctx.fillRect(22, 1, 1, height - 2)

                // + glyph
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.moveTo(11.25, 5.0)
                ctx.lineTo(11.25, 15.0)
                ctx.moveTo(6.25, 10.0)
                ctx.lineTo(16.25, 10.0)
                // - glyph
                ctx.moveTo(28.75, 10.0)
                ctx.lineTo(38.75, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0
            y: 0
            width: 22
            height: 20
            onClicked: root.userAdded()
        }
        MouseArea {
            x: 23
            y: 0
            width: 22
            height: 20
            onClicked: {
                if (root.selectedIndex >= 0)
                    root.userRemoved(root.selectedIndex)
            }
        }
    }
}
