import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    property string title: ""
    property string description: ""
    property string iconSource: ""
    property bool checked: false
    property bool interactive: true
    signal toggled(bool checked)

    Layout.fillWidth: true
    implicitHeight: Math.max(40, rowLayout.implicitHeight + 8)
    opacity: enabled ? 1.0 : 0.45

    MouseArea {
        anchors.fill: parent
        cursorShape: root.interactive && root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        hoverEnabled: true
        id: hoverArea
        onClicked: {
            if (root.interactive && root.enabled) {
                root.checked = !root.checked;
                root.toggled(root.checked);
            }
        }
    }

    RowLayout {
        id: rowLayout
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        spacing: 12

        Rectangle {
            visible: root.iconSource.length > 0
            implicitWidth: 24
            implicitHeight: 24
            radius: 5
            color: root.checked ? "#504945" : "#3c3836"
            border.color: root.checked ? "#d79921" : "#504945"
            border.width: 1

            Kirigami.Icon {
                anchors.centerIn: parent
                source: root.iconSource
                isMask: true
                implicitWidth: 13
                implicitHeight: 13
                color: root.checked ? "#d79921" : "#a89984"
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: root.title
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.checked ? "#ebdbb2" : "#d5c4a1"
            }

            Text {
                text: root.description
                font.pixelSize: 11
                color: "#a89984"
                visible: root.description.length > 0
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        // Custom Sleek Compact Gruvbox Switch
        Rectangle {
            id: switchTrack
            implicitWidth: 34
            implicitHeight: 18
            radius: 9
            color: root.checked ? "#d79921" : (hoverArea.containsMouse ? "#665c54" : "#504945")
            border.color: root.checked ? "#d79921" : (hoverArea.containsMouse ? "#7c6f64" : "#665c54")
            border.width: 1

            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on border.color { ColorAnimation { duration: 120 } }

            Rectangle {
                id: switchThumb
                width: 14
                height: 14
                radius: 7
                y: 2
                x: root.checked ? switchTrack.width - width - 2 : 2
                color: root.checked ? "#282828" : "#ebdbb2"

                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
                Behavior on color { ColorAnimation { duration: 120 } }
            }
        }
    }
}
