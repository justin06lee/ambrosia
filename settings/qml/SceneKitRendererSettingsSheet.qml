// SceneKitRendererSettingsSheet.qml — SceneKit 3D renderer debug and inspection settings HUD
// Reference: macOS 27.3 SCNRendererOptions-win-644x598
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 644
    implicitHeight: 598
    width: implicitWidth
    height: implicitHeight

    property string debugOption: "None"
    property string antialiasing: "MSAA 4x"
    property string superSampling: "1x"
    property string cameraMode: "Turntable"
    property string manipulatorSpace: "Local"
    property bool retina: true
    property bool defaultLighting: false
    property bool taa: false
    property bool jittering: false
    property bool hideOverlays: false
    property bool allowsCameraControl: false
    property bool useFreeCam: false
    property bool rendersContinuously: false
    property bool syncWithVbl: true
    property bool frozen: false
    property bool playing: false
    property real drawCallProgress: 1.0
    property real sceneTimeProgress: 0.5
    property color viewBgColor: "#1537ff"
    property color sceneBgColor: "#1537ff"

    signal closeClicked()
    signal freezeToggled(bool frozen)
    signal inspectClicked()
    signal benchmarkClicked()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color titleColor: dark ? "#e8e8e8" : "#3a3a3a"
    readonly property color disabledTextColor: dark ? "#6e6e6e" : "#9c9c9c"
    readonly property color divColor: dark ? "#484848" : "#dbdbdb"
    readonly property color ctrlBg: dark ? "#3d3d3d" : "#e0e0e0"
    readonly property color ctrlPressedBg: dark ? "#4e4e4e" : "#cecece"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkUnsel: dark ? "#414141" : "#dcdcdc"
    readonly property color chkSel: dark ? "#4b4b4b" : "#d3d3d3"
    readonly property color chkDis: dark ? "#363636" : "#e6e6e6"
    readonly property color comboBg: dark ? "#181818" : "#ffffff"
    readonly property color comboBorder: dark ? "#404040" : "#d0d0d0"
    readonly property color wellOuter: dark ? "#414141" : "#dcdcdc"
    readonly property color splitBorder: dark ? "#1a1a1a" : "#e5e5e5"
    readonly property color closeBg: dark ? "#565656" : "#bbbbbb"

    component MiniPopUp: Rectangle {
        id: mp
        property string label: ""
        property bool enabledControl: true
        signal clicked()
        height: 16
        radius: 4
        color: mp.enabledControl ? (mpArea.pressed ? root.ctrlPressedBg : root.ctrlBg) : root.ctrlBg

        Text {
            x: 8
            width: parent.width - 20
            anchors.verticalCenter: parent.verticalCenter
            text: mp.label
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: mp.enabledControl ? root.ctrlText : root.disabledTextColor
        }

        Canvas {
            id: mpChev
            x: parent.width - 13
            y: 3
            width: 8
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = mp.enabledControl ? (root.dark ? "#d8d8d8" : "#222222") : root.disabledTextColor
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 3.8); ctx.lineTo(4.0, 1.3); ctx.lineTo(6.5, 3.8)
                ctx.moveTo(1.5, 6.2); ctx.lineTo(4.0, 8.7); ctx.lineTo(6.5, 6.2)
                ctx.stroke()
            }
        }
        Connections { target: root; function onDarkChanged() { mpChev.requestPaint() } }
        MouseArea { id: mpArea; anchors.fill: parent; enabled: mp.enabledControl; onClicked: mp.clicked() }
    }

    component MiniCheck: Rectangle {
        id: mc
        property bool checked: false
        property bool enabledControl: true
        signal toggled()
        width: 12; height: 12; radius: 3
        color: !mc.enabledControl ? root.chkDis : (mc.checked ? root.chkSel : root.chkUnsel)
        Canvas {
            id: mcTick
            anchors.fill: parent
            visible: mc.checked
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#ffffff" : "#1d1d1d"
                ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(5.0, 8.5); ctx.lineTo(9.2, 3.5)
                ctx.stroke()
            }
        }
        Connections { target: mc; function onCheckedChanged() { mcTick.requestPaint() } }
        Connections { target: root; function onDarkChanged() { mcTick.requestPaint() } }
        MouseArea { anchors.fill: parent; enabled: mc.enabledControl; onClicked: mc.toggled() }
    }

    component MiniCombo: Rectangle {
        id: cb
        property string currentText: "None"
        width: 127; height: 18; radius: 4
        color: root.comboBg
        border.width: 1
        border.color: root.comboBorder

        Text {
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: cb.currentText
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.textColor
        }

        Rectangle {
            x: parent.width - 17; y: 2; width: 15; height: 14; radius: 3
            color: root.dark ? "#313131" : "#ebebeb"
            Canvas {
                id: cbArr
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#d8d8d8" : "#222222"
                    ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.5, 5.5); ctx.lineTo(7.5, 8.5); ctx.lineTo(10.5, 5.5)
                    ctx.stroke()
                }
            }
            Connections { target: root; function onDarkChanged() { cbArr.requestPaint() } }
        }
    }

    Rectangle { anchors.fill: parent; color: root.bgColor }

    // Top close circle & title
    Rectangle {
        x: 6; y: 8.5; width: 9; height: 9; radius: 4.5; color: root.closeBg
        Canvas {
            id: closeX
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#222222" : "#f0f0f0"
                ctx.lineWidth = 1.1; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 2.8); ctx.lineTo(6.2, 6.2)
                ctx.moveTo(6.2, 2.8); ctx.lineTo(2.8, 6.2)
                ctx.stroke()
            }
        }
        Connections { target: root; function onDarkChanged() { closeX.requestPaint() } }
        MouseArea { anchors.fill: parent; onClicked: root.closeClicked() }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5
        text: "Settings"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.titleColor
    }

    // Section 1: Renderer (left) & View (right)
    Text { x: 16; y: 28; text: "Renderer"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.textColor }
    Rectangle { x: 72; y: 34.5; width: 241; height: 1; color: root.divColor }
    Text { x: 329; y: 28; text: "View"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.textColor }
    Rectangle { x: 363; y: 34.5; width: 269; height: 1; color: root.divColor }

    // Renderer controls
    Text { x: 20; y: 48; text: "Options"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniPopUp { x: 70; y: 46.5; width: 126; label: "Displayed items"; enabledControl: false }
    MiniPopUp {
        x: 205; y: 46.5; width: 110; label: root.debugOption
        onClicked: root.debugOption = root.debugOption === "None" ? "Wireframe" : "None"
    }

    Rectangle {
        x: 19; y: 76; width: 53; height: 16; radius: 4
        color: freezeArea.pressed ? root.ctrlPressedBg : root.ctrlBg
        Text { anchors.centerIn: parent; text: "freeze"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.ctrlText }
        MouseArea { id: freezeArea; anchors.fill: parent; onClicked: { root.frozen = !root.frozen; root.freezeToggled(root.frozen) } }
    }

    // Draw-call slider + stepper
    Rectangle { x: 84; y: 76; width: 186; height: 4; radius: 2; color: root.dark ? "#515151" : "#cecece" }
    Rectangle { x: 84 + root.drawCallProgress * 179; y: 70.5; width: 8; height: 15; radius: 4; color: "#ffffff" }
    Rectangle {
        x: 277; y: 70.5; width: 13; height: 16; radius: 4; color: root.ctrlBg
        Rectangle { x: 0; y: 8; width: 13; height: 8; radius: 4; color: root.dark ? "#323232" : "#e7e7e7" }
    }
    MiniCheck { x: 80; y: 85.5; enabledControl: false }
    Text { x: 96; y: 86; text: "isolate"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.disabledTextColor }
    MiniCheck { x: 16; y: 97.5; checked: root.hideOverlays; onToggled: root.hideOverlays = !root.hideOverlays }
    Text { x: 32; y: 98; text: "hide overlays"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }

    // View controls
    Text { x: 336; y: 48; text: "Background"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    Rectangle {
        x: 411.5; y: 44; width: 38; height: 21; radius: 10; color: root.wellOuter
        Rectangle { x: 4; y: 4; width: 30; height: 13; radius: 6; color: root.viewBgColor }
    }
    MiniCheck { x: 498; y: 49.5; checked: root.retina; onToggled: root.retina = !root.retina }
    Text { x: 514; y: 50; text: "Retina"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniCheck { x: 550; y: 49.5; checked: root.defaultLighting; onToggled: root.defaultLighting = !root.defaultLighting }
    Text { x: 566; y: 50; text: "default lighting"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }

    Text { x: 336; y: 71; text: "Antialiasing"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniPopUp { x: 410; y: 69.5; width: 79; label: root.antialiasing; onClicked: root.antialiasing = root.antialiasing === "MSAA 4x" ? "None" : "MSAA 4x" }
    MiniCheck { x: 500; y: 68; checked: root.taa; onToggled: root.taa = !root.taa }
    Text { x: 516; y: 69; text: "TAA"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniCheck { x: 550; y: 67; checked: root.jittering; onToggled: root.jittering = !root.jittering }
    Text { x: 566; y: 68; text: "jitterring"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }

    Text { x: 336; y: 92; text: "Super Sampling"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniPopUp { x: 410; y: 90.5; width: 79; label: root.superSampling; onClicked: root.superSampling = root.superSampling === "1x" ? "2x" : "1x" }

    // Section 2: Camera (left) & Timing (right)
    Text { x: 16; y: 109; text: "Camera"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.textColor }
    Rectangle { x: 65; y: 115.5; width: 248; height: 1; color: root.divColor }
    Text { x: 329; y: 109; text: "Timing"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.textColor }
    Rectangle { x: 371; y: 115.5; width: 261; height: 1; color: root.divColor }

    // Camera controls
    MiniCheck { x: 19; y: 127.5; checked: root.allowsCameraControl; onToggled: root.allowsCameraControl = !root.allowsCameraControl }
    Text { x: 35; y: 128; text: "Allows camera control"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniCheck { x: 145; y: 127.5; checked: root.useFreeCam; onToggled: root.useFreeCam = !root.useFreeCam }
    Text { x: 161; y: 128; text: "Use free cam"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniPopUp { x: 236; y: 125.5; width: 79; label: root.cameraMode; onClicked: root.cameraMode = root.cameraMode === "Fly" ? "Orbit" : "Fly" }

    Text { x: 21; y: 148; text: "Point of View"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniCombo { x: 93; y: 145 }
    Rectangle {
        x: 228; y: 143.5; width: 53; height: 20; radius: 5
        color: inspArea.pressed ? root.ctrlPressedBg : root.ctrlBg
        Text { anchors.centerIn: parent; text: "inspect"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.ctrlText }
        MouseArea { id: inspArea; anchors.fill: parent; onClicked: root.inspectClicked() }
    }

    Text { x: 21; y: 168; text: "Point of Culling"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniCombo { x: 93; y: 165 }

    // Timing controls
    MiniCheck { x: 329; y: 128.5; checked: root.rendersContinuously; onToggled: root.rendersContinuously = !root.rendersContinuously }
    Text { x: 345; y: 129; text: "renders continuously"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }

    Text { x: 333; y: 148; text: "Scene Time"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    Rectangle {
        x: 395; y: 143.5; width: 30; height: 20; radius: 5; color: root.ctrlBg
        Text { anchors.centerIn: parent; text: root.playing ? "||" : ">"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.playing = !root.playing }
    }
    Rectangle { x: 434; y: 149; width: 130; height: 4; radius: 2; color: root.chkUnsel }
    Rectangle { x: 434; y: 149; width: Math.max(4, root.sceneTimeProgress * 122 + 4); height: 4; radius: 2; color: root.dark ? "#5f5f5f" : "#c1c1c1" }
    Rectangle { x: 434 + root.sceneTimeProgress * 122; y: 143.5; width: 8; height: 15; radius: 4; color: "#ffffff" }
    Rectangle {
        x: 571; y: 139.5; width: 30; height: 20; radius: 5; color: root.ctrlBg
        Text { anchors.centerIn: parent; text: "\u21bb"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.sceneTimeProgress = 0.0 }
    }

    Text { x: 333; y: 167; text: "bench:"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    Rectangle {
        x: 370; y: 165; width: 39; height: 16; radius: 4; color: root.ctrlBg
        Text { anchors.centerIn: parent; text: "run"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.benchmarkClicked() }
    }
    MiniCheck { x: 458; y: 166.5; checked: root.syncWithVbl; onToggled: root.syncWithVbl = !root.syncWithVbl }
    Text { x: 474; y: 167; text: "Sync with VBL"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }

    // Section 3: Scene
    Text { x: 16; y: 194; text: "Scene"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.textColor }
    Rectangle { x: 57; y: 200.5; width: 575; height: 1; color: root.divColor }

    Text { x: 20; y: 221; text: "Background"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    Rectangle {
        x: 80.5; y: 216; width: 38; height: 21; radius: 10; color: root.wellOuter
        Rectangle { x: 4; y: 4; width: 30; height: 13; radius: 6; color: root.sceneBgColor }
    }
    Rectangle {
        x: 125; y: 216; width: 38; height: 21; radius: 5
        color: root.dark ? "#0a0a0a" : "#f5f5f5"
        border.width: 1.5; border.color: root.dark ? "#515151" : "#c6c6c6"
        Rectangle { x: 0; y: 9; width: parent.width; height: 3.5; color: root.bgColor }
    }
    Text { x: 184; y: 221; text: "IBL"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    Rectangle {
        x: 204; y: 216; width: 38; height: 21; radius: 5
        color: root.dark ? "#0a0a0a" : "#f5f5f5"
        border.width: 1.5; border.color: root.dark ? "#515151" : "#c6c6c6"
        Rectangle { x: 0; y: 9; width: parent.width; height: 3.5; color: root.bgColor }
    }

    Text { x: 329; y: 218; text: "Manipulators"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.textColor }
    MiniPopUp { x: 389; y: 215.5; width: 65; label: root.manipulatorSpace; onClicked: root.manipulatorSpace = root.manipulatorSpace === "Local" ? "World" : "Local" }
    Rectangle { x: 460; y: 215.5; width: 26; height: 16; radius: 4; color: root.ctrlBg }
    Rectangle { x: 492; y: 215.5; width: 26; height: 16; radius: 4; color: root.ctrlBg }

    MiniPopUp { x: 19; y: 243.5; width: 86; label: "Export As..." }

    // Bottom dual scene-graph / inspector split panes
    Rectangle {
        x: 11; y: 267; width: 310; height: 317
        color: root.bgColor
        border.width: 1; border.color: root.splitBorder
    }

    Rectangle {
        x: 323; y: 267; width: 310; height: 317
        color: root.bgColor
        border.width: 1; border.color: root.splitBorder
    }
}
