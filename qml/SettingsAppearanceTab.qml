import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    property int activeSection: 0
    signal navigateToWallpapers()

    onNavigateToWallpapers: {
        activeSection = 1;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // Top Gruvbox Segmented Navigation Bar
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [
                    { title: "Themes & Effects", icon: "qrc:/icons/lucide/palette.svg" },
                    { title: "Wallpapers Gallery", icon: "qrc:/icons/lucide/image.svg" },
                    { title: "Audio Visualizer", icon: "qrc:/icons/lucide/activity.svg" }
                ]

                delegate: Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 36
                    radius: 6
                    readonly property bool isSelected: root.activeSection === index

                    color: isSelected ? "#504945" : (segHover.hovered ? "#3c3836" : "#282828")
                    border.color: isSelected ? "#d79921" : (segHover.hovered ? "#665c54" : "#504945")
                    border.width: isSelected ? 1.5 : 1

                    HoverHandler { id: segHover }
                    TapHandler { onTapped: root.activeSection = index }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Kirigami.Icon {
                            source: modelData.icon
                            isMask: true
                            implicitWidth: 15
                            implicitHeight: 15
                            color: isSelected ? "#d79921" : (segHover.hovered ? "#ebdbb2" : "#a89984")
                        }

                        Text {
                            text: modelData.title
                            font.pixelSize: 12
                            font.weight: isSelected ? Font.Bold : Font.Medium
                            color: isSelected ? "#ebdbb2" : (segHover.hovered ? "#ebdbb2" : "#a89984")
                        }
                    }
                }
            }
        }

        // Sub-View 0: Themes & Background Effects
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            visible: root.activeSection === 0
            contentWidth: availableWidth
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            rightPadding: (ScrollBar.vertical && ScrollBar.vertical.visible) ? (ScrollBar.vertical.width + 12) : 12
            leftPadding: 6
            topPadding: 2
            bottomPadding: 16

            ColumnLayout {
                width: parent.width
                spacing: 14

                // 1. Interface Transparency & Background Effects Card
                SettingsCard {
                    title: "Interface Transparency & Background Effects"
                    description: "Control glassmorphism blur and backdrop translucency for workspace elements"
                    iconSource: "qrc:/icons/lucide/palette.svg"

                    SettingsSlider {
                        title: "Overlay Opacity"
                        description: "Base opacity for floating widgets and control panels"
                        from: 0.15
                        to: 1.00
                        stepSize: 0.05
                        value: settings.overlayOpacity
                        valueText: Math.round(value * 100) + "%"
                        onMoved: function(v) { settings.overlayOpacity = Math.round(v * 100) / 100; }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: "#504945"
                    }

                    // Two-column layout for Blur and Darkening
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        // Blur Column
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            SettingsToggle {
                                title: "Background Blur"
                                description: "Apply blur behind panels"
                                checked: settings.blurEnabled
                                onToggled: function(c) { settings.blurEnabled = c; }
                            }

                            SettingsSlider {
                                title: "Blur Strength"
                                from: 0.10
                                to: 1.00
                                stepSize: 0.05
                                value: settings.blurStrength
                                valueText: Math.round(value * 100) + "%"
                                enabled: settings.blurEnabled
                                onMoved: function(v) { settings.blurStrength = Math.round(v * 100) / 100; }
                            }
                        }

                        // Darkening Column
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            SettingsToggle {
                                title: "Background Darkening"
                                description: "Dark tint for contrast"
                                checked: settings.darkeningEnabled
                                onToggled: function(c) { settings.darkeningEnabled = c; }
                            }

                            SettingsSlider {
                                title: "Darkening Strength"
                                from: 0.10
                                to: 1.00
                                stepSize: 0.05
                                value: settings.darkeningOpacity
                                valueText: Math.round(value * 100) + "%"
                                enabled: settings.darkeningEnabled
                                onMoved: function(v) { settings.darkeningOpacity = Math.round(v * 100) / 100; }
                            }
                        }
                    }
                }

                // 2. Adaptive Text & Icon Contrast Card
                SettingsCard {
                    title: "Adaptive Text & Icon Contrast"
                    description: "Sample wallpaper color palette to guarantee WCAG-compliant legibility"
                    iconSource: "qrc:/icons/lucide/sparkles.svg"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Repeater {
                            model: [
                                { text: "Automatic", desc: "Adaptive background sampling", value: 0, icon: "qrc:/icons/lucide/sparkles.svg" },
                                { text: "Light Foregrounds", desc: "Crisp light text & icons", value: 1, icon: "qrc:/icons/lucide/palette.svg" },
                                { text: "Dark Foregrounds", desc: "Dark text for bright walls", value: 2, icon: "qrc:/icons/lucide/palette.svg" }
                            ]

                            delegate: Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 50
                                radius: 6
                                readonly property bool isSelected: settings.contrastMode === modelData.value

                                color: isSelected ? "#504945" : (modeHover.hovered ? "#32302f" : "#282828")
                                border.color: isSelected ? "#d79921" : (modeHover.hovered ? "#665c54" : "#504945")
                                border.width: isSelected ? 1.5 : 1

                                HoverHandler { id: modeHover }
                                TapHandler { onTapped: settings.contrastMode = modelData.value }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8

                                    Kirigami.Icon {
                                        source: modelData.icon
                                        isMask: true
                                        implicitWidth: 16
                                        implicitHeight: 16
                                        color: isSelected ? "#d79921" : "#a89984"
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            text: modelData.text
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            color: isSelected ? "#ebdbb2" : "#d5c4a1"
                                        }
                                        Text {
                                            text: modelData.desc
                                            font.pixelSize: 10
                                            color: "#a89984"
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 3. Solid Background Color Card
                SettingsCard {
                    title: "Solid Background Color"
                    description: "Fallback or minimal study surface color when wallpapers are disabled"
                    iconSource: "qrc:/icons/lucide/palette.svg"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            implicitWidth: 32
                            implicitHeight: 32
                            radius: 6
                            color: settings ? settings.solidColor : "#282828"
                            border.color: "#665c54"
                            border.width: 1
                        }

                        Text {
                            text: "Current Color: " + (settings ? settings.solidColor : "#282828")
                            font.pixelSize: 12
                            font.family: "monospace"
                            color: "#ebdbb2"
                            Layout.fillWidth: true
                        }

                        SettingsButton {
                            text: "Select Color..."
                            iconSource: "qrc:/icons/lucide/palette.svg"
                            onClicked: colorDialog.open()
                        }
                    }
                }

                // 4. Typography Card
                SettingsCard {
                    title: "Typography"
                    description: "System font family and base sizing for text elements"
                    iconSource: "qrc:/icons/lucide/pencil.svg"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            text: "Font Family:"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: "#ebdbb2"
                            Layout.preferredWidth: 90
                        }

                        ComboBox {
                            Layout.fillWidth: true
                            model: ["System Default"].concat(settings.availableFontFamilies)
                            currentIndex: {
                                if (!settings.fontFamily || settings.fontFamily === "") return 0;
                                var idx = settings.availableFontFamilies.indexOf(settings.fontFamily);
                                return (idx >= 0) ? (idx + 1) : 0;
                            }
                            focusPolicy: Qt.TabFocus
                            onActivated: {
                                if (index === 0) settings.fontFamily = "";
                                else settings.fontFamily = settings.availableFontFamilies[index - 1];
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            text: "Font Size:"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: "#ebdbb2"
                            Layout.preferredWidth: 90
                        }

                        SpinBox {
                            from: 9
                            to: 20
                            value: settings.fontSize
                            focusPolicy: Qt.TabFocus
                            onValueModified: settings.fontSize = value
                        }

                        SettingsButton {
                            text: "Reset Font"
                            iconSource: "qrc:/icons/lucide/rotate-ccw.svg"
                            onClicked: settings.resetFont()
                        }

                        Item { Layout.fillWidth: true }
                    }
                }

                Item { Layout.preferredHeight: 6 }
            }
        }

        // Sub-View 1: Wallpapers Gallery
        SettingsWallpapersTab {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.activeSection === 1
        }

        // Sub-View 2: Audio Visualizer
        SettingsVisualizerTab {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.activeSection === 2
        }
    }
}
