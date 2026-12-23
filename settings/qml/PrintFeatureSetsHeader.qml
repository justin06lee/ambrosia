import QtQuick
import Ambrosia

// macOS 27.3 Print Feature Sets Header — pixel-matched to PrinterFeaturesPDE-view-520x87 (520x87pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Feature Sets:"
    property var featureSets: ["General", "Quality", "Finishing"]
    property int selectedIndex: -1
    signal featureSetChanged(int index)

    width: 520
    height: 87
    implicitWidth: 520
    implicitHeight: 87
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 187
        y: 28
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    Rectangle {
        id: popupBtn
        x: 275.5
        y: 24
        width: 57.5
        height: 24
        radius: 6
        color: popupMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            visible: root.selectedIndex >= 0 && root.selectedIndex < root.featureSets.length
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            elide: Text.ElideRight
            text: visible ? root.featureSets[root.selectedIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: chevronCanvas
            x: 39.5
            y: 6.5
            width: 9
            height: 11
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.0)
                ctx.lineTo(4.5, 1.0)
                ctx.lineTo(7.5, 4.0)
                ctx.moveTo(1.5, 7.0)
                ctx.lineTo(4.5, 10.0)
                ctx.lineTo(7.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.featureSets.length > 0) {
                    root.selectedIndex = (root.selectedIndex + 1) % root.featureSets.length
                    root.featureSetChanged(root.selectedIndex)
                }
            }
        }
    }
}
