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

        // 1. Music Library Directory
        SettingsCard {
            title: "Music Library"
            description: "Directory containing your local audio files and collections"
            iconSource: "qrc:/icons/lucide/folder-open.svg"

            // Directory Path Bar & Browse
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 38
                radius: 6
                color: "#282828"
                border.color: "#504945"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    spacing: 8

                    Kirigami.Icon {
                        source: "qrc:/icons/lucide/folder-open.svg"
                        isMask: true
                        implicitWidth: 16
                        implicitHeight: 16
                        color: settings.hasValidDirectory ? "#d79921" : "#fb4934"
                    }

                    Text {
                        Layout.fillWidth: true
                        text: settings.musicDirectory ? settings.musicDirectory : "No folder selected"
                        font.pixelSize: 12
                        font.family: "monospace"
                        color: settings.musicDirectory ? "#ebdbb2" : "#7c6f64"
                        elide: Text.ElideMiddle
                    }

                    SettingsButton {
                        text: "Browse..."
                        iconSource: "qrc:/icons/lucide/folder-open.svg"
                        Layout.alignment: Qt.AlignVCenter
                        onClicked: appController.promptForMusicDirectory()
                    }
                }
            }

            // Rescan Actions & Track Count
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                SettingsButton {
                    text: "Rescan Library"
                    iconSource: "qrc:/icons/lucide/rotate-cw.svg"
                    onClicked: appController.rescanLibrary()
                }

                SettingsButton {
                    text: "Rescan Wallpapers"
                    iconSource: "qrc:/icons/lucide/rotate-cw.svg"
                    onClicked: appController.rescanWallpapers()
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: trackCountBadge.implicitWidth + 14
                    implicitHeight: 24
                    radius: 4
                    color: "#504945"
                    border.color: "#665c54"
                    border.width: 1

                    Text {
                        id: trackCountBadge
                        anchors.centerIn: parent
                        text: (trackModel ? trackModel.count : 0) + " tracks loaded"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.family: "monospace"
                        color: "#ebdbb2"
                    }
                }
            }

            SettingsInfoBox {
                text: "Audio files (MP3, FLAC, OGG, WAV, M4A) in this folder and its subfolders are scanned automatically."
                iconSource: "qrc:/icons/lucide/info.svg"
            }
        }

        // 2. Audio & Volume Settings
        SettingsCard {
            title: "Audio & Output Volume"
            description: "Default playback loudness and hardware control options"
            iconSource: "qrc:/icons/actions/audio-volume-high.svg"

            SettingsSlider {
                title: "Output Volume"
                description: "Master playback volume level"
                from: 0.00
                to: 1.00
                stepSize: 0.02
                value: (audioPlayer && audioPlayer.volume !== undefined) ? audioPlayer.volume : 0.80
                valueText: Math.round(value * 100) + "%"
                onMoved: function(v) {
                    if (audioPlayer) audioPlayer.volume = Math.round(v * 100) / 100;
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                // Up / Down keys indicator
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 6
                    color: "#282828"
                    border.color: "#504945"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Rectangle {
                            implicitWidth: 38
                            implicitHeight: 22
                            radius: 4
                            color: "#504945"
                            Text {
                                anchors.centerIn: parent
                                text: "↑ / ↓"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#d79921"
                            }
                        }

                        Text {
                            text: "Adjust volume ±5%"
                            font.pixelSize: 11
                            color: "#ebdbb2"
                            Layout.fillWidth: true
                        }
                    }
                }

                // Mute key indicator
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 6
                    color: "#282828"
                    border.color: "#504945"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Rectangle {
                            implicitWidth: 24
                            implicitHeight: 22
                            radius: 4
                            color: "#504945"
                            Text {
                                anchors.centerIn: parent
                                text: "M"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#d79921"
                            }
                        }

                        Text {
                            text: "Toggle mute"
                            font.pixelSize: 11
                            color: "#ebdbb2"
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }

        // 3. Playlist & Sequence Modes
        SettingsCard {
            title: "Playlist & Sequence"
            description: "Playback progression and track ordering behavior"
            iconSource: "qrc:/icons/lucide/list-music.svg"

            SettingsToggle {
                title: "Shuffle Playback"
                description: "Randomize track playback without consecutive repeats"
                checked: playlistManager ? playlistManager.shuffle : false
                onToggled: {
                    if (playlistManager) playlistManager.toggleShuffle();
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: "Repeat Mode"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: "#ebdbb2"
                    }
                    Text {
                        text: "Cycle track repeat: Off, Repeat All, or Repeat Single Track (Hotkey: R)"
                        font.pixelSize: 11
                        color: "#a89984"
                    }
                }

                SettingsButton {
                    text: {
                        if (!playlistManager) return "Off";
                        var m = playlistManager.repeatMode;
                        if (m === 1) return "Repeat All";
                        if (m === 2) return "Repeat One";
                        return "Off";
                    }
                    iconSource: "qrc:/icons/lucide/repeat.svg"
                    onClicked: {
                        if (playlistManager) playlistManager.cycleRepeatMode();
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 6 }
    }
}
