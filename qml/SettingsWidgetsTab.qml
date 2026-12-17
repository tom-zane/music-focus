import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ScrollView {
    id: root
    clip: true
    contentWidth: availableWidth
    ScrollBar.vertical.policy: ScrollBar.AsNeeded
    rightPadding: (ScrollBar.vertical && ScrollBar.vertical.visible) ? (ScrollBar.vertical.width + 12) : 12
    leftPadding: 6
    topPadding: 4
    bottomPadding: 16

    readonly property bool todoActive: (layoutController.widgetVisibility && layoutController.widgetVisibility["todo"] === true)
    readonly property bool clockActive: (layoutController.widgetVisibility && layoutController.widgetVisibility["clock"] === true)
    readonly property bool pomodoroActive: (layoutController.widgetVisibility && layoutController.widgetVisibility["pomodoro"] === true)

    ColumnLayout {
        width: root.availableWidth
        spacing: 14

        // 1. Prominent Layout Edit Mode Action Card
        SettingsCard {
            title: "Layout Grid & Contextual Widget Inspector"
            description: "Direct on-canvas positioning, resizing, and live properties inspection"
            iconSource: "qrc:/icons/lucide/layout-grid.svg"

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Enter Layout Edit Mode to reposition widgets on the grid, resize boundaries, and inspect live properties without opening settings."
                    font.pixelSize: 12
                    color: "#a89984"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }

                SettingsButton {
                    isPrimary: true
                    text: layoutController.editing ? "Done Editing Layout" : "Edit Layout Grid (E)"
                    iconSource: "qrc:/icons/lucide/layout-grid.svg"
                    onClicked: {
                        settingsDialog.close();
                        layoutController.startEditing();
                    }
                }

                SettingsButton {
                    text: "Reset All to Defaults"
                    iconSource: "qrc:/icons/lucide/rotate-ccw.svg"
                    onClicked: layoutController.resetLayout()
                }
            }
        }

        // 2. Desktop Overlays Catalogue Card
        SettingsCard {
            title: "Desktop Widgets Availability"
            description: "Manage floating study widgets displayed on your workspace canvas"
            iconSource: "qrc:/icons/lucide/layers.svg"

            // --- Study Tasks (Todo) ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Kirigami.Icon {
                    source: "qrc:/icons/lucide/list-todo.svg"
                    isMask: true
                    implicitWidth: 16
                    implicitHeight: 16
                    color: root.todoActive ? "#d79921" : "#a89984"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    RowLayout {
                        spacing: 8
                        Text {
                            text: "Study Tasks (Todo)"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: "#ebdbb2"
                        }

                        Rectangle {
                            implicitWidth: todoBadgeText.implicitWidth + 10
                            implicitHeight: 18
                            radius: 3
                            color: root.todoActive ? "#504945" : "#282828"
                            border.color: root.todoActive ? "#b8bb26" : "#504945"
                            border.width: 1

                            Text {
                                id: todoBadgeText
                                anchors.centerIn: parent
                                text: root.todoActive ? "ACTIVE" : "AVAILABLE"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                color: root.todoActive ? "#b8bb26" : "#a89984"
                            }
                        }

                        Rectangle {
                            implicitWidth: 20
                            implicitHeight: 18
                            radius: 3
                            color: "#282828"
                            border.color: "#504945"
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "T"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#d79921"
                            }
                        }
                    }

                    Text {
                        text: "Checklist for study goals and assignment tracking (Hotkey: T)"
                        font.pixelSize: 11
                        color: "#a89984"
                    }
                }

                SettingsButton {
                    visible: root.todoActive
                    text: "Position"
                    iconSource: "qrc:/icons/lucide/move.svg"
                    onClicked: {
                        settingsDialog.close();
                        layoutController.startEditing();
                        layoutController.selectedWidgetId = "todo";
                    }
                }

                SettingsButton {
                    visible: root.todoActive
                    isDestructive: true
                    text: "Remove"
                    iconSource: "qrc:/icons/lucide/trash-2.svg"
                    onClicked: layoutController.removeWidget("todo")
                }

                SettingsButton {
                    visible: !root.todoActive
                    isPrimary: true
                    text: "Add to Desktop"
                    iconSource: "qrc:/icons/lucide/plus.svg"
                    onClicked: layoutController.addWidget("todo")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            // --- Focus Clock ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Kirigami.Icon {
                    source: "qrc:/icons/lucide/clock.svg"
                    isMask: true
                    implicitWidth: 16
                    implicitHeight: 16
                    color: root.clockActive ? "#d79921" : "#a89984"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    RowLayout {
                        spacing: 8
                        Text {
                            text: "Focus Clock"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: "#ebdbb2"
                        }

                        Rectangle {
                            implicitWidth: clockBadgeText.implicitWidth + 10
                            implicitHeight: 18
                            radius: 3
                            color: root.clockActive ? "#504945" : "#282828"
                            border.color: root.clockActive ? "#b8bb26" : "#504945"
                            border.width: 1

                            Text {
                                id: clockBadgeText
                                anchors.centerIn: parent
                                text: root.clockActive ? "ACTIVE" : "AVAILABLE"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                color: root.clockActive ? "#b8bb26" : "#a89984"
                            }
                        }
                    }

                    Text {
                        text: "Digital clock and date widget with adaptive contrast"
                        font.pixelSize: 11
                        color: "#a89984"
                    }
                }

                SettingsButton {
                    visible: root.clockActive
                    text: "Position"
                    iconSource: "qrc:/icons/lucide/move.svg"
                    onClicked: {
                        settingsDialog.close();
                        layoutController.startEditing();
                        layoutController.selectedWidgetId = "clock";
                    }
                }

                SettingsButton {
                    visible: root.clockActive
                    isDestructive: true
                    text: "Remove"
                    iconSource: "qrc:/icons/lucide/trash-2.svg"
                    onClicked: layoutController.removeWidget("clock")
                }

                SettingsButton {
                    visible: !root.clockActive
                    isPrimary: true
                    text: "Add to Desktop"
                    iconSource: "qrc:/icons/lucide/plus.svg"
                    onClicked: layoutController.addWidget("clock")
                }
            }

            // Clock Quick Options (when active)
            RowLayout {
                visible: root.clockActive
                Layout.fillWidth: true
                spacing: 16

                SettingsToggle {
                    Layout.fillWidth: true
                    title: "24-Hour Format"
                    checked: settings ? settings.clock24Hour : true
                    onToggled: function(c) { if (settings) settings.clock24Hour = c; }
                }

                SettingsToggle {
                    Layout.fillWidth: true
                    title: "Show Date"
                    checked: settings ? settings.clockShowDate : true
                    onToggled: function(c) { if (settings) settings.clockShowDate = c; }
                }

                SettingsToggle {
                    Layout.fillWidth: true
                    title: "Show Seconds"
                    checked: settings ? settings.clockShowSeconds : false
                    onToggled: function(c) { if (settings) settings.clockShowSeconds = c; }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            // --- Pomodoro Timer ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Kirigami.Icon {
                    source: "qrc:/icons/lucide/timer.svg"
                    isMask: true
                    implicitWidth: 16
                    implicitHeight: 16
                    color: root.pomodoroActive ? "#d79921" : "#a89984"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    RowLayout {
                        spacing: 8
                        Text {
                            text: "Pomodoro Timer"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: "#ebdbb2"
                        }

                        Rectangle {
                            implicitWidth: pomoBadgeText.implicitWidth + 10
                            implicitHeight: 18
                            radius: 3
                            color: root.pomodoroActive ? "#504945" : "#282828"
                            border.color: root.pomodoroActive ? "#b8bb26" : "#504945"
                            border.width: 1

                            Text {
                                id: pomoBadgeText
                                anchors.centerIn: parent
                                text: root.pomodoroActive ? "ACTIVE" : "AVAILABLE"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                color: root.pomodoroActive ? "#b8bb26" : "#a89984"
                            }
                        }

                        Rectangle {
                            implicitWidth: 20
                            implicitHeight: 18
                            radius: 3
                            color: "#282828"
                            border.color: "#504945"
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "P"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#d79921"
                            }
                        }
                    }

                    Text {
                        text: "Floating interval timer with focus and break tracking (Hotkey: P)"
                        font.pixelSize: 11
                        color: "#a89984"
                    }
                }

                SettingsButton {
                    visible: root.pomodoroActive
                    text: "Position"
                    iconSource: "qrc:/icons/lucide/move.svg"
                    onClicked: {
                        settingsDialog.close();
                        layoutController.startEditing();
                        layoutController.selectedWidgetId = "pomodoro";
                    }
                }

                SettingsButton {
                    visible: root.pomodoroActive
                    isDestructive: true
                    text: "Remove"
                    iconSource: "qrc:/icons/lucide/trash-2.svg"
                    onClicked: layoutController.removeWidget("pomodoro")
                }

                SettingsButton {
                    visible: !root.pomodoroActive
                    isPrimary: true
                    text: "Add to Desktop"
                    iconSource: "qrc:/icons/lucide/plus.svg"
                    onClicked: layoutController.addWidget("pomodoro")
                }
            }
        }

        // 3. Mandatory Core Widgets
        SettingsCard {
            title: "Core Music Widgets"
            description: "Essential player overlays permanently anchored to your workspace"
            iconSource: "qrc:/icons/lucide/disc.svg"

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Playback controls summary
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 6
                    color: "#282828"
                    border.color: "#504945"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Kirigami.Icon {
                            source: "qrc:/icons/lucide/music.svg"
                            isMask: true
                            implicitWidth: 16
                            implicitHeight: 16
                            color: "#d79921"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: "Playback Strip"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: "#ebdbb2"
                            }
                            Text {
                                text: "Controls timeline, volume, play/pause (Mandatory)"
                                font.pixelSize: 10
                                color: "#a89984"
                            }
                        }
                    }
                }

                // Tracks list summary
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 6
                    color: "#282828"
                    border.color: "#504945"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Kirigami.Icon {
                            source: "qrc:/icons/lucide/list-music.svg"
                            isMask: true
                            implicitWidth: 16
                            implicitHeight: 16
                            color: "#d79921"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: "Tracks Playlist"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: "#ebdbb2"
                            }
                            Text {
                                text: "Collapsible library track browser (Mandatory)"
                                font.pixelSize: 10
                                color: "#a89984"
                            }
                        }
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 6 }
    }
}
