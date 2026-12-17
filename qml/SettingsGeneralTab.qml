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

    ColumnLayout {
        width: root.availableWidth
        spacing: 14

        // 1. Startup & Session Preferences
        SettingsCard {
            title: "Startup & Session Restoration"
            description: "Application behavior upon launching Music Focus"
            iconSource: "qrc:/icons/lucide/power.svg"

            SettingsToggle {
                title: "Auto-play on startup"
                description: "Begin music playback immediately upon application launch"
                checked: settings.autoPlay
                onToggled: function(c) { settings.autoPlay = c; }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            SettingsToggle {
                title: "Remember last played track"
                description: "Preserve and restore your playlist position across sessions"
                checked: settings.rememberLastTrack
                onToggled: function(c) { settings.rememberLastTrack = c; }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            SettingsToggle {
                title: "Resume exact playback position"
                description: "Resume from the exact second audio was last paused"
                checked: settings.resumePlaybackPosition
                enabled: settings.rememberLastTrack
                onToggled: function(c) { settings.resumePlaybackPosition = c; }
            }
        }

        // 2. Automatic Inactivity Dimming
        SettingsCard {
            title: "Inactivity Auto-Dimming"
            description: "Fade or hide interface controls while studying to minimize distraction"
            iconSource: "qrc:/icons/lucide/eye.svg"

            SettingsToggle {
                title: "Enable Inactivity Timer"
                description: "Dim interface when mouse and keyboard are idle"
                checked: settings.inactivityEnabled
                onToggled: function(c) { settings.inactivityEnabled = c; }
            }

            // Mode Selector: Fade vs Hide
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                enabled: settings.inactivityEnabled
                opacity: settings.inactivityEnabled ? 1.0 : 0.45

                // Fade Segment
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 6
                    color: settings.inactivityMode === 0 ? "#504945" : (fadeHover.hovered ? "#32302f" : "#282828")
                    border.color: settings.inactivityMode === 0 ? "#d79921" : "#504945"
                    border.width: settings.inactivityMode === 0 ? 1.5 : 1

                    HoverHandler { id: fadeHover }
                    TapHandler { onTapped: settings.inactivityMode = 0 }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Kirigami.Icon {
                            source: "qrc:/icons/lucide/eye.svg"
                            isMask: true
                            implicitWidth: 16
                            implicitHeight: 16
                            color: settings.inactivityMode === 0 ? "#d79921" : "#a89984"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Fade"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: settings.inactivityMode === 0 ? "#ebdbb2" : "#a89984"
                            }
                            Text {
                                text: "Controls fade to translucent opacity"
                                font.pixelSize: 10
                                color: "#928374"
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                // Hide Segment
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 6
                    color: settings.inactivityMode === 1 ? "#504945" : (hideHover.hovered ? "#32302f" : "#282828")
                    border.color: settings.inactivityMode === 1 ? "#d79921" : "#504945"
                    border.width: settings.inactivityMode === 1 ? 1.5 : 1

                    HoverHandler { id: hideHover }
                    TapHandler { onTapped: settings.inactivityMode = 1 }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Kirigami.Icon {
                            source: "qrc:/icons/lucide/eye-off.svg"
                            isMask: true
                            implicitWidth: 16
                            implicitHeight: 16
                            color: settings.inactivityMode === 1 ? "#d79921" : "#a89984"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Hide"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: settings.inactivityMode === 1 ? "#ebdbb2" : "#a89984"
                            }
                            Text {
                                text: "Controls become fully hidden (0%)"
                                font.pixelSize: 10
                                color: "#928374"
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            // Compact two-column sliders layout for timeout and opacity
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                enabled: settings.inactivityEnabled

                SettingsSlider {
                    Layout.fillWidth: true
                    title: "Inactivity Timeout"
                    description: "Idle time before dimming starts"
                    from: 2
                    to: 30
                    stepSize: 1
                    value: settings.inactivityTimeoutSeconds
                    valueText: Math.round(value) + "s"
                    onMoved: function(v) { settings.inactivityTimeoutSeconds = Math.round(v); }
                }

                SettingsSlider {
                    Layout.fillWidth: true
                    visible: settings.inactivityMode === 0
                    title: "Target Opacity"
                    description: "Translucent opacity while idle"
                    from: 0.05
                    to: 0.50
                    stepSize: 0.05
                    value: settings.inactivityFadeOpacity
                    valueText: Math.round(value * 100) + "%"
                    onMoved: function(v) { settings.inactivityFadeOpacity = Math.round(v * 100) / 100; }
                }
            }
        }

        // 3. First-Launch Setup Wizard
        SettingsCard {
            title: "Setup & Onboarding"
            description: "Re-run the initial configuration assistant"
            iconSource: "qrc:/icons/lucide/sparkles.svg"

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Re-configure your default music folder, wallpaper directory, and preferences."
                    font.pixelSize: 12
                    color: "#a89984"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }

                SettingsButton {
                    text: "Re-run Setup Wizard"
                    iconSource: "qrc:/icons/lucide/rotate-cw.svg"
                    onClicked: {
                        settingsDialog.close();
                        appController.resetInitialSetup();
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 6 }
    }
}
