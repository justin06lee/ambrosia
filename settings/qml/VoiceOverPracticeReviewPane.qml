// macOS 27.3 VoiceOver Quickstart "VoiceOver Review" practice form pane (Practice.nib, 732×486).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 732
    implicitHeight: 486

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "VoiceOver Review"
    property string userName: ""
    property string passwordText: ""
    property bool announceAlerts: false
    property bool speakSelectedText: false
    property bool speakUnderMouse: false
    property int commentsMode: 0 // 0 = Show all, 1 = Hide all
    property var cities: ["Cupertino - U.S.A.", "San Francisco - U.S.A.", "Tokyo - Japan", "London - U.K."]
    property int cityIndex: 0
    property var languages: []
    property int selectedLanguage: -1

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20; y: 20; width: 692; height: 60.5
        color: "#cad8ff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 86.0; width: 696; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 2.5, 0, h)
            if (root.dark) {
                grad.addColorStop(0.0, "#232121")
                grad.addColorStop(0.18, "#292828")
                grad.addColorStop(0.45, "#2c2a2a")
                grad.addColorStop(1.0, "#2d2b2b")
            } else {
                grad.addColorStop(0.0, "#d3d3d3")
                grad.addColorStop(0.15, "#e6e6e6")
                grad.addColorStop(0.42, "#efefef")
                grad.addColorStop(0.75, "#f4f4f4")
                grad.addColorStop(1.0, "#f5f5f5")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.5)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.5)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.5)
            ctx.quadraticCurveTo(1.0, 1.5, r + 1.0, 1.5)
            ctx.lineTo(w - r - 1.0, 1.5)
            ctx.quadraticCurveTo(w - 1.0, 1.5, w - 1.0, r + 1.5)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(r + 1.0, 0.0, w - 2 * r - 2.0, 0.5)
            }
        }
    }

    Rectangle {
        x: 40; y: 108.5; width: 652; height: 98.5
        color: "#ddfeea"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"
    }

    // Left column: Name, Password, Settings, Comments
    Text {
        x: 40; y: 231; width: 80
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 128; y: 226; width: 221; height: 26; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
            onTextEdited: root.userName = text
        }
    }

    Text {
        x: 40; y: 265; width: 80
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 128; y: 260; width: 221; height: 26; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
            onTextEdited: root.passwordText = text
        }
    }

    component VoCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 200

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")
            Canvas {
                id: chkMark
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 23; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component VoRadio: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 120

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")
            Rectangle {
                visible: parent.parent.checked
                width: 6; height: 6; radius: 3
                anchors.centerIn: parent
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }
        Text {
            x: 23; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 40; y: 311; width: 80
        horizontalAlignment: Text.AlignRight
        text: "Settings:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    VoCheck { x: 129; y: 311; label: "Announce alert messages"; checked: root.announceAlerts; onToggled: root.announceAlerts = !root.announceAlerts }
    VoCheck { x: 129; y: 333; label: "Speak selected text"; checked: root.speakSelectedText; onToggled: root.speakSelectedText = !root.speakSelectedText }
    VoCheck { x: 129; y: 355; label: "Speak text under the mouse"; checked: root.speakUnderMouse; onToggled: root.speakUnderMouse = !root.speakUnderMouse }

    Text {
        x: 40; y: 379; width: 80
        horizontalAlignment: Text.AlignRight
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    VoRadio { x: 129; y: 379; label: "Show all"; checked: root.commentsMode === 0; onToggled: root.commentsMode = 0 }
    VoRadio { x: 129; y: 399; label: "Hide all"; checked: root.commentsMode === 1; onToggled: root.commentsMode = 1 }

    // Right column: Cities popup + Choose a Language list box
    Text {
        x: 401; y: 231
        text: "Cities:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 447.5; y: 226.5; width: 172; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.cities[root.cityIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        Canvas {
            id: cityChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cityIndex = (root.cityIndex + 1) % root.cities.length
        }
    }

    Text {
        x: 401; y: 265
        text: "Choose a Language:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 401; y: 289; width: 280; height: 135
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.languages
            delegate: Rectangle {
                required property int index
                required property string modelData
                width: ListView.view.width
                height: 22
                color: root.selectedLanguage === index ? Theme.accent.bg : "transparent"
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedLanguage === parent.index ? "#ffffff" : (root.dark ? "#e0e0e0" : "#242424")
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedLanguage = parent.index
                }
            }
        }
    }

    Canvas {
        id: botBar
        x: 18; y: 459.5; width: 696; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 0, 0, h - 2.5)
            if (root.dark) {
                grad.addColorStop(0.0, "#2d2b2b")
                grad.addColorStop(0.72, "#2c2b2b")
                grad.addColorStop(0.90, "#2c2a2a")
                grad.addColorStop(1.0, "#252323")
            } else {
                grad.addColorStop(0.0, "#f5f5f5")
                grad.addColorStop(0.70, "#f5f5f5")
                grad.addColorStop(0.85, "#f3f3f3")
                grad.addColorStop(1.0, "#e3e3e3")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.5)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.5)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.5)
            ctx.quadraticCurveTo(1.0, h - 1.5, r + 1.0, h - 1.5)
            ctx.lineTo(w - r - 1.0, h - 1.5)
            ctx.quadraticCurveTo(w - 1.0, h - 1.5, w - 1.0, h - r - 1.5)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(r + 1.0, h - 0.5, w - 2 * r - 2.0, 0.5)
            }
        }
    }
}
