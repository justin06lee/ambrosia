// QuartzQuickTimePlayerPane.qml — Quartz Composer Movie Importer / QuickTime Player inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/ExtraPatches.plugin/QCQuickTimePlayerUI-view-300x472 (300x472)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 472
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool asyncMode: false
    property string frameWidth: "0"
    property string frameHeight: "0"
    property int scalingIndex: 0
    property bool highQualityHint: false
    property bool deinterlaceHint: false
    property bool enableCleanAperture: false
    property bool disableColorCorrection: false

    readonly property var scalingItems: ["Stretch", "Fit", "Fill"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardSep: dark ? "#454343" : "#dedede"
    readonly property color cardPopupBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardCbOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCbOnBg: dark ? "#484646" : "#d5d5d5"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color cbLabelText: dark ? "#e0e0e0" : "#242424"
    readonly property color dimNoteText: "#505050"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    component CardCheck: Item {
        id: chk
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: chk.checked ? root.cardCbOnBg : root.cardCbOffBg
            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: chk.checked
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { tickCanvas.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 9.9)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 1
            text: chk.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.cbLabelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: chk.toggled()
        }
    }

    component CardField: Rectangle {
        id: fld
        property string text: ""
        signal edited(string v)
        width: 42; height: 21; radius: 5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: fld.text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: fld.edited(text)
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Card 1: Asynchronous Mode (17, 8, 266x130)
    Rectangle {
        x: 17; y: 8; width: 266; height: 130; radius: 10
        color: root.cardBg

        CardCheck {
            x: 13; y: 9; width: 162
            label: "Asynchronous Mode"
            checked: root.asyncMode
            onToggled: root.asyncMode = !root.asyncMode
        }
        Rectangle { x: 12; y: 34.5; width: 238; height: 1; color: root.cardSep }
        Text {
            x: 13; y: 41; width: 236
            text: "If this mode is enabled, the QuickTime movie will play ignoring the Quartz Composer timebase.\nThis allows audio playback as well as support for streaming movies."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Card 2: Frame Dimensions & Scaling Mode (17, 140, 266x141)
    Rectangle {
        x: 17; y: 140; width: 266; height: 141; radius: 10
        color: root.cardBg

        Text {
            x: 17; y: 13
            text: "Frame Dimensions:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        CardField {
            x: 128; y: 10
            text: root.frameWidth
            onEdited: function(v) { root.frameWidth = v }
        }
        Text {
            x: 174; y: 11; width: 16
            horizontalAlignment: Text.AlignHCenter
            text: "x"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.labelBold
        }
        CardField {
            x: 189; y: 10
            text: root.frameHeight
            onEdited: function(v) { root.frameHeight = v }
        }

        Text {
            x: 17; y: 40
            text: "Scaling Mode:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Item {
            x: 126; y: 38; width: 107; height: 20
            Rectangle {
                anchors.fill: parent; radius: 5
                color: root.cardPopupBg
            }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.scalingItems[root.scalingIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.cbLabelText
            }
            Canvas {
                id: scaleChev
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: root
                    function onDarkChanged() { scaleChev.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevronInk
                    ctx.lineWidth = 1.2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                    ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.scalingIndex = (root.scalingIndex + 1) % root.scalingItems.length
            }
        }

        Rectangle { x: 12; y: 71.5; width: 238; height: 1; color: root.cardSep }
        Text {
            x: 17; y: 81; width: 232
            text: "Enter non-zero values to decompress movie frames directly at the specified dimensions."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Card 3: Quality & Deinterlace hints (17, 283, 266x113)
    Rectangle {
        x: 17; y: 283; width: 266; height: 113; radius: 10
        color: root.cardBg

        CardCheck {
            x: 13; y: 9; width: 159
            label: "High Quality Hint"
            checked: root.highQualityHint
            onToggled: root.highQualityHint = !root.highQualityHint
        }
        CardCheck {
            x: 13; y: 27; width: 168
            label: "Deinterlace Fields Hint"
            checked: root.deinterlaceHint
            onToggled: root.deinterlaceHint = !root.deinterlaceHint
        }
        Rectangle { x: 12; y: 55.5; width: 238; height: 1; color: root.cardSep }
        Text {
            x: 13; y: 65; width: 236
            text: "Note that DV movies will always render at highest quality regardless of this setting."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Card 4: Aperture & Color Correction (17, 398, 266x58)
    Rectangle {
        x: 17; y: 398; width: 266; height: 58; radius: 10
        color: root.cardBg

        CardCheck {
            x: 13; y: 9; width: 168
            label: "Enable Clean Aperture"
            checked: root.enableCleanAperture
            onToggled: root.enableCleanAperture = !root.enableCleanAperture
        }
        CardCheck {
            x: 13; y: 28; width: 235
            label: "Disable Color Correction"
            checked: root.disableColorCorrection
            onToggled: root.disableColorCorrection = !root.disableColorCorrection
        }
    }
}
