// FontStyleSelectSheet.qml — AppKit Font Styles select matching text sheet
// Nib: AppKit.framework/NSFontOptionsPanel.nib "Select Styles" (288×148)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 288
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool byFontFamily: true
    property bool byStyle: true
    property bool byFont: true
    property bool byRuler: true
    property int scopeIndex: 0

    signal cancelClicked()
    signal selectClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: scChk
                anchors.fill: parent
                visible: parent.parent.checked
                onVisibleChanged: requestPaint()
                Connections { target: root; function onDarkChanged() { scChk.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.9); ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0
            text: parent.label
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    SmallCheck { x: 20; y: 20; width: 132; label: "Select by font family"; checked: root.byFontFamily; onToggled: root.byFontFamily = !root.byFontFamily }
    SmallCheck { x: 172.5; y: 20; width: 100; label: "Select by style"; checked: root.byStyle; onToggled: root.byStyle = !root.byStyle }
    SmallCheck { x: 20; y: 40; width: 132; label: "Select by font"; checked: root.byFont; onToggled: root.byFont = !root.byFont }
    SmallCheck { x: 172.5; y: 40; width: 100; label: "Select by ruler"; checked: root.byRuler; onToggled: root.byRuler = !root.byRuler }

    // 2 scope radios
    Repeater {
        model: [
            { y: 66, lbl: "Select within entire document", idx: 0 },
            { y: 82, lbl: "Select within existing selection", idx: 1 }
        ]
        delegate: Item {
            required property var modelData
            x: 17; y: modelData.y; width: 195; height: 14
            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.scopeIndex === modelData.idx ? root.cbOnBg : root.cbOffBg
                Rectangle {
                    anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                    visible: root.scopeIndex === modelData.idx
                    color: root.checkInk
                }
            }
            Text {
                x: 19; y: 0
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.labelText
            }
            MouseArea { anchors.fill: parent; onClicked: root.scopeIndex = modelData.idx }
        }
    }

    Rectangle {
        x: 116; y: 112; width: 72; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 196; y: 112; width: 72; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Select"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.selectClicked() }
    }
}
