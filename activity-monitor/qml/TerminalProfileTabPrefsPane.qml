import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Tab pane
// (TTAppPreferences.nib -> Profiles -> Tab, 433x444).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 444

    property bool dark: Theme.dark
    property bool showWorkingDir: true
    property bool showPath: true
    property bool showActiveProcess: true
    property bool showArguments: true
    property bool showTtyName: true
    property bool showOtherItems: true
    property bool showActivityIndicator: true

    signal docEscapeSequenceClicked()
    signal titleEscapeSequenceClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color textLink: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallCheck: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(5.9, 9.8)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 17; y: 6; width: 60; height: 14
        text: "Title"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    SmallCheck {
        x: 17; y: 28; width: 200
        checked: root.showWorkingDir
        label: "Working directory or document"
        onToggled: root.showWorkingDir = !root.showWorkingDir
    }

    SmallCheck {
        x: 34; y: 48; width: 80
        checked: root.showPath
        label: "Path"
        onToggled: root.showPath = !root.showPath
    }

    Text {
        x: 34; y: 70; width: 95; height: 11
        text: "Escape sequence…"
        color: root.textLink
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.docEscapeSequenceClicked()
        }
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }

    SmallCheck {
        x: 17; y: 89; width: 150
        checked: root.showActiveProcess
        label: "Active process name"
        onToggled: root.showActiveProcess = !root.showActiveProcess
    }

    SmallCheck {
        x: 34; y: 109; width: 100
        checked: root.showArguments
        label: "Arguments"
        onToggled: root.showArguments = !root.showArguments
    }

    SmallCheck {
        x: 17; y: 129; width: 100
        checked: root.showTtyName
        label: "TTY name"
        onToggled: root.showTtyName = !root.showTtyName
    }

    SmallCheck {
        x: 17; y: 161; width: 270
        checked: root.showOtherItems
        label: "Show other items when there is a custom title"
        onToggled: root.showOtherItems = !root.showOtherItems
    }

    Text {
        x: 34; y: 183; width: 382; height: 22
        text: "A custom tab title may be displayed on its own or with the other items. The current document is always displayed (when selected)."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 9
        wrapMode: Text.WordWrap
        lineHeight: 11
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }

    Text {
        x: 34; y: 213; width: 95; height: 11
        text: "Escape sequence…"
        color: root.textLink
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.titleEscapeSequenceClicked()
        }
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }

    SmallCheck {
        x: 17; y: 242; width: 160
        checked: root.showActivityIndicator
        label: "Show activity indicator"
        onToggled: root.showActivityIndicator = !root.showActivityIndicator
    }

    Text {
        x: 34; y: 264; width: 382; height: 22
        text: "Displayed while there is output or process activity (spawn, change state, exit). Also displays the process name when not displayed in the tab title."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 9
        wrapMode: Text.WordWrap
        lineHeight: 11
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 414; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
