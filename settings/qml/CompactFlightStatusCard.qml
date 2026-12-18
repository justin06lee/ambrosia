// macOS 26 Data Detectors Compact Flight Tracker card (FlightUtilities).
// Pixel-matched against macOS 26 FUCompactFlightInfoView-view-383x186 (383×186 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 383
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight

    property string airline: "Virgin America"
    property string flightCode: "VX0218"
    property string statusValue: "Delayed"
    property string originCity: "San Francisco"
    property string originCode: "SFO"
    property string originTerminal: "Terminal 3"
    property string destCity: "Austin"
    property string destCode: "AUS"
    property string destTerminal: "Terminal B"
    property string durationLabel: "Duration: Unknown"
    property string departTime: "11JUN13 41:45 PM"
    property string departNote: "Delayed 40 minutes"
    property string arriveTitle: "Arriving Late"
    property string arriveTime: "11JUN13 14:45 PM"
    property string arriveNote: "Delayed 40 minutes"

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryColor: dark ? "#fafafa" : "#060606"
    readonly property color secondaryColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color delayedColor: "#f1961d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top row: Airline / Status
    Text { x: 20; y: 3; text: root.airline; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 13 }
    Text { x: 20; y: 21; text: root.flightCode; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    Text { x: 210; y: 5; width: 153; horizontalAlignment: Text.AlignRight; text: "Status"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 210; y: 21; width: 153; horizontalAlignment: Text.AlignRight; text: root.statusValue; color: root.delayedColor; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium }

    // Cities + Airport codes
    Text { x: 20; y: 50; text: root.originCity; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 210; y: 50; width: 153; horizontalAlignment: Text.AlignRight; text: root.destCity; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    Text { x: 20; y: 63; text: root.originCode; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 34; font.weight: Font.DemiBold }
    Text { x: 210; y: 63; width: 153; horizontalAlignment: Text.AlignRight; text: root.destCode; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 34; font.weight: Font.DemiBold }

    // Terminal / Duration / Terminal
    Text { x: 20; y: 101; text: root.originTerminal; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 0; y: 102; width: root.width; horizontalAlignment: Text.AlignHCenter; text: root.durationLabel; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }
    Text { x: 210; y: 101; width: 153; horizontalAlignment: Text.AlignRight; text: root.destTerminal; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Departing / Arriving Late
    Text { x: 20; y: 131; text: "Departing"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 20; y: 148; text: root.departTime; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 20; y: 165; text: root.departNote; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    Text { x: 210; y: 131; width: 153; horizontalAlignment: Text.AlignRight; text: root.arriveTitle; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 210; y: 148; width: 153; horizontalAlignment: Text.AlignRight; text: root.arriveTime; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 210; y: 165; width: 153; horizontalAlignment: Text.AlignRight; text: root.arriveNote; color: root.secondaryColor; font.family: Theme.uiFont; font.pixelSize: 11 }
}
