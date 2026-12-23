import QtQuick
import Ambrosia

// Keychain Access Control pane, pixel-matched to macOS 27.3 Golden Gate
// Keychain Access.app ACLEditor.nib (488×294 pt).
Rectangle {
    id: root

    implicitWidth: 488
    implicitHeight: 294
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool allowAll: true
    property bool askPassword: false
    property string displayLabel: "foo"
    property string statusText: "Status text (do not localize)"
    property bool canSave: false

    signal addAppClicked()
    signal removeAppClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledInk: dark ? "#616060" : "#b8b8b8"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color pmFill: dark ? "#454343" : "#efefef"
    readonly property color pmBorder: dark ? "#5b5959" : "#afafaf"

    // Radio 1: Allow all applications
    Item {
        x: 18; y: 17; width: 240; height: 14
        Rectangle {
            width: 14; height: 14; radius: 7
            color: root.allowAll ? root.checkOnFill : root.checkOffFill
            Rectangle { visible: root.allowAll; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.checkOnTick }
        }
        Text { x: 19; y: 0; height: 14; text: "Allow all applications to access this item"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allowAll = true }
    }

    // Radio 2: Confirm before allowing access
    Item {
        x: 18; y: 33; width: 240; height: 14
        Rectangle {
            width: 14; height: 14; radius: 7
            color: !root.allowAll ? root.checkOnFill : root.checkOffFill
            Rectangle { visible: !root.allowAll; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.checkOnTick }
        }
        Text { x: 19; y: 0; height: 14; text: "Confirm before allowing access"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allowAll = false }
    }

    // Indented checkbox: Ask for Keychain password
    Item {
        x: 36; y: 54; width: 175; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.askPassword ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.askPassword
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Ask for Keychain password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.askPassword = !root.askPassword }
    }

    Text { x: 270; y: 20; width: 199; height: 16; text: root.statusText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight }

    Text { x: 273; y: 62; width: 72; height: 14; text: "Display label:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 351; y: 57; width: 118; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 7; y: 0; width: parent.width - 14; height: 24; text: root.displayLabel; onTextChanged: root.displayLabel = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter }
    }

    Text { x: 19; y: 85; width: 250; height: 14; text: "Always allow access by these applications:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    // Applications table
    Rectangle {
        x: 20; y: 103; width: 448; height: 139
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Text { x: 11; y: 8; height: 14; text: "Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrLine }
        Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: root.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    // + / - square buttons (exact macOS 27.3 smallSquare stepped gradient)
    Rectangle {
        x: 20; y: 254; width: 24; height: 20
        color: "transparent"
        border.width: 1; border.color: root.pmBorder
        Canvas {
            id: plusBtnCanvas
            x: 1; y: 1; width: 22; height: 18
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                var rows = dk
                    ? ["#3b3939","#3b3939","#3b3939","#3c3a3a","#3c3a3a","#3c3a3a","#3c3a3a","#3d3b3b","#3d3b3b","#3d3b3b","#3e3c3c","#3e3c3c","#3e3c3c","#3f3d3d","#3f3d3d","#3f3d3d","#3f3e3e","#3f3e3e","#3f3e3e","#403f3f","#403f3f","#403f3f","#413f3f","#413f3f","#413f3f","#424040","#424040","#424040","#434141","#434141","#434141","#444242","#444242","#444242","#444242","#454343"]
                    : ["#e3e3e3","#e4e4e4","#e5e5e5","#e5e5e5","#e6e6e6","#e7e7e7","#e8e8e8","#e9e9e9","#e9e9e9","#eaeaea","#ebebeb","#ececec","#ececec","#ededed","#eeeeee","#eeeeee","#efefef","#f0f0f0","#f0f0f0","#f1f1f1","#f1f1f1","#f2f2f2","#f2f2f2","#f2f2f2","#f3f3f3","#f3f3f3","#f4f4f4","#f4f4f4","#f5f5f5","#f5f5f5","#f5f5f5","#f6f6f6","#f6f6f6","#f6f6f6","#f7f7f7","#f7f7f7"]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i]
                    ctx.fillRect(0, i * 0.5, width, 0.5)
                }
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(11, 4.5); ctx.lineTo(11, 13.5); ctx.moveTo(6.5, 9); ctx.lineTo(15.5, 9); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addAppClicked() }
    }
    Rectangle {
        x: 43; y: 254; width: 24; height: 20
        color: "transparent"
        border.width: 1; border.color: root.pmBorder
        Canvas {
            id: minusBtnCanvas
            x: 1; y: 1; width: 22; height: 18
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                var rows = dk
                    ? ["#3b3939","#3b3939","#3b3939","#3c3a3a","#3c3a3a","#3c3a3a","#3c3a3a","#3d3b3b","#3d3b3b","#3d3b3b","#3e3c3c","#3e3c3c","#3e3c3c","#3f3d3d","#3f3d3d","#3f3d3d","#3f3e3e","#3f3e3e","#3f3e3e","#403f3f","#403f3f","#403f3f","#413f3f","#413f3f","#413f3f","#424040","#424040","#424040","#434141","#434141","#434141","#444242","#444242","#444242","#444242","#454343"]
                    : ["#e3e3e3","#e4e4e4","#e5e5e5","#e5e5e5","#e6e6e6","#e7e7e7","#e8e8e8","#e9e9e9","#e9e9e9","#eaeaea","#ebebeb","#ececec","#ececec","#ededed","#eeeeee","#eeeeee","#efefef","#f0f0f0","#f0f0f0","#f1f1f1","#f1f1f1","#f2f2f2","#f2f2f2","#f2f2f2","#f3f3f3","#f3f3f3","#f4f4f4","#f4f4f4","#f5f5f5","#f5f5f5","#f5f5f5","#f6f6f6","#f6f6f6","#f6f6f6","#f7f7f7","#f7f7f7"]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i]
                    ctx.fillRect(0, i * 0.5, width, 0.5)
                }
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(6.5, 9); ctx.lineTo(15.5, 9); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeAppClicked() }
    }
    Rectangle { x: 43; y: 255; width: 1; height: 18; color: root.dark ? "#848383" : "#afafaf" }

    Rectangle {
        x: 373.5; y: 254; width: 94.5; height: 20; radius: 5
        color: root.canSave ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Save Changes"; color: root.canSave ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canSave; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.saveClicked() }
    }
}
