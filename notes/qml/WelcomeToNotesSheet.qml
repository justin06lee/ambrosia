import QtQuick
import Ambrosia

// Notes "Welcome to Notes" startup sheet (475x600 pt, measured offscreen
// from macOS 27.3 Notes.app ICMStartupViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string secondaryLabel: "Do not localize"
    property string primaryLabel: "Do not localize"

    signal secondaryClicked()
    signal primaryClicked()

    implicitWidth: 475
    implicitHeight: 600

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color subHeadingInk: dark ? "#8e8e93" : "#808080"
    readonly property color bodyInk: dark ? "#9a9a9a" : "#808080"
    readonly property color btnBg: "#e4af09"
    readonly property color btnPressed: "#c99907"
    readonly property color btnInk: dark ? "#000000" : "#ffffff"
    readonly property color greenInk: dark ? "#30d158" : "#34c759"
    readonly property color secBlueInk: dark ? "#165f9f" : "#97c4ff"
    readonly property color priBlueInk: dark ? "#0091ff" : "#0088ff"
    readonly property color goldInk: dark ? "#ffd601" : "#ffcc01"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 68; y: 68
            text: "Welcome to Notes"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ opsz: 28 })
            renderType: Text.NativeRendering
        }

        Text {
            x: 68; y: 101; width: 343
            wrapMode: Text.WordWrap
            text: "Great new tools for notes synced to your iCloud account."
            color: root.subHeadingInk
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ opsz: 28 })
            renderType: Text.NativeRendering
        }

        // Row 1: Add Almost Anything (green 2x2 collage icon)
        Canvas {
            x: 68; y: 224; width: 60; height: 60
            property bool dk: root.dark; onDkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = root.greenInk; c.strokeStyle = root.greenInk;
                // Camera
                c.beginPath(); c.roundedRect(1, 9, 22, 16, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(7, 6, 10, 4, 2, 2); c.fill();
                c.fillStyle = root.ground; c.beginPath(); c.arc(12, 17, 4.2, 0, Math.PI * 2); c.fill();
                c.fillStyle = root.greenInk; c.beginPath(); c.arc(12, 17, 2.2, 0, Math.PI * 2); c.fill();
                // Squiggle
                c.lineWidth = 2.4; c.lineCap = "round";
                c.beginPath(); c.moveTo(28, 12); c.bezierCurveTo(36, 4, 34, 26, 42, 22); c.bezierCurveTo(48, 18, 42, 6, 49, 10); c.stroke();
                // Pin
                c.beginPath(); c.arc(12, 37, 4.5, 0, Math.PI * 2); c.fill();
                c.lineWidth = 2.2; c.beginPath(); c.moveTo(12, 41); c.lineTo(12, 53); c.stroke();
                // Play circle
                c.beginPath(); c.arc(38, 43, 11.5, 0, Math.PI * 2); c.fill();
                c.fillStyle = root.ground;
                c.beginPath(); c.moveTo(35, 38); c.lineTo(43.5, 43); c.lineTo(35, 48); c.closePath(); c.fill();
            }
        }
        Text { x: 148; y: 225.5; text: "Add Almost Anything"; color: root.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        Text { x: 148; y: 249.5; width: 248; wrapMode: Text.WordWrap; text: "Capture documents, audio, photos, and more for a richer Notes experience."; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

        // Row 2: Note to Self, or with Anyone (blue people icon)
        Canvas {
            x: 68; y: 313; width: 60; height: 66
            property bool dk: root.dark; onDkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                // Secondary person left
                c.fillStyle = root.secBlueInk;
                c.beginPath(); c.arc(17, 25, 7, 0, Math.PI * 2); c.fill();
                c.beginPath(); c.arc(17, 46, 13, Math.PI, 0); c.closePath(); c.fill();
                // Primary person right
                c.fillStyle = root.priBlueInk;
                c.beginPath(); c.arc(38, 22, 8.5, 0, Math.PI * 2); c.fill();
                c.beginPath(); c.arc(38, 48, 16, Math.PI, 0); c.closePath(); c.fill();
            }
        }
        Text { x: 148; y: 317.5; text: "Note to Self, or with Anyone"; color: root.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        Text { x: 148; y: 341.5; width: 248; wrapMode: Text.WordWrap; text: "Invite others to view or make changes to a note."; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

        // Row 3: Organize Your Thoughts (gold check circle)
        Canvas {
            x: 68; y: 405; width: 60; height: 66
            property bool dk: root.dark; onDkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = root.goldInk;
                c.beginPath(); c.arc(30, 33, 26, 0, Math.PI * 2); c.fill();
                c.strokeStyle = root.ground;
                c.lineWidth = 3.4; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath(); c.moveTo(19, 34.5); c.lineTo(27.5, 43); c.lineTo(41, 24); c.stroke();
            }
        }
        Text { x: 148; y: 409.5; text: "Organize Your Thoughts"; color: root.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        Text { x: 148; y: 433.5; width: 248; wrapMode: Text.WordWrap; text: "Format your notes with tables, titles, checklists, and text styles."; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

        // Bottom buttons
        Rectangle {
            x: 218; y: 556; width: 113.5; height: 24; radius: 7
            color: secMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.secondaryLabel; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: secMa; anchors.fill: parent; onClicked: root.secondaryClicked() }
        }
        Rectangle {
            x: 341.5; y: 556; width: 113.5; height: 24; radius: 7
            color: priMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.primaryLabel; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: priMa; anchors.fill: parent; onClicked: root.primaryClicked() }
        }
    }
}
