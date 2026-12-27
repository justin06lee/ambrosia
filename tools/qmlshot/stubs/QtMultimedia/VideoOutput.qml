import QtQuick

Item {
    enum FillMode { Stretch = 0, PreserveAspectFit = 1, PreserveAspectCrop = 2 }
    property int fillMode: VideoOutput.PreserveAspectFit
}
