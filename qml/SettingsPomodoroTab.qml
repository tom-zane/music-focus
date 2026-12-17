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

    property int editIndex: -1

    ColumnLayout {
        width: root.availableWidth
        spacing: 14

        // 1. Durations & Interval Presets Card
        SettingsCard {
            title: "Focus & Break Intervals"
            description: "Default session countdown lengths and established study interval presets"
            iconSource: "qrc:/icons/lucide/timer.svg"

            // Two-column layout for Focus and Break duration sliders
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                SettingsSlider {
                    Layout.fillWidth: true
                    title: "Focus Duration"
                    description: "Target study interval"
                    from: 5
                    to: 120
                    stepSize: 5
                    value: settings ? settings.pomodoroFocusDuration : 25
                    valueText: Math.round(value) + " min"
                    onMoved: function(v) {
                        if (settings) settings.pomodoroFocusDuration = Math.round(v);
                    }
                }

                SettingsSlider {
                    Layout.fillWidth: true
                    title: "Break Duration"
                    description: "Rest interval length"
                    from: 1
                    to: 30
                    stepSize: 1
                    value: settings ? settings.pomodoroBreakDuration : 5
                    valueText: Math.round(value) + " min"
                    onMoved: function(v) {
                        if (settings) settings.pomodoroBreakDuration = Math.round(v);
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            Text {
                text: "Interval Presets"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: "#ebdbb2"
            }

            // Presets Cards Grid
            GridLayout {
                Layout.fillWidth: true
                columns: Math.max(1, Math.min(3, Math.floor(root.availableWidth / 220)))
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: pomodoroManager ? pomodoroManager.presets : []

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 52
                        radius: 6
                        readonly property bool isSelected: pomodoroManager && pomodoroManager.activePresetIndex === index

                        color: isSelected ? "#504945" : (presetHover.hovered ? "#32302f" : "#282828")
                        border.color: isSelected ? "#d79921" : "#504945"
                        border.width: isSelected ? 1.5 : 1

                        HoverHandler { id: presetHover }
                        TapHandler {
                            onTapped: {
                                if (pomodoroManager) pomodoroManager.selectPreset(index);
                            }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Kirigami.Icon {
                                source: isSelected ? "qrc:/icons/lucide/check.svg" : "qrc:/icons/lucide/timer.svg"
                                isMask: true
                                implicitWidth: 16
                                implicitHeight: 16
                                color: isSelected ? "#d79921" : "#a89984"
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: modelData.name
                                    font.pixelSize: 12
                                    font.weight: isSelected ? Font.Bold : Font.Medium
                                    color: isSelected ? "#ebdbb2" : "#d5c4a1"
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: modelData.focusDurationMinutes + "m focus / " + modelData.breakDurationMinutes + "m break"
                                    font.pixelSize: 10
                                    color: "#a89984"
                                }
                            }
                        }
                    }
                }
            }

            // Add Custom Preset Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                SettingsButton {
                    text: customPresetBox.visible ? "Cancel Custom Preset" : "Add Custom Preset..."
                    iconSource: customPresetBox.visible ? "qrc:/icons/lucide/x.svg" : "qrc:/icons/lucide/plus.svg"
                    onClicked: {
                        customPresetBox.visible = !customPresetBox.visible;
                    }
                }

                SettingsButton {
                    text: "Restore Defaults"
                    iconSource: "qrc:/icons/lucide/rotate-ccw.svg"
                    onClicked: {
                        if (pomodoroManager) pomodoroManager.restoreDefaultPresets();
                    }
                }

                Item { Layout.fillWidth: true }
            }

            // Expandable Custom Preset Form
            Rectangle {
                id: customPresetBox
                visible: false
                Layout.fillWidth: true
                implicitHeight: customPresetCol.implicitHeight + 16
                radius: 6
                color: "#282828"
                border.color: "#504945"
                border.width: 1

                ColumnLayout {
                    id: customPresetCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        TextField {
                            id: presetNameInput
                            Layout.fillWidth: true
                            placeholderText: "Preset Name (e.g. Deep Work 90)"
                            font.pixelSize: 11
                            color: "#ebdbb2"
                            background: Rectangle {
                                radius: 4
                                color: "#3c3836"
                                border.color: presetNameInput.activeFocus ? "#d79921" : "#504945"
                                border.width: 1
                            }
                        }

                        SpinBox {
                            id: customFocusSpin
                            from: 5
                            to: 180
                            value: 45
                        }

                        SpinBox {
                            id: customBreakSpin
                            from: 1
                            to: 60
                            value: 10
                        }

                        SettingsButton {
                            isPrimary: true
                            text: "Save"
                            iconSource: "qrc:/icons/lucide/check.svg"
                            onClicked: {
                                var name = presetNameInput.text.trim();
                                if (name.length > 0 && pomodoroManager) {
                                    pomodoroManager.addCustomPreset(name, customFocusSpin.value, customBreakSpin.value);
                                    presetNameInput.text = "";
                                    customPresetBox.visible = false;
                                }
                            }
                        }
                    }
                }
            }
        }

        // 2. Session Transitions & Automation
        SettingsCard {
            title: "Session Transitions"
            description: "Automatic progression between focus sessions and scheduled breaks"
            iconSource: "qrc:/icons/lucide/repeat.svg"

            SettingsToggle {
                title: "Auto-Start Breaks"
                description: "Immediately start break countdown when a focus session finishes"
                checked: settings ? settings.pomodoroAutoStartBreaks : false
                onToggled: function(c) {
                    if (settings) settings.pomodoroAutoStartBreaks = c;
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            SettingsToggle {
                title: "Auto-Start Next Focus"
                description: "Immediately start next focus interval when a break countdown finishes"
                checked: settings ? settings.pomodoroAutoStartFocus : false
                onToggled: function(c) {
                    if (settings) settings.pomodoroAutoStartFocus = c;
                }
            }
        }

        // 3. Completion Sounds & Notifications
        SettingsCard {
            title: "Completion Sound Alerts"
            description: "Audible notification played upon completing an interval"
            iconSource: "qrc:/icons/lucide/volume-2.svg"

            SettingsToggle {
                title: "Enable Completion Sound"
                description: "Play an audible notification when countdown reaches zero"
                checked: settings ? settings.pomodoroSoundEnabled : true
                onToggled: function(c) {
                    if (settings) settings.pomodoroSoundEnabled = c;
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                enabled: settings ? settings.pomodoroSoundEnabled : true

                Text {
                    text: "Sound Style:"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: "#ebdbb2"
                    Layout.preferredWidth: 90
                }

                ComboBox {
                    id: soundStyleCombo
                    Layout.fillWidth: true
                    model: ["Three Beeps (Default)", "Gentle Chime", "Digital Pulse", "Soft Bell"]
                    currentIndex: settings ? settings.pomodoroSoundStyle : 0
                    focusPolicy: Qt.TabFocus
                    onActivated: function(index) {
                        if (settings) settings.pomodoroSoundStyle = index;
                    }
                }

                SettingsButton {
                    text: "Preview"
                    iconSource: "qrc:/icons/lucide/volume-2.svg"
                    onClicked: {
                        if (pomodoroManager) {
                            pomodoroManager.previewSound(
                                soundStyleCombo.currentIndex,
                                settings ? settings.pomodoroSoundVolume : 0.8
                            );
                        }
                    }
                }
            }

            SettingsSlider {
                title: "Alert Volume"
                description: "Loudness level of timer notification chimes"
                from: 0.00
                to: 1.00
                stepSize: 0.05
                value: settings ? settings.pomodoroSoundVolume : 0.80
                valueText: Math.round(value * 100) + "%"
                enabled: settings ? settings.pomodoroSoundEnabled : true
                onMoved: function(v) {
                    if (settings) settings.pomodoroSoundVolume = Math.round(v * 100) / 100;
                }
            }
        }

        // 4. Desktop Widget Inspector Callout
        SettingsCard {
            title: "Live Widget Appearance & Breathing"
            description: "Widget appearance is configured directly on the desktop canvas"
            iconSource: "qrc:/icons/lucide/layout-grid.svg"

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Configure translucent opacity, minimal overlay mode, and breathing glow directly on the canvas in Layout Edit Mode."
                    font.pixelSize: 12
                    color: "#a89984"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }

                SettingsButton {
                    isPrimary: true
                    text: "Open in Layout Editor (E)"
                    iconSource: "qrc:/icons/lucide/layout-grid.svg"
                    onClicked: {
                        settingsDialog.close();
                        layoutController.startEditing();
                        layoutController.selectedWidgetId = "pomodoro";
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 6 }
    }
}
