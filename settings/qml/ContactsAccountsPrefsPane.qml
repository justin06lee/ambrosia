// Contacts Accounts Preferences Pane (macOS 27.3 ABAccountsPreferencesModule.nib, 530×389 pt)
// 530x389 pt Contacts Accounts pane with bottom-left [+ | - | ] segmented bar
// and bottom-right circular Help button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 530
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal addAccountClicked()
    signal removeAccountClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnColor: dark ? "#353333" : "#ebebeb"
    readonly property color fgColor: dark ? "#e0e0e0" : "#242424"
    readonly property color dividerColor: dark ? "#646363" : "#b4b4b4"

    onDarkChanged: segCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Segmented [+ | - | ] bar (x=20, y=321, w=132, h=24, r=5)
    Rectangle {
        x: 20; y: 321; width: 132; height: 24; radius: 5
        color: root.btnColor

        // Dividers at local x = 34, 68 (global 54, 88, y = 5..19 -> global 326..340)
        Rectangle { x: 34; y: 5; width: 1; height: 14; color: root.dividerColor }
        Rectangle { x: 68; y: 5; width: 1; height: 14; color: root.dividerColor }

        Canvas {
            id: segCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                // Plus at local center (17.25, 11.75), span 10.5pt
                ctx.beginPath()
                ctx.moveTo(12.25, 11.75); ctx.lineTo(22.25, 11.75)
                ctx.moveTo(17.25, 6.75);  ctx.lineTo(17.25, 16.75)
                ctx.stroke()
                // Minus at local center (51.25, 11.75), span 10.5pt
                ctx.beginPath()
                ctx.moveTo(46.25, 11.75); ctx.lineTo(56.25, 11.75)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 34; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addAccountClicked()
        }
        MouseArea {
            x: 34; y: 0; width: 34; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeAccountClicked()
        }
    }

    // Bottom-right Help circle (x=495, y=350, 24x24)
    Rectangle {
        x: 495; y: 350; width: 24; height: 24; radius: 12
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
