import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate RemindersUICore.framework/TTRMCustomRepeatWeeksView.nib (376x38).
Item {
    id: root
    implicitWidth: 376
    implicitHeight: 38
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool embedded: false
    property bool matchNib: true
    property var selectedDays: [false, false, false, false, false, false, false]
    signal dayToggled(int dayIndex)

    readonly property var dayLabels: ["S", "M", "T", "W", "T", "F", "S"]
    readonly property color bgColor: embedded ? "transparent" : (dark ? "#242222" : "#ffffff")
    readonly property color outerBorder: dark ? "#5b5959" : "#afafaf"
    readonly property color innerDivider: dark ? "#848383" : "#afafaf"
    readonly property color cellTop: dark ? "#3b3939" : "#e3e3e3"
    readonly property color cellBottom: dark ? "#454343" : "#f7f7f7"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 0; y: root.embedded ? 0 : 15; width: 169; height: 23
        color: "transparent"
        border.width: 1
        border.color: root.outerBorder

        Rectangle {
            x: 1; y: 1; width: 167; height: 21
            gradient: Gradient {
                GradientStop { position: 0.00; color: root.dark ? "#3b3939" : "#e3e3e3" }
                GradientStop { position: 0.22; color: root.dark ? "#3d3b3b" : "#e9e9e9" }
                GradientStop { position: 0.48; color: root.dark ? "#3f3e3e" : "#f0f0f0" }
                GradientStop { position: 0.76; color: root.dark ? "#424040" : "#f4f4f4" }
                GradientStop { position: 1.00; color: root.dark ? "#454343" : "#f7f7f7" }
            }
        }

        Repeater {
            model: 7
            delegate: Item {
                objectName: "repeatWeekdayCell_" + index
                required property int index
                x: index * 24
                y: 1
                width: 24
                height: 21

                Rectangle {
                    visible: !root.matchNib && root.selectedDays[parent.index]
                    x: parent.index === 0 ? 1 : 0
                    y: 0
                    width: parent.index === 0 ? 23 : 24
                    height: 21
                    color: Theme.accentName === "blue" ? (root.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg
                }

                Text {
                    anchors.fill: parent
                    text: root.dayLabels[parent.index]
                    color: (!root.matchNib && root.selectedDays[parent.index]) ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Rectangle {
                    visible: parent.index > 0
                    x: 0; y: 0; width: 1; height: 21
                    color: root.innerDivider
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.dayToggled(parent.index)
                }
            }
        }
    }
}
