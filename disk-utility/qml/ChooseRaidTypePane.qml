import QtQuick
import Ambrosia

// Disk Utility RAID Assistant Step 1 (Choose RAID Type), pixel-matched to
// macOS 27.3's SUChooseRAIDTypeController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property int selectedType: 0   // 0 = RAID 0, 1 = RAID 1, 2 = JBOD

    signal typeChosen(int index)

    width: 485
    height: 321
    color: dark ? "#272727" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color inkPrimary: dark ? "#e3e3e3" : "#343434"
    readonly property color radioOn: activeControls ? (dark ? "#127eff" : "#0078fa") : (dark ? "#4e4e4e" : "#e2e2e2")
    readonly property color radioOff: dark ? "#424242" : "#ebebeb"
    readonly property color radioDot: activeControls ? "#ffffff" : (dark ? "#e7e7e7" : "#2c2c2c")

    Text {
        x: 20
        y: 20.5
        width: 420
        wrapMode: Text.WordWrap
        text: "Select the type of RAID you would like to create using Disk Utility. Different RAID types can provide different levels of data protection or performance."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.NativeRendering
    }

    readonly property var raidOptions: [
        {
            y: 88,
            title: "Striped (RAID 0)",
            desc: "Splits data evenly across two or more disks, without parity of information, with speed as the intended goal."
        },
        {
            y: 156,
            title: "Mirrored (RAID 1)",
            desc: "An exact copy of a set of data on two or more disks. This type is useful when read performance or reliability is more important."
        },
        {
            y: 224,
            title: "Concatenated (JBOD)",
            desc: "Concatenated disks is not a RAID, it is a group of disks connected together for the purpose of creating a larger disk."
        }
    ]

    Repeater {
        model: root.raidOptions
        Item {
            x: 60
            y: modelData.y
            width: 390
            height: 52

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: index === root.selectedType ? root.radioOn : root.radioOff

                Rectangle {
                    visible: index === root.selectedType
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0.5
                text: modelData.title
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            Text {
                x: 20
                y: 20.5
                width: 365
                wrapMode: Text.WordWrap
                text: modelData.desc
                color: root.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.selectedType = index;
                    root.typeChosen(index);
                }
            }
        }
    }
}
