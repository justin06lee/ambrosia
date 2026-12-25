// macOS 27.3 Golden Gate VoiceOver Utility Verbosity Announcements tab pane (Verbosity-AnnouncementsTab, 552x433).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 552
    implicitHeight: 433

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property bool announceMouseWindow: true
    property bool announceModifier: false
    property bool announceCapsLock: false
    property bool speakTableHeader: false
    property bool autoSpeakDialogText: false
    property bool speakZoomChanges: false
    property bool speakCursorMagChanges: false
    property var toneOptions: ["Play Tone", "Speak", "Do Nothing"]
    property int statusTextIndex: 0
    property int progressIndex: 0
    property int rowCountIndex: 2
    property int systemDialogIndex: 0
    property var sizeUnitOptions: ["Points", "Inches", "Millimeters"]
    property int sizeUnitIndex: 0
    property bool speakUnderMouse: true
    property real mouseDelay: 0.505
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 105; width: 380; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component PopupRow: Item {
        property string label: ""
        property var items: []
        property int currentIndex: 0
        signal picked(int index)
        width: 552; height: 24

        Text {
            x: 10; width: 364
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 382.5; y: 0; width: 159.5; height: 24; radius: 6
            color: root.dark ? "#363636" : "#efefef"

            Text {
                x: 12; width: parent.width - 30
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: parent.parent.items[parent.parent.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }

            Canvas {
                id: chev
                x: parent.width - 19; y: 4; width: 13; height: 16
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                    ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.parent.picked((parent.parent.currentIndex + 1) % parent.parent.items.length)
            }
        }
    }

    CheckControl { y: 14; label: "Announce when mouse cursor enters a window"; checked: root.announceMouseWindow; onToggled: { root.announceMouseWindow = !root.announceMouseWindow; root.settingsEdited() } }
    CheckControl { y: 36; label: "Announce when a modifier key is pressed"; checked: root.announceModifier; onToggled: { root.announceModifier = !root.announceModifier; root.settingsEdited() } }
    CheckControl { y: 58; label: "Announce when the Caps Lock key is pressed"; checked: root.announceCapsLock; onToggled: { root.announceCapsLock = !root.announceCapsLock; root.settingsEdited() } }

    CheckControl { y: 88; label: "Speak header when navigating across a table row"; checked: root.speakTableHeader; onToggled: { root.speakTableHeader = !root.speakTableHeader; root.settingsEdited() } }
    CheckControl { y: 110; label: "Automatically speak text in dialog boxes"; checked: root.autoSpeakDialogText; onToggled: { root.autoSpeakDialogText = !root.autoSpeakDialogText; root.settingsEdited() } }
    CheckControl { y: 132; label: "Speak Zoom magnification changes"; checked: root.speakZoomChanges; onToggled: { root.speakZoomChanges = !root.speakZoomChanges; root.settingsEdited() } }
    CheckControl { y: 154; label: "Speak VoiceOver cursor magnification changes"; checked: root.speakCursorMagChanges; onToggled: { root.speakCursorMagChanges = !root.speakCursorMagChanges; root.settingsEdited() } }

    PopupRow { y: 229; label: "When status text changes under VoiceOver cursor:"; items: root.toneOptions; currentIndex: root.statusTextIndex; onPicked: function(i) { root.statusTextIndex = i; root.settingsEdited() } }
    PopupRow { y: 254; label: "When progress indicator changes under VoiceOver cursor:"; items: root.toneOptions; currentIndex: root.progressIndex; onPicked: function(i) { root.progressIndex = i; root.settingsEdited() } }
    PopupRow { y: 279; label: "When number of rows change under VoiceOver cursor:"; items: root.toneOptions; currentIndex: root.rowCountIndex; onPicked: function(i) { root.rowCountIndex = i; root.settingsEdited() } }
    PopupRow { y: 304; label: "When system dialogs are displayed:"; items: root.toneOptions; currentIndex: root.systemDialogIndex; onPicked: function(i) { root.systemDialogIndex = i; root.settingsEdited() } }
    PopupRow { y: 329; label: "Speak size and position in:"; items: root.sizeUnitOptions; currentIndex: root.sizeUnitIndex; onPicked: function(i) { root.sizeUnitIndex = i; root.settingsEdited() } }

    CheckControl { y: 368; label: "Speak text under mouse after delay:"; checked: root.speakUnderMouse; onToggled: { root.speakUnderMouse = !root.speakUnderMouse; root.settingsEdited() } }

    Item {
        id: mouseSlider
        x: 173; y: 392; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.mouseDelay + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 5
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 4.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.mouseDelay
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.mouseDelay = Math.max(0, Math.min(1, (mx - 10) / (mouseSlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 168; y: 410
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 348; y: 410; width: 44.5
        horizontalAlignment: Text.AlignRight
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
