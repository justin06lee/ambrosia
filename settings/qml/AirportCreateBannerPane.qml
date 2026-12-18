// AirportCreateBannerPane.qml — macOS 26 AirPort Assistant create step banner view
// Nib: AirPortAssistant.framework/StepByStepNSViewController_Create-view-636x200 (636x200)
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

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 288
        y: 91
        text: root.heading
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
