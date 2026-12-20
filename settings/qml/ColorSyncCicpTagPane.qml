import QtQuick
import Ambrosia

// ColorSync Utility CICP Video Color Tag inspector pane (cicpTag, 400x174).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app (cicpTag.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 174
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string primariesCode: ""
    property string primariesName: ""
    property string transferCode: ""
    property string transferName: ""
    property string matrixCode: ""
    property string matrixName: ""
    property string fullRangeCode: ""
    property string fullRangeName: ""

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Text { x: 166.5; y: 20; width: 101; text: "Color Primaries:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 267.5; y: 20; text: root.primariesCode; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 283.5; y: 20; text: root.primariesName; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: root.labelText }

    Text { x: 114.5; y: 42; width: 153; text: "Transfer Characteristics:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 267.5; y: 42; text: root.transferCode; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 283.5; y: 42; text: root.transferName; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: root.labelText }

    Text { x: 145; y: 64; width: 122.5; text: "Matrix Coefficients:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 267.5; y: 64; text: root.matrixCode; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 283.5; y: 64; text: root.matrixName; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: root.labelText }

    Text { x: 129; y: 86; width: 138.5; text: "Video Full Range Flag:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 267.5; y: 86; text: root.fullRangeCode; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 283.5; y: 86; text: root.fullRangeName; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: root.labelText }
}
