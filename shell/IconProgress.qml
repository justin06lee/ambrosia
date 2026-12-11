import QtQuick

// How far along an app says something is (0 to 1), as a bar across its
// icon's foot; under 0 nothing shows. Laid over the icon's canvas like
// Badge.qml, by whoever shows the icon.
//
// Only QtQuick, so KWin's switcher can use it too.
Rectangle {
    id: bar

    property real progress: -1
    // The side of the icon it sits on.
    property real icon: 52

    visible: progress >= 0
    x: icon * 0.14
    y: icon * 0.78
    width: icon * 0.72
    height: Math.max(4, Math.round(icon * 0.085))
    radius: height / 2
    color: Qt.rgba(0, 0, 0, 0.55)
    border.width: 0.5
    border.color: Qt.rgba(1, 1, 1, 0.35)

    Rectangle {
        x: 1
        y: 1
        width: Math.max(height, (parent.width - 2) * Math.max(0, Math.min(1, bar.progress)))
        height: parent.height - 2
        radius: height / 2
        color: "white"
    }
}
