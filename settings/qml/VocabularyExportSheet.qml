// VocabularyExportSheet.qml — macOS 27.3 Accessibility Voice Control Vocabulary Export sheet
// Nib: AccessibilitySettingsExtension.appex/VocabularyExportWindow.nib (411x164)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 411
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string selectedLanguage: matchNib ? "<<Do Not Localize>>" : "English (United States)"

    signal cancelled()
    signal continueRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 18; y: 20
        text: "Vocabulary Export"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 18; y: 44; width: 375
        text: "A file will be created containing vocabulary entries matching the selected language. Click Continue to specify file name and location."
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Text {
        x: 18; y: 84; width: 67.5
        horizontalAlignment: Text.AlignRight
        text: "Language:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 91.5; y: 80; width: 299.5; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedLanguage
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }

        Canvas {
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.3)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(7.8, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.7)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(7.8, 7.7)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
        }
    }

    Rectangle {
        x: 222; y: 120; width: 78.5; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 312.5; y: 120; width: 78.5; height: 24; radius: 6
        color: contMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: contMa
            anchors.fill: parent
            onClicked: root.continueRequested()
        }
    }
}
