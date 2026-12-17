import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    property string text: ""
    property string iconSource: "qrc:/icons/lucide/info.svg"
    property bool isWarning: false
    property bool isSuccess: false

    Layout.fillWidth: true
    implicitHeight: Math.max(38, rowLayout.implicitHeight + 20)
    radius: 8
    color: "#3c3836"
    border.color: {
        if (isWarning) return "#d79921";
        if (isSuccess) return "#b8bb26";
        return "#504945";
    }
    border.width: 1

    RowLayout {
        id: rowLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        spacing: 10

        Kirigami.Icon {
            source: root.iconSource
            isMask: true
            implicitWidth: 16
            implicitHeight: 16
            Layout.alignment: Qt.AlignTop
            color: {
                if (root.isWarning) return "#fabd2f";
                if (root.isSuccess) return "#b8bb26";
                return "#83a598";
            }
        }

        Text {
            text: root.text
            font.pixelSize: 11
            color: {
                if (root.isWarning) return "#fabd2f";
                if (root.isSuccess) return "#b8bb26";
                return "#ebdbb2";
            }
            lineHeight: 1.3
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }
}
