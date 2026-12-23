import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool downloadMultichannel: true
    property bool downloadHdr: true
    property bool useViewingHistory: true

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()
    signal addLanguageClicked()

    implicitWidth: 525
    implicitHeight: 560
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393737" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color plusInk: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color minusInk: root.dark ? "#575555" : "#c4c4c4"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label13: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component Label11: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
    }

    component CheckRow: Item {
        property bool checked: false
        property string label: ""
        height: 16
        signal toggled()

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.4, 8.4)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.7, 5.1)
                    ctx.stroke()
                }
            }
        }

        Label13 {
            x: 22; y: 0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: parent.label
        }

        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component PopupBtn: Rectangle {
        property string text: ""
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.text
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10; height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.3); ctx.lineTo(5.0, 2.7); ctx.lineTo(7.6, 5.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.4, 8.7); ctx.lineTo(5.0, 11.3); ctx.lineTo(7.6, 8.7)
                ctx.stroke()
            }
        }
    }

    component PushBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    // Streaming Options
    Label13 { x: 18; y: 40; width: 119; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Streaming Options:" }
    PopupBtn { x: 145; y: 36; width: 132; text: "Good" }
    Label11 { x: 145; y: 68; width: 200; text: "Streaming Quality Explanation Text" }

    // Download Quality
    Label13 { x: 25; y: 100; width: 112; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Download Quality:" }
    PopupBtn { x: 145; y: 96; width: 197.5; text: "Up to HD" }
    Label11 { x: 145; y: 128; width: 100; text: "Multiline Label" }

    // Download Audio Languages
    Label13 {
        x: 56; y: 156; width: 81; height: 48
        horizontalAlignment: Text.AlignRight
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: "Download Audio Languages"
    }
    Rectangle {
        x: 146; y: 157; width: 358; height: 44
        color: root.wellFill
    }

    // Borderless + and disabled - glyphs
    Canvas {
        x: 148; y: 205.5; width: 12; height: 11
        property color ink: root.plusInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.1
            ctx.beginPath()
            ctx.moveTo(6.0, 1.0); ctx.lineTo(6.0, 10.0)
            ctx.moveTo(1.5, 5.5); ctx.lineTo(10.5, 5.5)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; onClicked: root.addLanguageClicked() }
    }
    Canvas {
        x: 166; y: 209.5; width: 12; height: 3
        property color ink: root.minusInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.1
            ctx.beginPath()
            ctx.moveTo(1.5, 1.5); ctx.lineTo(10.5, 1.5)
            ctx.stroke()
        }
    }

    CheckRow {
        x: 125; y: 229; width: 220
        checked: root.downloadMultichannel
        label: "Download Multichannel Audio"
        onToggled: root.downloadMultichannel = !root.downloadMultichannel
    }
    CheckRow {
        x: 125; y: 253; width: 220
        checked: root.downloadHdr
        label: "Download HDR when available"
        onToggled: root.downloadHdr = !root.downloadHdr
    }

    // Rule 1
    Rectangle { x: 20; y: 276.5; width: 485; height: 1; color: root.ruleColor }

    // Audio Language
    Label13 { x: 33.5; y: 290; width: 103.5; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Audio Language:" }
    PopupBtn { x: 145; y: 284; width: 76; text: "Auto" }
    Label11 {
        x: 145; y: 314; width: 372
        wrapMode: Text.WordWrap
        text: "If you choose Auto, videos will automatically play in their default or original language. If you set a different audio language, Apple TV will play dubbed audio in that language when available."
    }

    // HDMI Passthrough
    Label13 { x: 18; y: 368; width: 119; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "HDMI Passthrough:" }
    PopupBtn { x: 145; y: 364; width: 201; text: "Off" }

    // Rule 2
    Rectangle { x: 20; y: 403.5; width: 485; height: 1; color: root.ruleColor }

    // Use Viewing History
    CheckRow {
        x: 125; y: 413; width: 180
        checked: root.useViewingHistory
        label: "Use Viewing History"
        onToggled: root.useViewingHistory = !root.useViewingHistory
    }
    Label11 {
        x: 145; y: 437; width: 360
        wrapMode: Text.WordWrap
        text: "TV shows and movies played on this Mac will influence your \u201CWatch Now\u201D recommendations and update your \u201CContinue Watching\u201D across your devices."
    }

    // Footer rule & buttons
    Rectangle { x: 0; y: 499.5; width: 525; height: 1; color: root.ruleColor }

    Rectangle {
        x: 20; y: 513; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    PushBtn { x: 361; y: 513; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    PushBtn { x: 439; y: 513; width: 66; label: "OK"; onClicked: root.okClicked() }
}
