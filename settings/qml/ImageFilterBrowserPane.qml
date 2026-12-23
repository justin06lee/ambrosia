// ImageFilterBrowserPane.qml — Core Image filter browser with search, preview toggle and add/remove
// Nib: ImageKit.framework/FilterBrowserIKUISizeSmall.nib (526x390)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 526
    implicitHeight: 390
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchQuery: ""
    property bool previewEnabled: true

    signal addCollection()
    signal removeCollection()
    signal cancelClicked()
    signal okClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color browserBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelText: dark ? "#e3e2e2" : "#212121"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color searchMuted: dark ? "#a6a5a5" : "#828282"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Small pill search field
    Rectangle {
        x: 19; y: 19; width: 337; height: 22; radius: 11
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        Canvas {
            id: fbMag
            x: 6; y: 5; width: 12; height: 12
            Connections { target: root; function onDarkChanged() { fbMag.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.searchMuted
                ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.1, 5.1, 3.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(7.8, 7.8); ctx.lineTo(10.8, 10.8)
                ctx.stroke()
            }
        }
        Text {
            x: 20; anchors.verticalCenter: parent.verticalCenter
            visible: root.searchQuery.length === 0
            text: "Search"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.searchMuted
        }
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 20; anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
            clip: true
        }
    }

    // NSBrowser surface (left columns)
    Rectangle {
        x: 20; y: 48; width: 335; height: 294
        color: root.browserBg
    }

    // Adjacent 22x20 smallSquare + and - buttons (non-overlapping 2pt shared seam)
    Canvas {
        id: fbBtns
        x: 20; y: 350; width: 44; height: 20
        Connections { target: root; function onDarkChanged() { fbBtns.requestPaint() } }
        onPaint: {
            const ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            const darkBands = [
                [1.0, 2.0, "#454343"],
                [3.0, 3.0, "#444242"],
                [6.0, 1.5, "#434141"],
                [7.5, 2.5, "#424040"],
                [10.0, 2.0, "#413f3f"],
                [12.0, 1.5, "#403f3f"],
                [13.5, 2.5, "#3f3e3e"],
                [16.0, 3.0, "#3f3d3d"]
            ]
            const lightBands = [
                [1.0, 2.5, "#fafafa"],
                [3.5, 4.0, "#f9f9f9"],
                [7.5, 3.0, "#f8f8f8"],
                [10.5, 2.5, "#f7f7f7"],
                [13.0, 4.0, "#f6f6f6"],
                [17.0, 2.0, "#f5f5f5"]
            ]
            const bands = root.dark ? darkBands : lightBands
            for (const b of bands) {
                ctx.fillStyle = b[2]
                ctx.fillRect(1, b[0], 20, b[1])
                ctx.fillRect(23, b[0], 20, b[1])
            }
            ctx.fillStyle = root.dark ? "#5b5959" : "#b4b4b4"
            // Left button border (0..22)
            ctx.fillRect(0, 0, 44, 1)
            ctx.fillRect(0, 19, 44, 1)
            ctx.fillRect(0, 0, 1, 20)
            ctx.fillRect(21, 0, 2, 20)
            ctx.fillRect(43, 0, 1, 20)

            // + and - glyphs
            ctx.fillStyle = root.dark ? "#d0d0d0" : "#3c3c3c"
            ctx.fillRect(6.5, 9.5, 9.0, 1.0)
            ctx.fillRect(10.5, 5.5, 1.0, 9.0)
            ctx.fillRect(28.5, 9.5, 9.0, 1.0)
        }
        MouseArea { x: 0; y: 0; width: 22; height: 20; onClicked: root.addCollection() }
        MouseArea { x: 22; y: 0; width: 22; height: 20; onClicked: root.removeCollection() }
    }

    // Preview checkbox (small, checked by default)
    Item {
        x: 72; y: 353; width: 64; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.previewEnabled ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: fbChk
                anchors.fill: parent
                visible: root.previewEnabled
                onVisibleChanged: requestPaint()
                Connections { target: root; function onDarkChanged() { fbChk.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.9); ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0
            text: "Preview"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.previewEnabled = !root.previewEnabled }
    }

    // Cancel / OK small push buttons
    Rectangle {
        x: 386; y: 350; width: 56; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 450; y: 350; width: 56; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
