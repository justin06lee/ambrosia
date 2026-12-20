// AlternatePointerSwitchesPane.qml — macOS 27.3 Golden Gate Accessibility Alternate Pointer Actions switches pane
// Nib: AccessibilitySettingsExtension.appex/UAPAlternateMouseButtonsViewController-view-470x334 (470x334)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 470
    implicitHeight: 334
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var switchesModel: []
    property int selectedIndex: -1
    property bool playSounds: true
    property bool showActionsVisually: true
    property string cameraNotice: "Facial expression switches are disabled because no camera is available."

    signal addClicked()
    signal removeClicked(int index)
    signal moreClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color cbOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOnFill: dark ? "#0d7eff" : "#0078fb"
    readonly property color cbChkInk: "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color segDiv: dark ? "#646464" : "#adadad"

    component AltCheck: Item {
        id: ac
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: ac.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: acCv
                anchors.fill: parent
                visible: ac.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.cbChkInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { acCv.requestPaint() } }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: ac.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: ac.toggled() }
    }

    Text {
        x: 20; y: 20; width: 430; height: 16
        text: "Use the following switches for alternate pointer actions"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 44; width: 430; height: 150
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 0.5

        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1
            color: "transparent"
            border.color: root.dark ? "#3a3a3a" : "#ededed"
            border.width: 0.5
        }

        ListView {
            anchors.fill: parent; anchors.margins: 1
            clip: true
            model: root.switchesModel
            delegate: Rectangle {
                width: ListView.view.width; height: 24
                color: index === root.selectedIndex ? (Theme.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelInk
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    // + | - | (...) 3-segment pill (20, 202, 69x24, r: 6)
    Rectangle {
        x: 20; y: 202; width: 69; height: 24; radius: 6
        color: root.btnFill

        Canvas {
            id: altSegCv
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = root.segDiv
                ctx.fillRect(22.75, 5, 0.5, 14)
                ctx.fillRect(45.75, 5, 0.5, 14)

                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4; ctx.lineCap = "round"
                // Plus at cx=11.5
                ctx.beginPath()
                ctx.moveTo(7.0, 12.0); ctx.lineTo(16.0, 12.0)
                ctx.moveTo(11.5, 7.5); ctx.lineTo(11.5, 16.5)
                // Minus at cx=34.5
                ctx.moveTo(30.0, 12.0); ctx.lineTo(39.0, 12.0)
                ctx.stroke()

                // Circle ellipsis at cx=57.5
                ctx.lineWidth = 1.15
                ctx.beginPath()
                ctx.arc(57.5, 12.0, 5.5, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = root.btnInk
                var dx = [-2.6, 0, 2.6]
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath()
                    ctx.arc(57.5 + dx[i], 12.0, 0.85, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
            Connections { target: root; function onDarkChanged() { altSegCv.requestPaint() } }
        }
        MouseArea { x: 0; y: 0; width: 23; height: 24; onClicked: root.addClicked() }
        MouseArea { x: 23; y: 0; width: 23; height: 24; onClicked: root.removeClicked(root.selectedIndex) }
        MouseArea { x: 46; y: 0; width: 23; height: 24; onClicked: root.moreClicked() }
    }

    AltCheck {
        x: 20; y: 234; width: 160
        label: "Play sounds"
        checked: root.playSounds
        onToggled: root.playSounds = !root.playSounds
    }
    AltCheck {
        x: 20; y: 258; width: 200
        label: "Show actions visually"
        checked: root.showActionsVisually
        onToggled: root.showActionsVisually = !root.showActionsVisually
    }

    Text {
        x: 20; y: 282; width: 320
        text: root.cameraNotice
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }
}
