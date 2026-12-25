import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Window pane
// (TTAppPreferences.nib -> Profiles -> Window, 433x473).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 473

    property bool dark: Theme.dark
    property string customTitle: ""
    property bool showWorkingDir: true
    property bool showPath: true
    property bool showActiveProcess: true
    property bool showArguments: true
    property bool showShellCommand: true
    property bool showProfileName: true
    property bool showTtyName: true
    property bool showDimensions: true
    property bool showCommandKey: true
    property string columnsText: "128"
    property string rowsText: "128"
    property bool smoothResize: true
    property bool limitScrollbackMemory: true
    property string scrollbackRowsText: "10,000"
    property bool restoreTextOnReopen: true
    property string restoredRowsText: "10,000"
    property bool insertBookmark: true
    property bool showMinimizedStatus: true

    signal escapeSequenceClicked()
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
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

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
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component SmallRadio: Item {
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Rectangle {
                visible: parent.parent.checked
                x: 4.75; y: 4.75; width: 4.5; height: 4.5; radius: 2.25
                color: root.ctrlMark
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
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    component SmallField: Rectangle {
        property string value: ""
        signal edited(string t)
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: parent.value
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: parent.edited(text)
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    // Title section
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
    SmallField {
        x: 16; y: 27; width: 401
        value: root.customTitle
        onEdited: (t) => root.customTitle = t
    }

    SmallCheck { x: 17; y: 58; width: 195; checked: root.showWorkingDir; label: "Working directory or document"; onToggled: root.showWorkingDir = !root.showWorkingDir }
    SmallCheck { x: 34; y: 78; width: 70; checked: root.showPath; label: "Path"; onToggled: root.showPath = !root.showPath }
    Text {
        x: 34; y: 101.5; width: 95; height: 11
        text: "Escape sequence…"
        color: root.textLink
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        MouseArea { anchors.fill: parent; onClicked: root.escapeSequenceClicked() }
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }
    SmallCheck { x: 17; y: 122; width: 140; checked: root.showActiveProcess; label: "Active process name"; onToggled: root.showActiveProcess = !root.showActiveProcess }
    SmallCheck { x: 34; y: 142; width: 95; checked: root.showArguments; label: "Arguments"; onToggled: root.showArguments = !root.showArguments }

    SmallCheck { x: 217; y: 58; width: 145; checked: root.showShellCommand; label: "Shell command name"; onToggled: root.showShellCommand = !root.showShellCommand }
    SmallCheck { x: 217; y: 78; width: 105; checked: root.showProfileName; label: "Profile name"; onToggled: root.showProfileName = !root.showProfileName }
    SmallCheck { x: 217; y: 98; width: 90; checked: root.showTtyName; label: "TTY name"; onToggled: root.showTtyName = !root.showTtyName }
    SmallCheck { x: 217; y: 120; width: 95; checked: root.showDimensions; label: "Dimensions"; onToggled: root.showDimensions = !root.showDimensions }
    SmallCheck { x: 217; y: 142; width: 110; checked: root.showCommandKey; label: "Command key"; onToggled: root.showCommandKey = !root.showCommandKey }

    // Window Size section
    Text {
        x: 17; y: 174; width: 90; height: 14
        text: "Window Size"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Text {
        x: 15; y: 200; width: 53.5; height: 14
        text: "Columns:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallField {
        x: 73.5; y: 195; width: 48
        value: root.columnsText
        onEdited: (t) => root.columnsText = t
    }
    Text {
        x: 175.5; y: 200; width: 35.5; height: 14
        text: "Rows:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallField {
        x: 216; y: 195; width: 48
        value: root.rowsText
        onEdited: (t) => root.rowsText = t
    }
    SmallCheck { x: 17; y: 222; width: 110; checked: root.smoothResize; label: "Smooth resize"; onToggled: root.smoothResize = !root.smoothResize }

    // Scrollback section
    Text {
        x: 17; y: 254; width: 80; height: 14
        text: "Scrollback"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallRadio { x: 14; y: 276; width: 165; checked: root.limitScrollbackMemory; label: "Limit to available memory"; onClicked: root.limitScrollbackMemory = true }
    SmallRadio { x: 14; y: 292; width: 165; checked: !root.limitScrollbackMemory; label: "Limit number of rows to:"; onClicked: root.limitScrollbackMemory = false }
    SmallField {
        x: 216; y: 283; width: 48
        value: root.scrollbackRowsText
        onEdited: (t) => root.scrollbackRowsText = t
    }

    // Resume section
    Text {
        x: 17; y: 324; width: 65; height: 14
        text: "Resume"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallCheck { x: 17; y: 346; width: 230; checked: root.restoreTextOnReopen; label: "Restore text when reopening windows"; onToggled: root.restoreTextOnReopen = !root.restoreTextOnReopen }
    Text {
        x: 34; y: 372; width: 179; height: 14
        text: "Limit number of restored rows to:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallField {
        x: 216; y: 367; width: 48
        value: root.restoredRowsText
        onEdited: (t) => root.restoredRowsText = t
    }
    SmallCheck { x: 34; y: 394; width: 215; checked: root.insertBookmark; label: "Insert bookmark after restored text"; onToggled: root.insertBookmark = !root.insertBookmark }

    // Minimized Windows section
    Text {
        x: 17; y: 426; width: 130; height: 14
        text: "Minimized Windows"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallCheck { x: 17; y: 448; width: 280; checked: root.showMinimizedStatus; label: "Display status and current contents in the Dock"; onToggled: root.showMinimizedStatus = !root.showMinimizedStatus }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 443; width: 24; height: 24; radius: 12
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
        MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
