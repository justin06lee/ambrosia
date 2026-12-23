// GameControllerGesturesPane.qml — Game Controller Home and Share button gesture settings pane
// Nib: CoreBluetoothUI.framework/DeviceOptionsControllerShareGestures.nib (340×145)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int homeLongIndex: 1
    property int shareDoubleIndex: 0
    property int shareLongIndex: 0

    readonly property var homeOptions: ["Off", "LaunchPad"]
    readonly property var shareOptions: ["Off", "Start/Stop Recording", "Capture Highlight"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color noteText: dark ? "#c9c9c9" : "#444444"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component GestureRow: Item {
        property string label: ""
        property string value: ""
        signal clicked()
        width: 340; height: 24
        Text {
            x: 18; y: 4; width: 139.5; height: 16
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Item {
            x: 165.5; y: 0; width: 174.5; height: 24
            Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
            Text {
                x: 11; anchors.verticalCenter: parent.verticalCenter
                text: parent.parent.value
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.ctrlText
            }
            Canvas {
                id: gcChev
                width: 12; height: 16
                anchors.right: parent.right; anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                Connections { target: root; function onDarkChanged() { gcChev.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlText
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                    ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                    ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; onClicked: parent.parent.clicked() }
        }
    }

    GestureRow {
        y: 0; label: "Home Long Press"; value: root.homeOptions[root.homeLongIndex]
        onClicked: root.homeLongIndex = (root.homeLongIndex + 1) % root.homeOptions.length
    }
    GestureRow {
        y: 34; label: "Share Double Press"; value: root.shareOptions[root.shareDoubleIndex]
        onClicked: root.shareDoubleIndex = (root.shareDoubleIndex + 1) % root.shareOptions.length
    }
    GestureRow {
        y: 68; label: "Share Long Press"; value: root.shareOptions[root.shareLongIndex]
        onClicked: root.shareLongIndex = (root.shareLongIndex + 1) % root.shareOptions.length
    }

    Text {
        x: 20; y: 100; width: 300
        wrapMode: Text.WordWrap
        text: "Capturing a highlight will instantly save the last 15 seconds of gameplay. This may reduce performance when playing games with a game controller."
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.noteText
    }
}
