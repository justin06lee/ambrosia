// macOS 27.3 Golden Gate Keychain Access Certificate Preference Attributes tab pane (CertificatePrefEditor-Attributes_t0i0-534x326).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 534
    implicitHeight: 326

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string itemName: ""
    property string itemWhere: ""
    property var certificates: [""]
    property int certificateIndex: 0
    property string certificateDetails: ""
    property bool dirty: false

    signal certificateChanged(int index)
    signal saveRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 23
        width: 128
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 154.5
        y: 18
        width: 360.5
        height: 24
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.itemName
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.itemName = text
                root.dirty = true
            }
        }
    }

    Text {
        x: 20
        y: 50
        width: 128
        horizontalAlignment: Text.AlignRight
        text: "Where:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 154.5
        y: 45
        width: 360.5
        height: 24
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.itemWhere
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.itemWhere = text
                root.dirty = true
            }
        }
    }

    Text {
        x: 20
        y: 79.5
        width: 128
        horizontalAlignment: Text.AlignRight
        text: "Preferred Certificate:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 155.5
        y: 76
        width: 190
        height: 20
        radius: 5
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 9
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.certificates[root.certificateIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: certChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e6e6e6" : "#1f1f1f"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2.2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 9.8); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.certificates.length > 1) {
                    root.certificateIndex = (root.certificateIndex + 1) % root.certificates.length
                    root.dirty = true
                    root.certificateChanged(root.certificateIndex)
                }
            }
        }
    }

    Rectangle {
        x: 20
        y: 105
        width: 494
        height: 174
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Text {
            anchors.fill: parent
            anchors.margins: 10
            wrapMode: Text.WordWrap
            text: root.certificateDetails
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        x: 419.5
        y: 287
        width: 94.5
        height: 20
        radius: 5
        color: root.dirty
               ? (root.dark ? "#363636" : "#efefef")
               : (root.dark ? "#2a2a2a" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: "Save Changes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dirty
                   ? (root.dark ? "#e0e0e0" : "#242424")
                   : (root.dark ? "#616060" : "#b8b8b8")
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.dirty
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.dirty = false
                root.saveRequested()
            }
        }
    }
}
