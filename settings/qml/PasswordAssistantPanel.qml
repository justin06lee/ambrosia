import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string passwordType: "Letters & Numbers"
    property string suggestion: root.matchNib ? (root.dark ? "cxZ4Qn7RvRJ7" : "te7NtljDkzQE") : "cxZ4Qn7RvRJ7"
    property int passwordLength: 12

    implicitWidth: 332
    implicitHeight: 225
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color trackFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color trackBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: root.dark ? "#5a5959" : "#bdbdbd"
    readonly property color tipsFill: root.dark ? "#565656" : "#ffffff"
    readonly property color tipsBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color tipsCornerFill: root.dark ? "#5f5f5f" : "#fafafa"
    readonly property color tipsCornerBorder: root.dark ? "#666666" : "#f0f0f0"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    // Row 1: Type
    Text {
        x: 10; y: 13; width: 66.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Type:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 80.5; y: 10; width: 239.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.passwordType; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    // Row 2: Suggestion ComboBox
    Text {
        x: 10; y: 41; width: 66.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Suggestion:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 79.5; y: 37; width: 241.5; height: 22; radius: 6
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 5
            color: root.fieldFill
            TextInput {
                x: 6; y: 0; width: parent.width - 30; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.suggestion; onTextEdited: root.suggestion = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
            Rectangle {
                x: parent.width - 22; y: 3; width: 19; height: 14; radius: 3.5
                color: root.dark ? "#2c2c2c" : "#e9e9e9"
                Canvas {
                    anchors.fill: parent
                    property color ink: root.btnText
                    onInkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(6.5, 5.4); ctx.lineTo(9.5, 8.6); ctx.lineTo(12.5, 5.4); ctx.stroke()
                    }
                }
            }
        }
    }

    // Row 3: Length slider (24 ticks) + numeric readout
    Text {
        x: 10; y: 72; width: 66.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Length:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Item {
        x: 80.5; y: 70; width: 217.5; height: 18
        readonly property real frac: Math.max(0, Math.min(1, (root.passwordLength - 8) / 23.0))
        readonly property real thumbX: Math.round(frac * (width - 10))
        // 24 tick dots below track
        Repeater {
            model: 24
            Rectangle {
                x: Math.round((4.7 + index * (207.6 / 23.0)) * 2) / 2 - 0.75
                y: 14.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
            }
        }
        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.trackBg
            Rectangle {
                x: 0; y: 0; width: parent.parent.thumbX + 5; height: 4; radius: 2
                color: root.trackFill
            }
        }
        Rectangle {
            x: parent.thumbX; y: 0.5; width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
    }
    Text {
        x: 304; y: 72.5; width: 18; height: 13
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: String(root.passwordLength); color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 10; renderType: Text.NativeRendering
    }

    // Row 4: Quality bar (SFEntropyBarView, 80.5, 96, 239.5x22)
    Text {
        x: 10; y: 100; width: 66.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Quality:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 81.5; y: 97; width: 237.5; height: 20; radius: 4
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: "#000000"
        clip: true
        // Glossy top-half highlight band on Dark (y=98..107)
        Rectangle {
            visible: root.dark
            x: 1; y: 1; width: parent.width - 2; height: 9
            color: "#787878"
        }
        // Subtle top beveled inner rim (#4b4b4b + #666666)
        Rectangle { x: 2; y: 0;   width: parent.width - 4; height: 0.5; color: "#4b4b4b" }
        Rectangle { x: 2; y: 0.5; width: parent.width - 4; height: 0.5; color: "#666666" }
    }

    // Horizontal divider
    Rectangle { x: 0; y: 125.5; width: 332; height: 1; color: root.sepColor }

    // Tips section
    Text {
        x: 8; y: 135; width: 28; height: 13
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Tips:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 10; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 10; y: 153; width: 310; height: 60
        color: root.tipsFill
        border.width: 1
        border.color: root.tipsBorder
        // Classic bottom-right scroller corner well (17x17)
        Rectangle {
            x: parent.width - 18; y: parent.height - 18; width: 17; height: 17
            color: root.tipsCornerFill
            Rectangle { x: 0; y: 0; width: parent.width; height: 0.5; color: root.tipsCornerBorder }
            Rectangle { x: 0; y: 0; width: 0.5; height: parent.height; color: root.tipsCornerBorder }
        }
    }
}
