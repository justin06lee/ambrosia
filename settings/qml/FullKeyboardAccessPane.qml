// FullKeyboardAccessPane.qml — macOS 27.3 Accessibility Full Keyboard Access preferences pane
// Nib: AccessibilitySettingsExtension.appex/KeyboardAccess.nib (433×332)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 433
    implicitHeight: 332
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool fullKeyboardAccessEnabled: true
    signal optionsClicked()
    signal keyboardPreferencesClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbChkInk: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 20; y: 20; width: 393
        text: "Tab through all controls, including window chrome and desktop/device services"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Rectangle {
        x: 20; y: 60; width: 16; height: 16; radius: 4.5
        color: root.fullKeyboardAccessEnabled ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: fkaChk
            anchors.fill: parent
            visible: root.fullKeyboardAccessEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbChkInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { fkaChk.requestPaint() } }
        }
    }
    Text {
        x: 42; y: 60; height: 16
        text: "Enable Full Keyboard Access"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 20; y: 58; width: 220; height: 20
        onClicked: { root.fullKeyboardAccessEnabled = !root.fullKeyboardAccessEnabled; fkaChk.requestPaint() }
    }

    Rectangle {
        x: 331; y: 56; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked() }
    }

    Text {
        x: 36; y: 266; width: 361; height: 14
        text: "Additional keyboard shortcuts can be set in Keyboard preferences:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 132.5; y: 288; width: 168.5; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Keyboard Preferences…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.keyboardPreferencesClicked() }
    }
}
