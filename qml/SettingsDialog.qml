import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

Popup {
    id: root

    // Centralized design tokens
    QtObject {
        id: tokens
        readonly property int fontDialogTitle: 17
        readonly property int fontBody: 12
        readonly property int dialogPadding: 20
        readonly property int cornerRadius: 12
        readonly property int sidebarWidth: 205
        readonly property int buttonHeight: 34
    }

    // Independent dialog dimensions with bounds matching backend tests
    width: Math.min(settings ? settings.settingsDialogWidth : 960, (parent ? parent.width - 32 : 960))
    height: Math.min(settings ? settings.settingsDialogHeight : 680, (parent ? parent.height - 32 : 680))
    anchors.centerIn: Overlay.overlay
    modal: true
    focus: true
    dim: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        color: "#282828"
        radius: tokens.cornerRadius
        border.color: "#504945"
        border.width: 1
    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(0.08, 0.08, 0.08, 0.70)
        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }
    }

    onOpened: {
        window.notifyActivity();
    }

    function openTab(tabIndex) {
        if (typeof tabIndex === "number" && tabIndex >= 0 && tabIndex < categoryModel.count) {
            categoryList.currentIndex = tabIndex;
        } else if (typeof tabIndex === "string") {
            for (var i = 0; i < categoryModel.count; ++i) {
                if (categoryModel.get(i).name.toLowerCase().indexOf(tabIndex.toLowerCase()) !== -1) {
                    categoryList.currentIndex = i;
                    break;
                }
            }
        }
        open();
    }

    function setScrollPosition(ratio) {
        var page = contentStack.children[categoryList.currentIndex];
        if (page) {
            if (page.contentY !== undefined && page.contentHeight !== undefined) {
                var maxY = Math.max(0, page.contentHeight - page.height);
                page.contentY = ratio * maxY;
            } else if (page.ScrollBar && page.ScrollBar.vertical) {
                page.ScrollBar.vertical.position = ratio * (1.0 - page.ScrollBar.vertical.size);
            }
        }
    }

    ColorDialog {
        id: colorDialog
        title: "Select Solid Background Color"
        selectedColor: settings ? settings.solidColor : "#282828"
        onAccepted: {
            if (settings) {
                settings.solidColor = selectedColor;
            }
        }
    }

    ListModel {
        id: categoryModel
        ListElement { name: "General"; iconName: "qrc:/icons/lucide/settings.svg"; desc: "Startup & Inactivity" }
        ListElement { name: "Appearance"; iconName: "qrc:/icons/lucide/palette.svg"; desc: "Themes, Wallpapers & Visualizer" }
        ListElement { name: "Playback"; iconName: "qrc:/icons/lucide/play.svg"; desc: "Library & Audio Preferences" }
        ListElement { name: "Focus & Timer"; iconName: "qrc:/icons/lucide/timer.svg"; desc: "Intervals & Sounds" }
        ListElement { name: "Widgets & Layout"; iconName: "qrc:/icons/lucide/layout-grid.svg"; desc: "Overlays & Desktop Grid" }
        ListElement { name: "History & Help"; iconName: "qrc:/icons/lucide/help-circle.svg"; desc: "Stats, Shortcuts & About" }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: tokens.dialogPadding
        spacing: 12

        // Top Header Bar
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                implicitWidth: 32
                implicitHeight: 32
                radius: 6
                color: "#504945"
                border.color: "#665c54"
                border.width: 1

                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: "qrc:/icons/lucide/settings.svg"
                    isMask: true
                    implicitWidth: 18
                    implicitHeight: 18
                    color: "#d79921"
                }
            }

            ColumnLayout {
                spacing: 1
                Text {
                    text: "Settings"
                    font.pixelSize: tokens.fontDialogTitle
                    font.weight: Font.Bold
                    color: "#ebdbb2"
                }
                Text {
                    text: "Application & Study Preferences"
                    font.pixelSize: 11
                    color: "#a89984"
                }
            }

            Item { Layout.fillWidth: true }

            ToolButton {
                id: closeBtn
                implicitWidth: 32
                implicitHeight: 32
                focusPolicy: Qt.TabFocus
                ToolTip.text: "Close Settings (Esc)"
                ToolTip.visible: hovered
                onClicked: root.close()

                background: Rectangle {
                    radius: 6
                    color: closeBtn.hovered ? "#504945" : "transparent"
                    border.color: closeBtn.activeFocus ? "#d79921" : "transparent"
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 120 } }
                }

                contentItem: Item {
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: "qrc:/icons/lucide/x.svg"
                        isMask: true
                        implicitWidth: 16
                        implicitHeight: 16
                        color: closeBtn.hovered ? "#ebdbb2" : "#a89984"
                    }
                }
            }
        }

        // Horizontal Separator
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#504945"
        }

        // Main Two-Column Layout (Sidebar + Content Stack)
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Left Navigation Sidebar
            Rectangle {
                Layout.preferredWidth: tokens.sidebarWidth
                Layout.fillHeight: true
                color: "#1d2021"
                radius: 8
                border.color: "#3c3836"
                border.width: 1

                ListView {
                    id: categoryList
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4
                    model: categoryModel
                    currentIndex: 0
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        width: categoryList.width
                        height: 42
                        radius: 6
                        readonly property bool isSelected: index === categoryList.currentIndex

                        color: {
                            if (isSelected) return "#3c3836";
                            if (navHover.hovered) return "#282828";
                            return "transparent";
                        }
                        border.color: isSelected ? "#d79921" : (navHover.hovered ? "#504945" : "transparent")
                        border.width: 1

                        HoverHandler { id: navHover }
                        TapHandler { onTapped: categoryList.currentIndex = index }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            Kirigami.Icon {
                                source: model.iconName
                                isMask: true
                                implicitWidth: 16
                                implicitHeight: 16
                                color: isSelected ? "#d79921" : (navHover.hovered ? "#ebdbb2" : "#a89984")
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: model.name
                                    font.pixelSize: 12
                                    font.weight: isSelected ? Font.Bold : Font.Normal
                                    color: isSelected ? "#ebdbb2" : (navHover.hovered ? "#ebdbb2" : "#a89984")
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }
            }

            // Right Content Area (StackLayout of the 6 Clean Pages)
            StackLayout {
                id: contentStack
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: categoryList.currentIndex

                // 0: General
                SettingsGeneralTab {
                    id: generalTab
                }

                // 1: Appearance (with sub-tabs for Themes, Wallpapers & Visualizer)
                SettingsAppearanceTab {
                    id: appearanceTab
                }

                // 2: Playback (Library & Audio)
                SettingsPlaybackTab {
                    id: playbackTab
                }

                // 3: Focus & Timer (Durations, Presets & Sounds)
                SettingsPomodoroTab {
                    id: pomodoroTab
                }

                // 4: Widgets & Layout (Availability & Grid Layout Inspector)
                SettingsWidgetsTab {
                    id: widgetsTab
                }

                // 5: History & Help (Stats, Shortcuts Cheatsheet & About)
                SettingsHistoryTab {
                    id: historyTab
                }
            }
        }
    }

    // Interactive resize grip handle at bottom-right corner
    MouseArea {
        id: resizeGrip
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: 24
        height: 24
        cursorShape: Qt.SizeFDiagCursor
        z: 1000
        hoverEnabled: true

        property point dragStart: Qt.point(0, 0)
        property int startW: 0
        property int startH: 0

        onPressed: function(mouse) {
            dragStart = Qt.point(mouse.x, mouse.y);
            startW = root.width;
            startH = root.height;
        }

        onPositionChanged: function(mouse) {
            if (pressed) {
                var dx = mouse.x - dragStart.x;
                var dy = mouse.y - dragStart.y;
                var maxW = (parent && parent.width) ? parent.width - 32 : 1600;
                var maxH = (parent && parent.height) ? parent.height - 32 : 1200;
                var targetW = Math.max(720, Math.min(maxW, startW + dx));
                var targetH = Math.max(500, Math.min(maxH, startH + dy));
                if (settings) {
                    settings.settingsDialogWidth = Math.round(targetW);
                    settings.settingsDialogHeight = Math.round(targetH);
                }
            }
        }

        Kirigami.Icon {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 4
            implicitWidth: 14
            implicitHeight: 14
            source: "qrc:/icons/lucide/arrow-down-right.svg"
            isMask: true
            opacity: resizeGrip.containsMouse || resizeGrip.pressed ? 0.90 : 0.40
            color: resizeGrip.containsMouse || resizeGrip.pressed ? "#d79921" : "#a89984"
        }
    }
}
