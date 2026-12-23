import QtQuick
import Ambrosia

// macOS 27.3 Conflict Resolver.app ConflictsWindow.nib (444x366):
// Sync conflict resolver window with filter popup, side-by-side source radio well, resolve-all checkbox, and Previous/Next.
Item {
    id: root
    implicitWidth: 444
    implicitHeight: 366

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "There are %d sync conflicts." : "There are 2 sync conflicts."
    property string reviewFilter: matchNib ? "Review All Conflicts (%d)" : "Review All Conflicts (2)"
    property string selectPrompt: matchNib
        ? "NOT LOCALIZED - Select the correct %@ information below:"
        : "Select the correct contact information below:"
    property int selectedSource: 1
    property string leftSourceLabel: matchNib ? "Radio" : "This Computer"
    property string rightSourceLabel: matchNib ? "Radio" : "Cloud Account"
    property bool resolveAllSimilar: false
    property string resolveAllText: matchNib
        ? "Resolve all similar conflicts involving these %i sources using %@"
        : "Resolve all similar conflicts involving these sources using this selection"
    property string footerStatus: matchNib ? "<do not translate>" : "Conflict 1 of 2"

    signal helpClicked()
    signal previousClicked()
    signal nextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: dark ? "#565656" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color wellRadioOff: dark ? "#676767" : "#e6e6e6"
    readonly property color wellRadioOn: dark ? "#6e6e6e" : "#dbdbdb"
    readonly property color wellRadioDot: dark ? "#e9e9e9" : "#212121"
    readonly property color checkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 48x48 sky-blue folder+shortcut emblem (x=20, y=16)
    Canvas {
        x: 20
        y: 16
        width: 48
        height: 48
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.scale(0.75, 0.75)

            ctx.fillStyle = "#48b6ee"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 3, 3)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 17, 0, 55)
            grad.addColorStop(0.0, "#66cdfc")
            grad.addColorStop(1.0, "#47baf3")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
            ctx.fill()

            ctx.beginPath()
            ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
            ctx.stroke()

            ctx.fillStyle = "#1a1a1a"
            ctx.beginPath()
            ctx.moveTo(6.8, 56.2)
            ctx.quadraticCurveTo(6.8, 50.8, 10.6, 50.4)
            ctx.lineTo(10.6, 48.2)
            ctx.lineTo(14.5, 51.3)
            ctx.lineTo(10.6, 54.4)
            ctx.lineTo(10.6, 52.3)
            ctx.quadraticCurveTo(8.2, 52.5, 7.6, 56.2)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 87
        y: 16
        width: 318
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    // 16x16 8-spoke progress spinner (x=412, y=16)
    Canvas {
        x: 412
        y: 16
        width: 16
        height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.translate(8, 8)
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                var a = 0.16 + 0.36 * (i / 7.0)
                ctx.fillStyle = isDark
                    ? ("rgba(220,220,220," + a.toFixed(2) + ")")
                    : ("rgba(70,70,70," + a.toFixed(2) + ")")
                ctx.beginPath()
                ctx.roundedRect(-0.85, -7.2, 1.7, 4.1, 0.85, 0.85)
                ctx.fill()
                ctx.restore()
            }
        }
    }

    Text {
        x: 87
        y: 60
        width: 50
        text: "Review:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Review filter NSPopUpButton (x=141, y=57, w=231, h=24)
    Rectangle {
        x: 141
        y: 57
        width: 231
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.reviewFilter
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 19
        y: 106
        width: 406
        text: root.selectPrompt
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    // Conflict comparison radio well (x=20, y=130, w=416, h=148)
    Rectangle {
        x: 20
        y: 130
        width: 416
        height: 148
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder

        // Left source radio
        Item {
            x: 1
            y: 61
            width: 185
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 8
                color: root.selectedSource === 0 ? root.wellRadioOn : root.wellRadioOff
                Rectangle {
                    visible: root.selectedSource === 0
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.wellRadioDot
                }
            }

            Text {
                x: 22
                y: 0
                text: root.leftSourceLabel
                color: root.btnText
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedSource = 0
            }
        }

        // Right source radio
        Item {
            x: 197
            y: 61
            width: 185
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 8
                color: root.selectedSource === 1 ? root.wellRadioOn : root.wellRadioOff
                Rectangle {
                    visible: root.selectedSource === 1
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.wellRadioDot
                }
            }

            Text {
                x: 22
                y: 0
                text: root.rightSourceLabel
                color: root.btnText
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedSource = 1
            }
        }
    }

    // Resolve all similar conflicts checkbox (x=18, y=285)
    Item {
        x: 18
        y: 285
        width: 410
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.resolveAllSimilar ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.resolveAllSimilar
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 1
            width: 386
            text: root.resolveAllText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.resolveAllSimilar = !root.resolveAllSimilar
        }
    }

    // Help button (?) (x=18.5, y=330, 24x24)
    Rectangle {
        x: 18.5
        y: 330
        width: 24
        height: 24
        radius: 12
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 14
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    Text {
        x: 57
        y: 333
        width: 160
        text: root.footerStatus
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // Previous button (x=244, y=331, w=93, h=24)
    Rectangle {
        x: 244
        y: 331
        width: 93
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Previous"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.previousClicked()
        }
    }

    // Next button (x=341, y=331, w=93, h=24)
    Rectangle {
        x: 341
        y: 331
        width: 93
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Next"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.nextClicked()
        }
    }
}
