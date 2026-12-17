import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    default property alias content: contentLayout.data
    property string title: ""
    property string description: ""
    property string iconSource: ""
    property var headerAction: null

    Layout.fillWidth: true
    implicitHeight: mainCol.implicitHeight + 24
    radius: 8
    color: "#3c3836"
    border.color: "#504945"
    border.width: 1

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 10

        // Optional Card Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.title.length > 0

            Rectangle {
                visible: root.iconSource.length > 0
                implicitWidth: 28
                implicitHeight: 28
                radius: 6
                color: "#504945"
                border.color: "#665c54"
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: root.iconSource
                    isMask: true
                    implicitWidth: 15
                    implicitHeight: 15
                    color: "#d79921"
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: root.title
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: "#ebdbb2"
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

            Loader {
                sourceComponent: root.headerAction
                visible: root.headerAction !== null
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#504945"
            visible: root.title.length > 0 && contentLayout.children.length > 0
        }

        // Card Content Slot
        ColumnLayout {
            id: contentLayout
            Layout.fillWidth: true
            spacing: 10
        }
    }
}
