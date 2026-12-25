// macOS 27.3 Finder View Options Column View tab pane (ViewOptionsWindow.nib Column tab, 308×450).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 308
    implicitHeight: 450

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var textSizes: ["", "10", "11", "12", "13", "14", "15", "16"]
    property int textSizeIndex: 0
    property bool showIcons: true
    property bool showIconPreview: true
    property bool showPreviewColumn: true
    property bool resizeColumnsToFit: true
    property bool showLibraryFolder: true

    signal optionChanged(string key, var value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 11.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 77.5
        y: 8
        width: 64
        height: 20
        radius: 5
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: root.textSizes[root.textSizeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: szChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2.2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 9.8); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.textSizeIndex = (root.textSizeIndex + 1) % root.textSizes.length
                root.optionChanged("textSizeIndex", root.textSizeIndex)
            }
        }
    }

    component SmallCheck: Item {
        id: sc
        property string label: ""
        property bool checked: true
        signal toggled(bool next)
        x: 20
        width: 268
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: sc.checked
                   ? (root.dark ? "#484848" : "#e2e2e2")
                   : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: scTick
                anchors.fill: parent
                visible: sc.checked
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            text: sc.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sc.toggled(!sc.checked)
        }
    }

    SmallCheck {
        y: 36; label: "Show icons"; checked: root.showIcons
        onToggled: function(v) { root.showIcons = v; root.optionChanged("showIcons", v) }
    }
    SmallCheck {
        y: 56; label: "Show icon preview"; checked: root.showIconPreview
        onToggled: function(v) { root.showIconPreview = v; root.optionChanged("showIconPreview", v) }
    }
    SmallCheck {
        y: 76; label: "Show preview column"; checked: root.showPreviewColumn
        onToggled: function(v) { root.showPreviewColumn = v; root.optionChanged("showPreviewColumn", v) }
    }
    SmallCheck {
        y: 96; label: "Resize columns to fit filenames"; checked: root.resizeColumnsToFit
        onToggled: function(v) { root.resizeColumnsToFit = v; root.optionChanged("resizeColumnsToFit", v) }
    }
    SmallCheck {
        y: 116; label: "Show Library Folder"; checked: root.showLibraryFolder
        onToggled: function(v) { root.showLibraryFolder = v; root.optionChanged("showLibraryFolder", v) }
    }
}
