.pragma library
// Offline solar calculation. Returns minutes after local midnight.
var rad = Math.PI / 180
function calc(date, lat, lng, fajrAngle, ishaAngle, asrFactor) {
    var tz = -date.getTimezoneOffset() / 60
    var d = Date.UTC(date.getFullYear(), date.getMonth(), date.getDate(), 12) / 86400000 - 10957.5 - lng / 360
    var g = (357.529 + 0.98560028 * d) * rad
    var q = 280.459 + 0.98564736 * d
    var L = (q + 1.915 * Math.sin(g) + 0.020 * Math.sin(2 * g)) * rad
    var e = (23.439 - 0.00000036 * d) * rad
    var ra = Math.atan2(Math.cos(e) * Math.sin(L), Math.cos(L)) / rad / 15
    var decl = Math.asin(Math.sin(e) * Math.sin(L))
    var eqt = ((q / 15 - ra) % 24 + 36) % 24 - 12
    var noon = 12 + tz - lng / 15 - eqt
    function hours(alt) {   // hours from noon until the sun is at this altitude
        var c = (Math.sin(alt * rad) - Math.sin(lat * rad) * Math.sin(decl))
              / (Math.cos(lat * rad) * Math.cos(decl))
        return Math.acos(Math.max(-1, Math.min(1, c))) / rad / 15
    }
    var asrAlt = Math.atan(1 / (asrFactor + Math.tan(Math.abs(lat * rad - decl)))) / rad
    function m(h) { return Math.round(h * 60) }
    return [
        { name: "Fajr", at: m(noon - hours(-fajrAngle)) },
        { name: "Dhuhr", at: m(noon) + 1 },
        { name: "Asr", at: m(noon + hours(asrAlt)) },
        { name: "Maghrib", at: m(noon + hours(-0.833)) },
        { name: "Isha", at: m(noon + hours(-ishaAngle)) }
    ]
}
