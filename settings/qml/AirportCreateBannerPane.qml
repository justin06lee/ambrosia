// AirportCreateBannerPane.qml — macOS 27.3 Golden Gate AirPort Assistant create step banner view
// Nib: AirPort Utility.app/StepByStepNSViewController_Create-view-636x200 (636x200)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 636
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string heading: "Create"

    color: isDark ? "#242222" : "#ffffff"

    Text {
        x: 288
        y: 91
        text: root.heading
        color: root.isDark ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
