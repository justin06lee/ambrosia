import QtQuick

// A disk's picture, 64 across: a brushed-aluminum drive standing on its
// chamfered foot — silver for an internal drive (with an original blue
// Ambrosia system badge when mounted as the OS root volume), amber with a
// plug mark for an external drive, and light silver with document lines for
// a disk image. 100% original shapes.
Item {
    id: icon

    // internal, external or image
    property string kind: "internal"
    // true for the active OS startup volume
    property bool system: false

    readonly property var tones: kind === "external" ? ["#ffc652", "#ee9719", "#c2c2c6", "#9a5706"]
        : kind === "image" ? ["#fafafb", "#d8d8dd", "#b5b5bb", "#8e8e96"]
        : ["#dcdce0", "#b2b2b8", "#74747a", "#7f7f86"]

    width: 64
    height: 64

    // Subtle ground drop shadow under the drive.
    Rectangle {
        x: 11
        y: 53
        width: 42
        height: 6
        radius: 3
        color: Qt.rgba(0, 0, 0, 0.16)
    }

    Rectangle {
        id: body
        x: 10
        y: 4
        width: 44
        height: 54
        radius: 5
        clip: true
        gradient: Gradient {
            GradientStop { position: 0.0; color: icon.tones[0] }
            GradientStop { position: 0.84; color: icon.tones[1] }
            GradientStop { position: 1.0; color: icon.tones[2] }
        }
        border.width: 0.6
        border.color: Qt.rgba(0, 0, 0, 0.22)

        // Subtle cylindrical side shading along the left and right edges.
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.16) }
                GradientStop { position: 0.08; color: Qt.rgba(1, 1, 1, 0.32) }
                GradientStop { position: 0.18; color: "transparent" }
                GradientStop { position: 0.82; color: "transparent" }
                GradientStop { position: 0.92; color: Qt.rgba(1, 1, 1, 0.28) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.18) }
            }
        }

        // Top metallic highlight rim.
        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: 1.5
            radius: 1
            color: Qt.rgba(1, 1, 1, 0.45)
        }

        // Embossed emblem on the drive face.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 11
            width: 20
            height: 24
            opacity: icon.kind === "internal" ? 0.48 : 0.78
            // External plug and cable.
            Rectangle { visible: icon.kind === "external"; x: 7; y: 0; width: 6; height: 5; radius: 1; color: icon.tones[3] }
            Rectangle { visible: icon.kind === "external"; x: 5.5; y: 4; width: 9; height: 8; radius: 1.5; color: icon.tones[3] }
            Rectangle { visible: icon.kind === "external"; x: 9; y: 12; width: 2; height: 11; radius: 1; color: icon.tones[3] }
            // Internal platter & spindle mark.
            Rectangle {
                visible: icon.kind === "internal"
                x: 1
                y: 2
                width: 18
                height: 18
                radius: 9
                color: icon.tones[3]
                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: icon.tones[0]
                }
            }
            // Disk image document lines.
            Repeater {
                model: icon.kind === "image" ? 4 : 0
                Rectangle {
                    required property int index
                    x: 2
                    y: 3 + index * 5
                    width: index === 3 ? 10 : 16
                    height: 2
                    radius: 1
                    color: icon.tones[3]
                }
            }
        }

        // Thin chamfered aluminum lip at bottom edge.
        Rectangle {
            y: parent.height - 5
            width: parent.width
            height: 5
            bottomLeftRadius: 5
            bottomRightRadius: 5
            gradient: Gradient {
                GradientStop { position: 0.0; color: icon.kind === "internal" ? "#7e7e84" : (icon.kind === "image" ? "#c8c8ce" : icon.tones[2]) }
                GradientStop { position: 1.0; color: icon.kind === "internal" ? "#626268" : (icon.kind === "image" ? "#b4b4ba" : icon.tones[2]) }
            }
            Rectangle {
                width: parent.width
                height: 0.75
                color: Qt.rgba(1, 1, 1, 0.32)
            }
            // Activity indicator dot only on external drives.
            Rectangle {
                visible: icon.kind === "external"
                x: parent.width - 8
                y: 1.5
                width: 2.5
                height: 2.5
                radius: 1.25
                color: "#f4f4f6"
            }
        }
    }

    // Original Ambrosia OS system badge tucked at bottom-right for the startup volume.
    Rectangle {
        visible: icon.system && icon.kind === "internal"
        x: 34
        y: 34
        width: 27
        height: 27
        radius: 7
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#28b8ff" }
            GradientStop { position: 1.0; color: "#0074f6" }
        }
        border.width: 0.75
        border.color: Qt.rgba(1, 1, 1, 0.45)

        // Subtle right-half lighter glass split (original Ambrosia Files badge).
        Rectangle {
            x: parent.width * 0.48
            y: 1
            width: parent.width * 0.52 - 1
            height: parent.height - 2
            topRightRadius: 5.5
            bottomRightRadius: 5.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#e6f6ff" }
                GradientStop { position: 1.0; color: "#a8dcff" }
            }
            opacity: 0.92
        }
        // Minimal folder/window emblem lines inside the badge.
        Rectangle {
            x: 6
            y: 7
            width: 5
            height: 2
            radius: 1
            color: "#ffffff"
            opacity: 0.9
        }
        Rectangle {
            x: 5
            y: 10
            width: 16
            height: 9
            radius: 2.5
            color: "transparent"
            border.width: 1.6
            border.color: "#15437a"
            opacity: 0.72
        }
    }
}
