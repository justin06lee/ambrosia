// AvatarCropEditorSheet — macOS 27.3 Golden Gate IKPTEditorView-view-240x310
// User picture cropper with zoom slider, effects toggle, camera capture, Cancel, and Done.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 240
    implicitHeight: 310
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property bool matchNib: false
    property bool hostedInSheet: false
    property url imageSource: ""
    property real zoom: 0.0
    property bool effectsOpen: false
    property string errorText: ""
    signal takePhoto()
    signal cancelled()
    signal accepted()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    onIsDarkChanged: {
        plusIcon.requestPaint()
        starIcon.requestPaint()
        camIcon.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    // Image crop canvas well (200x200)
    Rectangle {
        x: 20
        y: 20
        width: 200
        height: 200
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        clip: true
        Image {
            anchors.centerIn: parent
            width: 200 * (1 + root.zoom * 1.5)
            height: 200 * (1 + root.zoom * 1.5)
            source: root.imageSource
            fillMode: Image.PreserveAspectCrop
            visible: String(root.imageSource) !== ""
        }
    }

    // Zoom out "-" / slider / "+" / star (keep zoom slider physical LTR)
    Item {
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        z: 0

        Item {
            x: 20; y: 244; width: 16; height: 20
            Rectangle {
                x: 3.5; y: 9.5; width: 9; height: 1
                color: root.isDark ? "#a0a0a0" : "#7b7b7b"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.zoom = Math.max(0.0, root.zoom - 0.1)
            }
        }

        // Slider track + pill thumb
        Item {
            id: sliderArea
            x: 44; y: 244; width: 128; height: 20

            Rectangle {
                x: 0; y: 8; width: parent.width; height: 4; radius: 2
                color: root.isDark ? "#393838" : "#e6e6e6"
            }

            // Subtle thumb halo in Light mode
            Rectangle {
                visible: !root.isDark
                x: thumb.x - 0.5; y: thumb.y - 0.5
                width: thumb.width + 1; height: thumb.height + 1
                radius: 7.5
                color: "transparent"
                border.width: 0.5
                border.color: "#d4d4d4"
            }

            Rectangle {
                id: thumb
                x: root.zoom * (sliderArea.width - width)
                y: 3
                width: 18; height: 14; radius: 7
                color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                function updateZoom(mx) {
                    var t = (mx - thumb.width / 2) / (sliderArea.width - thumb.width)
                    root.zoom = Math.max(0.0, Math.min(1.0, t))
                }
                onPressed: function(e) { updateZoom(e.x) }
                onPositionChanged: function(e) { if (pressed) updateZoom(e.x) }
            }
        }

        // Zoom in "+"
        Item {
            x: 180; y: 244; width: 16; height: 20
            Canvas {
                id: plusIcon
                x: 3.5; y: 5.5; width: 9; height: 9
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.fillStyle = root.isDark ? "#9a9a9a" : "#7b7b7b"
                    ctx.fillRect(0, 4, 9, 1)
                    ctx.fillRect(4, 0, 1, 9)
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.zoom = Math.min(1.0, root.zoom + 0.1)
            }
        }

        // Effects star / 5-petal icon (disabled unless matchNib — no photo filter backend)
        Item {
            x: 204; y: 246; width: 16; height: 16
            enabled: root.matchNib
            opacity: root.matchNib ? 1.0 : 0.35
            Canvas {
                id: starIcon
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#9a9a9a" : "#7b7b7b"
                    ctx.lineWidth = 0.9
                    ctx.lineJoin = "round"
                    var cx = 8.2, cy = 8.2, ro = 5.6, ri = 2.4
                    ctx.beginPath()
                    for (var i = 0; i < 10; i++) {
                        var ang = -Math.PI / 2 + i * Math.PI / 5
                        var r = (i % 2 === 0) ? ro : ri
                        var px = cx + Math.cos(ang) * r
                        var py = cy + Math.sin(ang) * r
                        if (i === 0) ctx.moveTo(px, py)
                        else ctx.lineTo(px, py)
                    }
                    ctx.closePath()
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.effectsOpen = !root.effectsOpen
            }
        }
    }

    // Camera capture button (disabled unless matchNib — no webcam capture backend)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 13; y: 280; width: 37; height: 24; radius: 6
        enabled: root.matchNib
        opacity: root.matchNib ? 1.0 : 0.35
        color: root.isDark ? "#353333" : "#ebebeb"

        Canvas {
            id: camIcon
            x: 10.5; y: 6; width: 16; height: 12.5
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var fg = root.isDark ? "#e0e0e0" : "#242424"
                var bg = root.isDark ? "#353333" : "#ebebeb"
                ctx.fillStyle = fg
                // Camera body (rounded rect)
                var rx = 0, ry = 2.2, rw = 16, rh = 10.3, r = 2.2
                ctx.beginPath()
                ctx.moveTo(rx + r, ry)
                ctx.lineTo(rx + rw - r, ry)
                ctx.quadraticCurveTo(rx + rw, ry, rx + rw, ry + r)
                ctx.lineTo(rx + rw, ry + rh - r)
                ctx.quadraticCurveTo(rx + rw, ry + rh, rx + rw - r, ry + rh)
                ctx.lineTo(rx + r, ry + rh)
                ctx.quadraticCurveTo(rx, ry + rh, rx, ry + rh - r)
                ctx.lineTo(rx, ry + r)
                ctx.quadraticCurveTo(rx, ry, rx + r, ry)
                ctx.closePath()
                ctx.fill()
                // Top viewfinder bump
                ctx.beginPath()
                ctx.moveTo(4.5, 2.4)
                ctx.lineTo(5.7, 0.2)
                ctx.lineTo(10.3, 0.2)
                ctx.lineTo(11.5, 2.4)
                ctx.closePath()
                ctx.fill()
                // Lens ring cutout
                ctx.beginPath()
                ctx.arc(8.0, 7.3, 3.2, 0, Math.PI * 2)
                ctx.fillStyle = bg
                ctx.fill()
                // Lens inner circle
                ctx.beginPath()
                ctx.arc(8.0, 7.3, 2.0, 0, Math.PI * 2)
                ctx.fillStyle = fg
                ctx.fill()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.takePhoto()
        }
    }

    // Inline crop error (when saving the cropped avatar fails, never silently save uncropped)
    Text {
        objectName: "avatarCropErrorLabel"
        visible: root.errorText !== "" && !root.matchNib
        anchors.left: parent.left; anchors.leftMargin: 13; y: 263; width: 214; height: 14
        text: root.errorText
        color: root.isDark ? "#ff453a" : "#ff3b30"
        font.family: Theme.uiFont
        font.pixelSize: 10
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Cancel button
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 98; y: 280; width: 66; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            objectName: "avatarCropCancelBtn"
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Done button
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 171; y: 280; width: 56; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: qsTr("Done")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            objectName: "avatarCropDoneBtn"
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
