import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Button {
    id: root

    property string iconSource: ""
    property bool isPrimary: false
    property bool isDestructive: false

    leftPadding: 14
    rightPadding: 14
    topPadding: 6
    bottomPadding: 6

    implicitWidth: Math.max(80, btnRow.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(32, btnRow.implicitHeight + topPadding + bottomPadding)
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    Layout.alignment: Qt.AlignVCenter
    focusPolicy: Qt.TabFocus

    background: Rectangle {
        radius: 6
        color: {
            if (!root.enabled) return "#3c3836";
            if (root.isPrimary) {
                return root.down ? "#b57614" : (root.hovered ? "#fabd2f" : "#d79921");
            }
            if (root.isDestructive) {
                return root.down ? Qt.rgba(0.98, 0.29, 0.20, 0.25) : (root.hovered ? Qt.rgba(0.98, 0.29, 0.20, 0.18) : "#3c3836");
            }
            return root.down ? "#3c3836" : (root.hovered ? "#665c54" : "#504945");
        }

        border.color: {
            if (!root.enabled) return "#504945";
            if (root.isPrimary) return "#d79921";
            if (root.isDestructive) return root.hovered ? "#fb4934" : Qt.rgba(0.98, 0.29, 0.20, 0.50);
            if (root.activeFocus) return "#d79921";
            return root.hovered ? "#7c6f64" : "#665c54";
        }
        border.width: 1

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }

    contentItem: Item {
        implicitWidth: btnRow.implicitWidth
        implicitHeight: btnRow.implicitHeight

        Row {
            id: btnRow
            anchors.centerIn: parent
            spacing: 6

            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.iconSource.length > 0
                source: root.iconSource
                isMask: true
                implicitWidth: 15
                implicitHeight: 15
                color: {
                    if (!root.enabled) return "#7c6f64";
                    if (root.isPrimary) return "#282828";
                    if (root.isDestructive) return "#fb4934";
                    return root.hovered ? "#fbf1c7" : "#ebdbb2";
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                font.pixelSize: 12
                font.weight: root.isPrimary ? Font.Bold : Font.Medium
                color: {
                    if (!root.enabled) return "#7c6f64";
                    if (root.isPrimary) return "#282828";
                    if (root.isDestructive) return "#fb4934";
                    return root.hovered ? "#fbf1c7" : "#ebdbb2";
                }
            }
        }
    }
}
