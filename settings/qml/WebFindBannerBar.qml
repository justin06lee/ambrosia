// macOS 27.3 Golden Gate WebKit / Safari Wide Find Banner bar — pixel-matched to
// WideFindBanner (704x43) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 704
    implicitHeight: 43
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int matchModeIndex: 1
    property var matchModes: ["Contains", "Begins with"]
    property string query: ""

    signal findPrevious()
    signal findNext()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldBorder: dark ? "#2e2c2c" : "#ebebeb"
    readonly property color inputText: dark ? "#fafafa" : "#060606"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"
    readonly property color segDividerColor: dark ? "#646363" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Match mode popup ("Begins with")
    Rectangle {
        x: 102.5
        y: 11.5
        width: 100.5
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            x: 10
            y: 0
            width: 72
            height: 20
            text: root.matchModes[root.matchModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: modeChevron
            x: 84
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(4.75, 1.75)
                ctx.lineTo(7.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(4.75, 10.25)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { modeChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.matchModeIndex = (root.matchModeIndex + 1) % root.matchModes.length
        }
    }

    // Pill search field (outer 1pt border)
    Rectangle {
        x: 210
        y: 10.5
        width: 284
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchGlass
            x: 6
            y: 4
            width: 13
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.placeholderColor
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.5, 5.5, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.3, 8.3)
                ctx.lineTo(11.3, 11.3)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { searchGlass.requestPaint() }
            }
        }

        Text {
            x: 24
            y: 4
            width: 250
            height: 14
            text: "Search"
            visible: findInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: findInput
            x: 24
            y: 4
            width: 250
            height: 14
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.query = text
        }
    }

    // Segmented prev / next control
    Rectangle {
        x: 504
        y: 9.5
        width: 38
        height: 24
        radius: 6
        color: root.ctrlFill

        Rectangle {
            x: 19
            y: 5
            width: 1
            height: 14
            color: root.segDividerColor
        }

        MouseArea {
            x: 0; y: 0; width: 19; height: 24
            onClicked: root.findPrevious()
        }

        MouseArea {
            x: 19; y: 0; width: 19; height: 24
            onClicked: root.findNext()
        }
    }

    // Done button
    Rectangle {
        x: 550
        y: 9.5
        width: 51.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
