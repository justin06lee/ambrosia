import QtQuick
import Ambrosia

// Disk Utility RAID Assistant Step 1 (Choose RAID Type), pixel-matched to
// macOS 26's SUChooseRAIDTypeController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property int selectedType: 0   // 0 = RAID 0, 1 = RAID 1, 2 = JBOD

    signal typeChosen(int index)

    width: 485
    height: 321
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color radioOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioOff: dark ? "#343434" : "#dedede"
    readonly property color radioDot: dark ? "#e1e1e1" : "#202020"

    Text {
        x: 20
        y: 20
        width: 420
        wrapMode: Text.WordWrap
        text: "Select the type of RAID you would like to create using Disk Utility. Different RAID types can provide different levels of data protection or performance."
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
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
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0
                text: modelData.title
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                renderType: Text.NativeRendering
            }

            Text {
                x: 20
                y: 20
                width: 365
                wrapMode: Text.WordWrap
                text: modelData.desc
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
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
