using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Lang;
using Toybox.Activity;
using Toybox.ActivityMonitor;
using Toybox.Sensor;
using Toybox.UserProfile;
using Toybox.Time;
using Toybox.Time.Gregorian;

class IronManView extends WatchUi.WatchFace {

    // Iron Man color palette
    const COLOR_RED       = 0xCC0000;
    const COLOR_DARK_RED  = 0x660000;
    const COLOR_GOLD      = 0xFFD700;
    const COLOR_ARC_CYAN  = 0x00D4FF;
    const COLOR_ARC_GLOW  = 0x0088CC;
    const COLOR_BG        = 0x0A0A0A;
    const COLOR_TEXT      = 0xFFFFFF;
    const COLOR_TEXT_DIM  = 0x888888;
    const COLOR_PANEL     = 0x1A1A1A;

    var _arcPulse = 0;
    var _partialUpdateAllowed = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onEnterSleep() {
        _partialUpdateAllowed = true;
    }

    function onExitSleep() {
        _partialUpdateAllowed = false;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var cx = width / 2;
        var cy = height / 2;
        var now = System.getClockTime();
        var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);

        // Background
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        drawHeader(dc, width, now, date);
        drawArcReactor(dc, cx, cy, width);
        drawDataGrid(dc, width, height, cx, cy);
        drawFooter(dc, width, height);
    }

    // === HEADER : Time + Date ===
    function drawHeader(dc, width, now, date) {
        var timeStr = now.hour.format("%02d") + ":" + now.min.format("%02d");
        var dateStr = date.day_of_week + " " + date.day + "/" + date.month;

        // Top red accent bar
        dc.setColor(COLOR_RED, COLOR_RED);
        dc.fillRectangle(0, 0, width, 4);
        dc.setColor(COLOR_GOLD, COLOR_GOLD);
        dc.fillRectangle(0, 4, width, 1);

        // Time - large, gold
        dc.setColor(COLOR_GOLD, COLOR_TRANSPARENT);
        dc.drawText(width / 2, 30, Graphics.FONT_NUMBER_MEDIUM, timeStr, Graphics.TEXT_JUSTIFY_CENTER);

        // Date - smaller, dim white
        dc.setColor(COLOR_TEXT_DIM, COLOR_TRANSPARENT);
        dc.drawText(width / 2, 92, Graphics.FONT_TINY, dateStr, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // === ARC REACTOR (centerpiece) ===
    function drawArcReactor(dc, cx, cy, width) {
        var radius = width / 6;
        var pulse = (_arcPulse % 20 < 10) ? 0 : 2;
        _arcPulse++;

        // Outer glow rings
        dc.setColor(COLOR_ARC_GLOW, COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(cx, cy, radius + 8 + pulse);
        
        dc.setColor(COLOR_ARC_CYAN, COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx, cy, radius + 4);

        // Main reactor ring - gold
        dc.setColor(COLOR_GOLD, COLOR_TRANSPARENT);
        dc.setPenWidth(4);
        dc.drawCircle(cx, cy, radius);

        // Inner ring - red
        dc.setColor(COLOR_RED, COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx, cy, radius - 6);

        // Core - glowing cyan filled
        dc.setColor(COLOR_ARC_CYAN, COLOR_ARC_CYAN);
        dc.fillCircle(cx, cy, radius - 12);
        
        // Inner white hot center
        dc.setColor(COLOR_TEXT, COLOR_TEXT);
        dc.fillCircle(cx, cy, radius - 20);

        // Triangular arcs (Iron Man markup) - dessinés sur le coeur lumineux
        dc.setColor(COLOR_BG, COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        var triRadius = radius - 27;
        for (var i = 0; i < 3; i++) {
            var angle = (120 * i) - 90;
            var rad = angle * Math.PI / 180;
            var x1 = cx + (triRadius * Math.cos(rad)).toNumber();
            var y1 = cy + (triRadius * Math.sin(rad)).toNumber();
            var rad2 = (angle + 120) * Math.PI / 180;
            var x2 = cx + (triRadius * Math.cos(rad2)).toNumber();
            var y2 = cy + (triRadius * Math.sin(rad2)).toNumber();
            dc.drawLine(x1, y1, x2, y2);
        }
    }

    // === DATA GRID (around the reactor) ===
    function drawDataGrid(dc, width, height, cx, cy) {
        var info = ActivityMonitor.getInfo();
        var heartRate = 0;
        var hrInfo = Activity.getActivityInfo();
        if (hrInfo != null && hrInfo.currentHeartRate != null) {
            heartRate = hrInfo.currentHeartRate;
        }

        var steps = info.steps != null ? info.steps : 0;
        var calories = info.calories != null ? info.calories : 0;
        var distance = info.distance != null ? info.distance : 0;

        var battery = System.getSystemStats().battery;
        var batteryPct = battery.format("%d") + "%";

        var panelW = 100;
        var panelH = 50;
        var margin = 15;

        // --- Left panel : Steps ---
        drawDataPanel(dc, margin, cy - 70, panelW, panelH, "PAS", steps.format("%d"), COLOR_GOLD);

        // --- Right panel : Heart Rate ---
        var hrStr = heartRate > 0 ? heartRate.format("%d") : "--";
        drawDataPanel(dc, width - margin - panelW, cy - 70, panelW, panelH, "COEUR", hrStr, COLOR_RED);

        // --- Bottom left : Calories ---
        drawDataPanel(dc, margin, cy + 20, panelW, panelH, "KCAL", calories.format("%d"), COLOR_ARC_CYAN);

        // --- Bottom right : Battery ---
        drawDataPanel(dc, width - margin - panelW, cy + 20, panelW, panelH, "BATTERIE", batteryPct,
            battery > 20 ? COLOR_GOLD : COLOR_RED);
    }

    function drawDataPanel(dc, x, y, w, h, label, value, accentColor) {
        // Panel background
        dc.setColor(COLOR_PANEL, COLOR_PANEL);
        dc.fillRoundedRectangle(x, y, w, h, 6);
        
        // Accent border
        dc.setColor(accentColor, COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x, y, w, h, 6);
        
        // Label
        dc.setColor(COLOR_TEXT_DIM, COLOR_TRANSPARENT);
        dc.drawText(x + w / 2, y + 8, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_CENTER);
        
        // Value
        dc.setColor(accentColor, COLOR_TRANSPARENT);
        dc.drawText(x + w / 2, y + 22, Graphics.FONT_SMALL, value, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // === FOOTER : Distance + status bar ===
    function drawFooter(dc, width, height) {
        var info = ActivityMonitor.getInfo();
        var dist = info.distance != null ? info.distance : 0;
        var distKm = (dist / 100000.0).format("%.2f");

        // Bottom accent bar
        dc.setColor(COLOR_GOLD, COLOR_GOLD);
        dc.fillRectangle(0, height - 5, width, 1);
        dc.setColor(COLOR_RED, COLOR_RED);
        dc.fillRectangle(0, height - 4, width, 4);

        // Distance
        dc.setColor(COLOR_TEXT_DIM, COLOR_TRANSPARENT);
        dc.drawText(width / 2, height - 25, Graphics.FONT_XTINY, 
            distKm + " km", Graphics.TEXT_JUSTIFY_CENTER);
    }

    function onPartialUpdate(dc) {
        onUpdate(dc);
    }
}
