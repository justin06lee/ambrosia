import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 395
    implicitHeight: 97
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property bool createNewPresentation: true
    property var documentSizes: ["default", "1024 x 768", "1280 x 720", "1920 x 1080"]
    property int documentSizeIndex: 0
    property bool scaleImagesToFill: true
    property bool useImageDescriptions: true
    property bool beginPresentation: true
    property var startModes: ["starting from first slide", "starting from current slide"]
    property int startModeIndex: 0
    signal optionToggled()
    signal documentSizeSelected(int index)
    signal startModeSelected(int index)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dk ? "#dcdcdc" : "#262626"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color tickCol: dk ? "#e1e1e1" : "#202020"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Row 1: Create new presentation + Document size: [default]
    Rectangle {
        x: 10; y: 11; width: 14; height: 14; radius: 4
        color: root.createNewPresentation ? root.cbOn : root.cbOff
        Canvas {
            id: cb1; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.createNewPresentation) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text { x: 29; y: 11; text: "Create new presentation"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
    MouseArea {
        x: 10; y: 9; width: 150; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.createNewPresentation = !root.createNewPresentation; cb1.requestPaint(); root.optionToggled() }
    }

    Text { x: 165; y: 11; text: "Document size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }

    // Document size popup (254.5, 9, 86x20, r=5)
    Rectangle {
        x: 254.5; y: 9; width: 86; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.documentSizes[root.documentSizeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
        }
        Canvas {
            id: sizeChev; x: 67.5; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.documentSizeIndex = (root.documentSizeIndex + 1) % root.documentSizes.length; root.documentSizeSelected(root.documentSizeIndex) }
        }
    }

    // Row 2: Scale images to fill slides
    Rectangle {
        x: 10; y: 31.5; width: 14; height: 14; radius: 4
        color: root.scaleImagesToFill ? root.cbOn : root.cbOff
        Canvas {
            id: cb2; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.scaleImagesToFill) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text { x: 29; y: 31.5; text: "Scale images to fill slides"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
    MouseArea {
        x: 10; y: 29.5; width: 160; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.scaleImagesToFill = !root.scaleImagesToFill; cb2.requestPaint(); root.optionToggled() }
    }

    // Row 3: Use image descriptions for slide presenter notes
    Rectangle {
        x: 10; y: 52; width: 14; height: 14; radius: 4
        color: root.useImageDescriptions ? root.cbOn : root.cbOff
        Canvas {
            id: cb3; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.useImageDescriptions) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text { x: 29; y: 52; text: "Use image descriptions for slide presenter notes"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
    MouseArea {
        x: 10; y: 50; width: 280; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.useImageDescriptions = !root.useImageDescriptions; cb3.requestPaint(); root.optionToggled() }
    }

    // Row 4: Begin the Keynote presentation + [starting from first slide]
    Rectangle {
        x: 10; y: 72; width: 14; height: 14; radius: 4
        color: root.beginPresentation ? root.cbOn : root.cbOff
        Canvas {
            id: cb4; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.beginPresentation) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text { x: 29; y: 72; text: "Begin the Keynote presentation"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
    MouseArea {
        x: 10; y: 70; width: 185; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.beginPresentation = !root.beginPresentation; cb4.requestPaint(); root.optionToggled() }
    }

    // Start mode popup (201, 70, 194x20, r=5)
    Rectangle {
        x: 201; y: 70; width: 194; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.startModes[root.startModeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
        }
        Canvas {
            id: modeChev; x: 175.5; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.startModeIndex = (root.startModeIndex + 1) % root.startModes.length; root.startModeSelected(root.startModeIndex) }
        }
    }

    onDkChanged: { cb1.requestPaint(); cb2.requestPaint(); cb3.requestPaint(); cb4.requestPaint(); sizeChev.requestPaint(); modeChev.requestPaint() }
}
