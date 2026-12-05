pragma Singleton
import QtQuick
import Quickshell

// Current weather from Open-Meteo (free, no API key).
// Set SHARKSHELL_WEATHER="latitude,longitude,Place" (e.g. "50.85,4.35,Brussels");
// when it is unset no request is made and the weather card stays hidden.
Singleton {
    id: w
    readonly property var parts: (Quickshell.env("SHARKSHELL_WEATHER") || "").split(",")
    readonly property bool enabled: parts.length >= 2 && !isNaN(parseFloat(parts[0])) && !isNaN(parseFloat(parts[1]))
    readonly property real lat: enabled ? parseFloat(parts[0]) : 0
    readonly property real lon: enabled ? parseFloat(parts[1]) : 0
    readonly property string place: parts.length >= 3 ? parts.slice(2).join(",").trim() : ""

    property bool ready: false
    property int temp: 0
    property int feels: 0
    property int high: 0
    property int low: 0
    property int code: 0
    property bool day: true

    readonly property string text: ({
        0: "Clear", 1: "Mainly clear", 2: "Partly cloudy", 3: "Overcast",
        45: "Fog", 48: "Fog", 51: "Light drizzle", 53: "Drizzle", 55: "Heavy drizzle",
        56: "Freezing drizzle", 57: "Freezing drizzle", 61: "Light rain", 63: "Rain", 65: "Heavy rain",
        66: "Freezing rain", 67: "Freezing rain", 71: "Light snow", 73: "Snow", 75: "Heavy snow", 77: "Snow grains",
        80: "Rain showers", 81: "Rain showers", 82: "Heavy showers", 85: "Snow showers", 86: "Snow showers",
        95: "Thunderstorm", 96: "Thunderstorm, hail", 99: "Thunderstorm, hail"
    })[code] ?? "—"

    readonly property string icon: {
        const c = code, n = !day
        if (c === 0) return n ? "weather-clear-night" : "weather-clear"
        if (c <= 2) return n ? "weather-few-clouds-night" : "weather-few-clouds"
        if (c === 3) return "weather-overcast"
        if (c === 45 || c === 48) return "weather-fog"
        if (c >= 51 && c <= 57) return "weather-showers-scattered"
        if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82)) return "weather-showers"
        if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "weather-snow"
        if (c >= 95) return "weather-storm"
        return "weather-overcast"
    }

    function fetch() {
        if (!enabled) return
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || x.status !== 200) return
            const d = JSON.parse(x.responseText)
            w.temp = Math.round(d.current.temperature_2m)
            w.feels = Math.round(d.current.apparent_temperature)
            w.code = d.current.weather_code
            w.day = d.current.is_day === 1
            w.high = Math.round(d.daily.temperature_2m_max[0])
            w.low = Math.round(d.daily.temperature_2m_min[0])
            w.ready = true
        }
        x.open("GET", `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}`
               + "&current=temperature_2m,apparent_temperature,weather_code,is_day"
               + "&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1")
        x.send()
    }

    Timer { interval: 15 * 60 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: w.fetch() }
}
