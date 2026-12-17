import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    readonly property string selId: layoutController.selectedWidgetId
    readonly property bool hasSelection: layoutController.editing && selId !== ""
    readonly property bool isEditing: layoutController.editing

    visible: isEditing && hasSelection

    property real panelWidth: Math.min(320, Math.max(260, root.width - 32))
    property real panelMaxHeight: Math.min(480, Math.max(240, root.height - 60))

    property real panelX: -1
    property real panelY: -1

    function clampPosition() {
        var maxX = Math.max(16, root.width - panelWidth - 16);
        var maxY = Math.max(48, root.height - panelCard.height - 16);
        if (panelX < 0) {
            panelX = Math.max(16, root.width - panelWidth - 24);
        } else {
            panelX = Math.max(16, Math.min(maxX, panelX));
        }
        if (panelY < 0) {
            panelY = 64;
        } else {
            panelY = Math.max(48, Math.min(maxY, panelY));
        }
    }

    onWidthChanged: clampPosition()
    onHeightChanged: clampPosition()
    Component.onCompleted: clampPosition()
    onHasSelectionChanged: {
        if (hasSelection) {
            clampPosition();
        }
    }

    // Floating translucent properties panel
    Rectangle {
        id: panelCard
        x: root.panelX
        y: root.panelY
        width: root.panelWidth
        height: Math.min(root.panelMaxHeight, headerCol.implicitHeight + scrollContentCol.implicitHeight + 20)
        radius: 12

        color: Qt.rgba(0.12, 0.13, 0.18, 0.88)
        border.color: Qt.rgba(1, 1, 1, 0.14)
        border.width: 1
        clip: true

        Behavior on border.color { ColorAnimation { duration: 150 } }

        FrostedBackground {
            targetItem: panelCard
            radius: panelCard.radius
        }

        // Catch clicks within the floating panel so they do not accidentally move or deselect widgets underneath
        MouseArea {
            anchors.fill: parent
            z: -1
            acceptedButtons: Qt.AllButtons
            onClicked: {}
        }

        onXChanged: {
            if (dragHandleArea.drag.active) {
                root.panelX = x;
            }
        }
        onYChanged: {
            if (dragHandleArea.drag.active) {
                root.panelY = y;
            }
        }

        // =====================================================================
        // FIXED PANEL HEADER WITH DRAG HANDLE
        // =====================================================================
        ColumnLayout {
            id: headerCol
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0
            z: 10

            // Identifiable Drag Handle Bar
            Item {
                Layout.fillWidth: true
                implicitHeight: 18

                Rectangle {
                    anchors.centerIn: parent
                    width: 36
                    height: 4
                    radius: 2
                    color: dragHandleArea.containsMouse ? "#89b4fa" : Qt.rgba(1, 1, 1, 0.25)
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                MouseArea {
                    id: dragHandleArea
                    anchors.fill: parent
                    cursorShape: Qt.SizeAllCursor
                    drag.target: panelCard
                    drag.minimumX: 16
                    drag.maximumX: Math.max(16, root.width - panelCard.width - 16)
                    drag.minimumY: 48
                    drag.maximumY: Math.max(48, root.height - panelCard.height - 16)
                    onPositionChanged: {
                        if (drag.active) {
                            root.panelX = panelCard.x;
                            root.panelY = panelCard.y;
                        }
                    }
                }
            }

            // Fixed Header Row: Icon, Title, Dimensions Badge, Close Button
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                Layout.bottomMargin: 8
                spacing: 8

                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 26
                    radius: 6
                    color: Qt.rgba(0.54, 0.71, 0.98, 0.16)
                    border.color: "#89b4fa"
                    border.width: 1

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: layoutController.widgetIcon(root.selId)
                        isMask: true
                        implicitWidth: 15
                        implicitHeight: 15
                        color: "#89b4fa"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: layoutController.widgetName(root.selId)
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        color: "#ffffff"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        spacing: 6
                        Rectangle {
                            implicitWidth: dimText.implicitWidth + 6
                            implicitHeight: 15
                            radius: 3
                            color: Qt.rgba(0.54, 0.71, 0.98, 0.20)

                            Text {
                                id: dimText
                                anchors.centerIn: parent
                                text: layoutController.widgetWidth(root.selId) + " × " + layoutController.widgetHeight(root.selId)
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#89b4fa"
                            }
                        }

                        Text {
                            text: "@ (" + layoutController.widgetX(root.selId) + ", " + layoutController.widgetY(root.selId) + ")"
                            font.pixelSize: 9
                            font.family: "monospace"
                            color: "#9399b2"
                        }
                    }
                }

                // Close / Deselect Button
                ToolButton {
                    id: closeBtn
                    implicitWidth: 24
                    implicitHeight: 24
                    ToolTip.text: "Deselect widget"
                    ToolTip.visible: hovered

                    background: Rectangle {
                        radius: 12
                        color: closeBtn.hovered ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.06)
                        border.color: closeBtn.hovered ? Qt.rgba(1, 1, 1, 0.3) : Qt.rgba(1, 1, 1, 0.1)
                        border.width: 1
                    }

                    contentItem: Kirigami.Icon {
                        source: "qrc:/icons/lucide/x.svg"
                        isMask: true
                        implicitWidth: 12
                        implicitHeight: 12
                        color: closeBtn.hovered ? "#ffffff" : "#a6adc8"
                    }

                    onClicked: {
                        layoutController.selectedWidgetId = "";
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Qt.rgba(1, 1, 1, 0.08)
            }
        }

        // =====================================================================
        // SCROLLABLE CONTENT AREA
        // =====================================================================
        ScrollView {
            id: scrollArea
            anchors.top: headerCol.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            clip: true
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            contentWidth: availableWidth

            ColumnLayout {
                id: scrollContentCol
                x: 10
                width: Math.max(0, scrollArea.availableWidth - 20)
                spacing: 8

                // -------------------------------------------------------------
                // 1. DESKTOP GRID GEOMETRY (Width, Height, Reset)
                // -------------------------------------------------------------
                SettingsCard {
                    title: "Desktop Grid Geometry"
                    iconSource: "qrc:/icons/lucide/scaling.svg"

                    // Width Adjuster
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Grid Width"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: "#cdd6f4"
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: layoutController.widgetWidth(root.selId) + " cols"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#89b4fa"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Button {
                                text: "-"
                                font.bold: true
                                implicitWidth: 28
                                implicitHeight: 26
                                onClicked: {
                                    var curW = layoutController.widgetWidth(root.selId);
                                    var curH = layoutController.widgetHeight(root.selId);
                                    layoutController.resizeWidget(root.selId, curW - 1, curH);
                                }
                            }

                            Slider {
                                id: wSlider
                                Layout.fillWidth: true
                                implicitHeight: 22
                                from: layoutController.widgetMinWidth(root.selId)
                                to: layoutController.widgetMaxWidth(root.selId)
                                stepSize: 1
                                value: layoutController.widgetWidth(root.selId)

                                Binding on value {
                                    when: !wSlider.pressed
                                    value: layoutController.widgetWidth(root.selId)
                                }

                                onMoved: {
                                    var curH = layoutController.widgetHeight(root.selId);
                                    layoutController.resizeWidget(root.selId, Math.round(wSlider.value), curH);
                                }
                            }

                            Button {
                                text: "+"
                                font.bold: true
                                implicitWidth: 28
                                implicitHeight: 26
                                onClicked: {
                                    var curW = layoutController.widgetWidth(root.selId);
                                    var curH = layoutController.widgetHeight(root.selId);
                                    layoutController.resizeWidget(root.selId, curW + 1, curH);
                                }
                            }
                        }
                    }

                    // Height Adjuster
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Grid Height"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: "#cdd6f4"
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: layoutController.widgetHeight(root.selId) + " rows"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#89b4fa"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Button {
                                text: "-"
                                font.bold: true
                                implicitWidth: 28
                                implicitHeight: 26
                                onClicked: {
                                    var curW = layoutController.widgetWidth(root.selId);
                                    var curH = layoutController.widgetHeight(root.selId);
                                    layoutController.resizeWidget(root.selId, curW, curH - 1);
                                }
                            }

                            Slider {
                                id: hSlider
                                Layout.fillWidth: true
                                implicitHeight: 22
                                from: layoutController.widgetMinHeight(root.selId)
                                to: layoutController.widgetMaxHeight(root.selId)
                                stepSize: 1
                                value: layoutController.widgetHeight(root.selId)

                                Binding on value {
                                    when: !hSlider.pressed
                                    value: layoutController.widgetHeight(root.selId)
                                }

                                onMoved: {
                                    var curW = layoutController.widgetWidth(root.selId);
                                    layoutController.resizeWidget(root.selId, curW, Math.round(hSlider.value));
                                }
                            }

                            Button {
                                text: "+"
                                font.bold: true
                                implicitWidth: 28
                                implicitHeight: 26
                                onClicked: {
                                    var curW = layoutController.widgetWidth(root.selId);
                                    var curH = layoutController.widgetHeight(root.selId);
                                    layoutController.resizeWidget(root.selId, curW, curH + 1);
                                }
                            }
                        }
                    }

                    // Reset to default dimensions button
                    SettingsButton {
                        text: "Reset Dimensions to Default"
                        iconSource: "qrc:/icons/lucide/rotate-ccw.svg"
                        Layout.fillWidth: true
                        onClicked: {
                            layoutController.resetWidgetDimensions(root.selId);
                        }
                    }
                }

                // -------------------------------------------------------------
                // 2. CONTEXTUAL: POMODORO TIMER
                // -------------------------------------------------------------
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.selId === "pomodoro"

                    SettingsCard {
                        title: "Appearance & Breathing"
                        iconSource: "qrc:/icons/lucide/timer.svg"

                        SettingsSlider {
                            title: "Widget Opacity"
                            from: 0.10
                            to: 1.00
                            stepSize: 0.05
                            value: (settings && settings.pomodoroOpacity !== undefined) ? settings.pomodoroOpacity : 1.0
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (settings) settings.pomodoroOpacity = Math.round(v * 100) / 100;
                            }
                        }

                        SettingsToggle {
                            title: "Minimal Overlay Mode"
                            description: "Transparent background & subtle timer digits"
                            checked: (settings && settings.pomodoroMinimalOverlay) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.pomodoroMinimalOverlay = c;
                            }
                        }

                        SettingsToggle {
                            title: "Breathing Glow"
                            description: "Pulse animation during active focus sessions"
                            checked: (settings && settings.pomodoroBreathingEnabled) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.pomodoroBreathingEnabled = c;
                            }
                        }

                        SettingsSlider {
                            visible: settings && settings.pomodoroBreathingEnabled
                            title: "Breathing Speed"
                            from: 0.50
                            to: 2.50
                            stepSize: 0.10
                            value: (settings && settings.pomodoroBreathingSpeed) ? settings.pomodoroBreathingSpeed : 1.0
                            valueText: value.toFixed(1) + "x"
                            onMoved: function(v) {
                                if (settings) settings.pomodoroBreathingSpeed = Math.round(v * 10) / 10;
                            }
                        }

                        SettingsSlider {
                            visible: settings && settings.pomodoroBreathingEnabled
                            title: "Breathing Intensity"
                            from: 0.20
                            to: 1.00
                            stepSize: 0.05
                            value: (settings && settings.pomodoroBreathingIntensity) ? settings.pomodoroBreathingIntensity : 0.70
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (settings) settings.pomodoroBreathingIntensity = Math.round(v * 100) / 100;
                            }
                        }
                    }

                    SettingsCard {
                        title: "Session Presets & Timing"
                        iconSource: "qrc:/icons/lucide/clock.svg"

                        Text {
                            text: "Active Interval Preset"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: "#cdd6f4"
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: pomodoroManager ? pomodoroManager.presets : []

                                Rectangle {
                                    implicitWidth: chipRow.implicitWidth + 16
                                    implicitHeight: 26
                                    radius: 13
                                    readonly property bool isSelected: pomodoroManager && pomodoroManager.activePresetIndex === index

                                    color: isSelected ? "#89b4fa" : (chipHover.hovered ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.05))
                                    border.color: isSelected ? "#89b4fa" : Qt.rgba(1, 1, 1, 0.15)
                                    border.width: 1

                                    HoverHandler { id: chipHover }
                                    TapHandler {
                                        onTapped: {
                                            if (pomodoroManager) {
                                                pomodoroManager.selectPreset(index);
                                            }
                                        }
                                    }

                                    RowLayout {
                                        id: chipRow
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Text {
                                            text: modelData.name + " (" + modelData.focusDurationMinutes + "m)"
                                            font.pixelSize: 10
                                            font.weight: isSelected ? Font.Bold : Font.Normal
                                            color: isSelected ? "#11111b" : "#cdd6f4"
                                        }
                                    }
                                }
                            }
                        }

                        SettingsToggle {
                            title: "Auto-Start Breaks"
                            description: "Begin break immediately when focus phase finishes"
                            checked: (settings && settings.pomodoroAutoStartBreaks) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.pomodoroAutoStartBreaks = c;
                            }
                        }
                    }
                }

                // -------------------------------------------------------------
                // 2. CONTEXTUAL: FOCUS CLOCK
                // -------------------------------------------------------------
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.selId === "clock"

                    SettingsCard {
                        title: "Clock Options"
                        iconSource: "qrc:/icons/lucide/clock.svg"

                        SettingsToggle {
                            title: "Show Seconds"
                            description: "Display seconds counter alongside hours & minutes"
                            checked: (settings && settings.clockShowSeconds) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.clockShowSeconds = c;
                            }
                        }

                        SettingsToggle {
                            title: "Show Date"
                            description: "Display day and date subtitle beneath the clock"
                            checked: (settings && settings.clockShowDate) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.clockShowDate = c;
                            }
                        }

                        SettingsToggle {
                            title: "24-Hour Time Format"
                            description: "Toggle between 24-hour and 12-hour AM/PM format"
                            checked: (settings && settings.clock24Hour) ? true : false
                            onToggled: function(c) {
                                if (settings) settings.clock24Hour = c;
                            }
                        }
                    }
                }

                // -------------------------------------------------------------
                // 2. CONTEXTUAL: STUDY TASKS (TODO)
                // -------------------------------------------------------------
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.selId === "todo"

                    SettingsCard {
                        title: "Tasks Display & Scaling"
                        iconSource: "qrc:/icons/lucide/list-todo.svg"

                        SettingsSlider {
                            title: "Task Item & Text Scale"
                            description: "Adjust content scale factor inside widget bounds"
                            from: 0.70
                            to: 1.50
                            stepSize: 0.05
                            value: (settings && settings.todoScale) ? settings.todoScale : 1.20
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (settings) settings.todoScale = Math.round(v * 100) / 100;
                            }
                        }
                    }

                    SettingsCard {
                        title: "Tasks Management"
                        iconSource: "qrc:/icons/lucide/check.svg"

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                text: "Total: " + (todoManager ? todoManager.count : 0) + " items (" + (todoManager ? todoManager.activeCount : 0) + " pending)"
                                font.pixelSize: 11
                                color: "#a6adc8"
                                Layout.fillWidth: true
                            }
                        }

                        SettingsButton {
                            text: "Clear Completed Tasks"
                            isDestructive: true
                            iconSource: "qrc:/icons/lucide/trash-2.svg"
                            Layout.fillWidth: true
                            onClicked: {
                                if (todoManager) todoManager.clearCompleted();
                            }
                        }
                    }
                }

                // -------------------------------------------------------------
                // 2. CONTEXTUAL: PLAYBACK CONTROLS
                // -------------------------------------------------------------
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.selId === "playback"

                    SettingsCard {
                        title: "Audio & Controls"
                        iconSource: "qrc:/icons/lucide/music.svg"

                        SettingsSlider {
                            title: "Controls Scale"
                            description: "Adjust scale factor of playback buttons and timeline"
                            from: 0.70
                            to: 1.50
                            stepSize: 0.05
                            value: (settings && settings.playbackScale) ? settings.playbackScale : 1.0
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (settings) settings.playbackScale = Math.round(v * 100) / 100;
                            }
                        }

                        SettingsSlider {
                            title: "Audio Volume"
                            from: 0.00
                            to: 1.00
                            stepSize: 0.02
                            value: (audioPlayer && audioPlayer.volume !== undefined) ? audioPlayer.volume : 0.8
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (audioPlayer) audioPlayer.volume = Math.round(v * 100) / 100;
                            }
                        }

                        SettingsToggle {
                            title: "Shuffle Playback"
                            checked: playlistManager ? playlistManager.shuffle : false
                            onToggled: {
                                if (playlistManager) playlistManager.toggleShuffle();
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Repeat Mode"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: "#cdd6f4"
                            }
                            Item { Layout.fillWidth: true }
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
                }

                // -------------------------------------------------------------
                // 2. CONTEXTUAL: TRACKS PLAYLIST
                // -------------------------------------------------------------
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.selId === "playlist"

                    SettingsCard {
                        title: "Playlist Display"
                        iconSource: "qrc:/icons/lucide/list-music.svg"

                        SettingsSlider {
                            title: "Playlist Scale"
                            description: "Scale factor for track entries and font size"
                            from: 0.70
                            to: 1.50
                            stepSize: 0.05
                            value: (settings && settings.playlistScale) ? settings.playlistScale : 1.0
                            valueText: Math.round(value * 100) + "%"
                            onMoved: function(v) {
                                if (settings) settings.playlistScale = Math.round(v * 100) / 100;
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Tracks in Library"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: "#cdd6f4"
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: (trackModel ? trackModel.count : 0) + " tracks"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.family: "monospace"
                                color: "#89b4fa"
                            }
                        }
                    }
                }

                // -------------------------------------------------------------
                // 3. DESKTOP ACTIONS: REMOVE WIDGET (for optional widgets)
                // -------------------------------------------------------------
                SettingsButton {
                    visible: !layoutController.isMandatoryWidget(root.selId)
                    text: "Remove from Desktop"
                    isDestructive: true
                    iconSource: "qrc:/icons/lucide/trash-2.svg"
                    Layout.fillWidth: true
                    onClicked: {
                        layoutController.removeWidget(root.selId);
                    }
                }
            }
        }
    }
}
