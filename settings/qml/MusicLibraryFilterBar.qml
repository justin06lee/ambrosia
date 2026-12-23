import QtQuick
import Ambrosia 1.0

// Music Library Filter & Cloud Sync status bar — macOS 27.3 Golden Gate
// AMPDesktopUI.framework/AMPFilterBarViewController.nib (1336x36).
Item {
    id: root
    implicitWidth: 1336
    implicitHeight: 36

    property bool dark: Theme.dark
    property bool matchNib: false
    property string filterText: ""

    signal backClicked()
    signal showAllMusicClicked()
    signal learnMoreClicked()
    signal undoClicked()
    signal redoClicked()
    signal cancelled()
    signal saved()

    readonly property color barBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color secondaryInk: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: dark ? "#8e8e8e" : "#787878"
    readonly property color accentBlue: "#007aff"
    readonly property color subtlePillBg: dark ? "#292929" : "#f2f2f2"
    readonly property color ctrlBg: dark ? "#303030" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#404040" : "#dcdcdc"
    readonly property color srchFill: dark ? "#161616" : "#ffffff"
    readonly property color srchBorder: dark ? "#333333" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.barBg
    }

    // Back chevron pill (x=12, y=6, w=24, h=24)
    Rectangle {
        x: 12
        y: 6
        width: 24
        height: 24
        radius: 6
        color: backMa.pressed ? root.ctrlPress : root.subtlePillBg

        Canvas {
            anchors.centerIn: parent
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#007aff"
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(8, 2)
                ctx.lineTo(3, 7)
                ctx.lineTo(8, 12)
                ctx.stroke()
            }
        }

        MouseArea {
            id: backMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backClicked()
        }
    }

    // Status messages & blue action links
    Text {
        x: 44
        y: 10.5
        height: 15
        text: "Only Showing Downloaded Songs."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 237.5
        y: 10.5
        height: 15
        text: "Show All Music"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.accentBlue
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showAllMusicClicked()
        }
    }

    Text {
        x: 327.5
        y: 10.5
        height: 15
        text: "Sync Library is Off."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 439.5
        y: 10.5
        height: 15
        text: "Learn More"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.accentBlue
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreClicked()
        }
    }

    Text {
        x: 507.5
        y: 8.5
        height: 19
        text: "Label"
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 545
        y: 10.5
        width: 317
        height: 15
        text: "Loading your Cloud Library. This may take several minutes."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.secondaryInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 870
        y: 10
        width: 37
        height: 16
        text: "Label"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // Filter sort dropdown button (x=911, y=6, w=63.5, h=24)
    Rectangle {
        x: 911
        y: 6
        width: 63.5
        height: 24
        radius: 7
        color: root.ctrlBg

        Canvas {
            anchors.fill: parent
            property color ink: root.secondaryInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                // 3 descending filter lines
                ctx.beginPath()
                ctx.moveTo(18, 9);  ctx.lineTo(31, 9)
                ctx.moveTo(20, 12); ctx.lineTo(29, 12)
                ctx.moveTo(22.5, 15); ctx.lineTo(26.5, 15)
                ctx.stroke()
                // Downward chevron
                ctx.beginPath()
                ctx.moveTo(46, 10.5)
                ctx.lineTo(49.5, 14)
                ctx.lineTo(53, 10.5)
                ctx.stroke()
            }
        }
    }

    // Search capsule (x=982.5, y=6, w=180, h=24, r=12)
    Rectangle {
        x: 981.5
        y: 5
        width: 182
        height: 26
        radius: 13
        color: root.srchBorder

        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            radius: 12
            color: root.srchFill

            Canvas {
                x: 7
                y: 5
                width: 14
                height: 14
                property color ink: root.placeholderInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(6, 6, 4.2, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(9.2, 9.2)
                    ctx.lineTo(12.5, 12.5)
                    ctx.stroke()
                }
            }

            Text {
                x: 23
                anchors.verticalCenter: parent.verticalCenter
                text: root.filterText.length > 0 ? root.filterText : "Filter"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.filterText.length > 0 ? root.primaryInk : root.placeholderInk
            }

            // Right inner blue filter-search toggle button
            Rectangle {
                x: parent.width - 26
                y: 1
                width: 25
                height: 22
                radius: 11
                color: root.srchFill
                border.width: 0.75
                border.color: root.srchBorder

                Canvas {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#007aff"
                        ctx.lineWidth = 1.5
                        ctx.lineCap = "round"
                        ctx.beginPath()
                        ctx.arc(6, 6, 4.2, 0, Math.PI * 2)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(9.2, 9.2)
                        ctx.lineTo(12.5, 12.5)
                        ctx.stroke()
                    }
                }
            }
        }
    }

    // Undo button (x=1170.5, y=8.5, w=19, h=19)
    Rectangle {
        x: 1170.5
        y: 8.5
        width: 19
        height: 19
        radius: 5
        color: undoMa.pressed ? root.ctrlPress : root.subtlePillBg

        Canvas {
            anchors.centerIn: parent
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#007aff"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.5, 3.5); ctx.lineTo(2.5, 6); ctx.lineTo(5.5, 8.5)
                ctx.moveTo(3, 6); ctx.lineTo(9, 6)
                ctx.arc(9, 8.5, 2.5, -Math.PI/2, Math.PI/2, false)
                ctx.lineTo(6.5, 11)
                ctx.stroke()
            }
        }

        MouseArea {
            id: undoMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.undoClicked()
        }
    }

    // Redo button (x=1193.5, y=8.5, w=19, h=19)
    Rectangle {
        x: 1193.5
        y: 8.5
        width: 19
        height: 19
        radius: 5
        color: redoMa.pressed ? root.ctrlPress : root.subtlePillBg

        Canvas {
            anchors.centerIn: parent
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#007aff"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(8.5, 3.5); ctx.lineTo(11.5, 6); ctx.lineTo(8.5, 8.5)
                ctx.moveTo(11, 6); ctx.lineTo(5, 6)
                ctx.arc(5, 8.5, 2.5, -Math.PI/2, Math.PI/2, true)
                ctx.lineTo(7.5, 11)
                ctx.stroke()
            }
        }

        MouseArea {
            id: redoMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.redoClicked()
        }
    }

    // Cancel button (x=1216.5, y=8, w=50, h=20)
    Rectangle {
        x: 1216.5
        y: 8
        width: 50
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPress : root.subtlePillBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.secondaryInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Save button (x=1270.5, y=6, w=53.5, h=24)
    Rectangle {
        x: 1270.5
        y: 6
        width: 53.5
        height: 24
        radius: 7
        color: saveMa.pressed ? root.ctrlPress : root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.secondaryInk
        }

        MouseArea {
            id: saveMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.saved()
        }
    }
}
