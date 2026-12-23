import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 166
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool allowContactEditing: false
    property int communicationMode: 1
    property int contactCount: 0

    signal editSpecificContactsClicked()
    signal editContactsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color ctrlOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Allow contact editing checkbox (0, 0)
    Item {
        x: 0
        y: 0
        width: 160
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 3.5
            color: root.allowContactEditing ? root.ctrlOnBg : root.ctrlOffBg

            Canvas {
                id: editChk
                anchors.fill: parent
                visible: root.allowContactEditing
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlGlyph
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { editChk.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: "Allow contact editing"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowContactEditing = !root.allowContactEditing
        }
    }

    // Section heading (0, 38)
    Text {
        x: 0
        y: 38
        width: 300
        height: 16
        text: "During downtime, allow communication with:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Specific Contacts radio (0, 62) + Edit… button (137, 58, 58, 24)
    Item {
        x: 0
        y: 62
        width: 132
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 7
            color: root.communicationMode === 0 ? root.ctrlOnBg : root.ctrlOffBg

            Rectangle {
                visible: root.communicationMode === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.ctrlGlyph
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: "Specific Contacts"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.communicationMode = 0
        }
    }

    Rectangle {
        x: 137
        y: 58
        width: 58
        height: 24
        radius: 6
        color: edit1Ma.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Edit…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: edit1Ma
            anchors.fill: parent
            onClicked: root.editSpecificContactsClicked()
        }
    }

    // Second radio option (0, 84)
    Item {
        x: 0
        y: 84
        width: 180
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 7
            color: root.communicationMode === 1 ? root.ctrlOnBg : root.ctrlOffBg

            Rectangle {
                visible: root.communicationMode === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.ctrlGlyph
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: root.matchNib ? "Do Not Localize" : "Everyone"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.communicationMode = 1
        }
    }

    // Helper caption (0, 108)
    Text {
        x: 0
        y: 108
        width: 450
        height: 14
        text: root.matchNib ? "Do Not Localize" : "Emergency calls are always allowed."
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    // Contacts: 0 Edit… row (y=142..166)
    Text {
        x: 0
        y: 146
        width: 62.5
        height: 16
        text: "Contacts:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 60.5
        y: 146
        width: 16
        height: 16
        text: String(root.contactCount)
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.primaryText
    }

    Rectangle {
        x: 79.5
        y: 142
        width: 58
        height: 24
        radius: 6
        color: edit2Ma.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Edit…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: edit2Ma
            anchors.fill: parent
            onClicked: root.editContactsClicked()
        }
    }
}
