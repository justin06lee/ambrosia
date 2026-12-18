// macOS 26 Data Detectors Flight Tracker popover card (FlightUtilities).
// Pixel-matched against macOS 26 FUFlightInfoView-view-320x315 (320×315 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 315
    width: implicitWidth
    height: implicitHeight

    property string airline: "Virgin America"
    property string flightCode: "VX0218"
    property string statusValue: "Delayed"
    property string originCity: "San Francisco"
    property string originCode: "SFO"
    property string originTerminal: "Terminal 3"
    property string originGate: "Gate 14A"
    property string destCity: "Austin"
    property string destCode: "AUS"
    property string destTerminal: "Terminal B"
    property string destGate: "Gate 22B"
    property string departTime: "11JUN13 41:45 PM"
    property string departNote: "Delayed 40 minutes"
    property string arriveTitle: "Arriving Late"
    property string arriveTime: "11JUN13 14:45 PM"
    property string arriveNote: "Delayed 40 minutes"
    property string durationText: "Unknown"
    property string baggageClaim: "–"

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryColor: dark ? "#fafafa" : "#060606"
    readonly property color secondaryColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color dividerColor: dark ? "#393939" : "#dddddd"
    readonly property color delayedColor: "#f1961d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header: Airline + Flight code / Status + Delayed
    Text {
        x: 16
        y: 20
        text: root.airline
        color: root.primaryColor
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.Bold
    }

    Text {
        x: 16
        y: 42
        text: root.flightCode
        color: root.secondaryColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 160
        y: 26
        width: 144
        horizontalAlignment: Text.AlignRight
        text: "Status"
        color: root.primaryColor
        font.family: Theme.uiFont
        font.pixelSize: 12
    }

    Text {
        x: 160
        y: 42
        width: 144
        horizontalAlignment: Text.AlignRight
        text: root.statusValue
        color: root.delayedColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    Rectangle { x: 16; y: 68.5; width: 288; height: 1; color: root.dividerColor }

    // Route section: Origin / Airplane / Destination
    Text { x: 16; y: 80; text: root.originCity; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 80; width: 144; horizontalAlignment: Text.AlignRight; text: root.destCity; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    Text { x: 16; y: 95; text: root.originCode; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 32; font.weight: Font.DemiBold }
    Text { x: 160; y: 95; width: 144; horizontalAlignment: Text.AlignRight; text: root.destCode; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 32; font.weight: Font.DemiBold }

    // Vector airplane silhouette pointing right (x:144.5 y:100.5 w:31 h:31)
    Canvas {
        id: planeGlyph
        x: 144.5
        y: 100.5
        width: 31
        height: 31
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = "#000000"
            ctx.beginPath()
            // Nose right (30, 15.5)
            ctx.moveTo(30.0, 15.5)
            ctx.quadraticCurveTo(28.5, 13.5, 22.0, 13.5)
            ctx.lineTo(13.0, 1.5)
            ctx.lineTo(10.0, 1.5)
            ctx.lineTo(14.0, 13.5)
            ctx.lineTo(6.0, 13.5)
            ctx.lineTo(3.0, 9.5)
            ctx.lineTo(1.0, 9.5)
            ctx.lineTo(2.5, 15.5)
            ctx.lineTo(1.0, 21.5)
            ctx.lineTo(3.0, 21.5)
            ctx.lineTo(6.0, 17.5)
            ctx.lineTo(14.0, 17.5)
            ctx.lineTo(10.0, 29.5)
            ctx.lineTo(13.0, 29.5)
            ctx.lineTo(22.0, 17.5)
            ctx.quadraticCurveTo(28.5, 17.5, 30.0, 15.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text { x: 16; y: 133; text: root.originTerminal; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 16; y: 149; text: root.originGate; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    Text { x: 160; y: 133; width: 144; horizontalAlignment: Text.AlignRight; text: root.destTerminal; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 149; width: 144; horizontalAlignment: Text.AlignRight; text: root.destGate; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    Rectangle { x: 16; y: 175.5; width: 288; height: 1; color: root.dividerColor }

    // Departing / Arriving Late
    Text { x: 16; y: 187; text: "Departing"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 16; y: 204; text: root.departTime; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 16; y: 221; text: root.departNote; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    Text { x: 160; y: 187; width: 144; horizontalAlignment: Text.AlignRight; text: root.arriveTitle; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 204; width: 144; horizontalAlignment: Text.AlignRight; text: root.arriveTime; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 221; width: 144; horizontalAlignment: Text.AlignRight; text: root.arriveNote; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    Rectangle { x: 16; y: 246.5; width: 288; height: 1; color: root.dividerColor }

    // Duration row
    Text { x: 16; y: 258; text: "Duration"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 259; width: 144; horizontalAlignment: Text.AlignRight; text: root.durationText; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    Rectangle { x: 16; y: 280.5; width: 288; height: 1; color: root.dividerColor }

    // Baggage Claim row
    Text { x: 16; y: 292; text: "Baggage Claim"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 160; y: 293; width: 144; horizontalAlignment: Text.AlignRight; text: root.baggageClaim; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
}
