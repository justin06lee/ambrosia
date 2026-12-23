import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 386
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var languages: matchNib ? ["Item 1"] : ["English", "Spanish", "French", "German"]
    property int selectedLanguageIndex: 0

    signal cancelClicked()
    signal addPronounsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color chevronColor: dark ? "#dcdcdc" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Heading (18, 20, 196, 19)
    Text {
        x: 18
        y: 20
        width: 240
        height: 19
        text: "Add personalized pronouns:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.primaryText
    }

    // Language row (26, 55) + popup (99.5, 51, 86, 24)
    Text {
        x: 26
        y: 55
        width: 67.5
        height: 16
        text: "Language:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 99.5
        y: 51
        width: 86
        height: 24
        radius: 6
        color: popMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 10
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.languages[root.selectedLanguageIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: langChev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { langChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.selectedLanguageIndex = (root.selectedLanguageIndex + 1) % root.languages.length
        }
    }

    // Cancel & Add Pronouns buttons
    Rectangle {
        x: 178.5
        y: 108
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 256.5
        y: 108
        width: 109.5
        height: 24
        radius: 6
        color: addMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Add Pronouns"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addPronounsClicked()
        }
    }
}
