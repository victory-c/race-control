import Toybox.Lang;

// Pure formatting helpers, kept free of device APIs so they can be unit-tested
// (see Tests.mc).
module Fmt {

    const MISSING = "--";

    // Fixed English abbreviations: the bitmap fonts only carry Latin capitals.
    const DOW = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    const MONTH = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

    // dayOfWeek 1..7 (Sunday = 1).
    function dow(dayOfWeek as Number) as String {
        return (dayOfWeek >= 1 && dayOfWeek <= 7) ? DOW[dayOfWeek - 1] : "";
    }

    // month 1..12, as Gregorian FORMAT_SHORT returns.
    function date(dayOfWeek as Number, day as Number, month as Number) as String {
        var mon = (month >= 1 && month <= 12) ? MONTH[month - 1] : "";
        return dow(dayOfWeek) + " " + day + " " + mon;
    }

    // "19:46", always 24-hour.
    function hm(hour as Number, min as Number) as String {
        return hour.format("%02d") + ":" + min.format("%02d");
    }

    function number(v as Number?) as String {
        return (v != null) ? v.toString() : MISSING;
    }

    // Step count at decreasing width: level 0 "12,345", 1 "12.3K", 2 "12K".
    function steps(v as Number?, level as Number) as String {
        if (v == null || level <= 0 || v < 1000) {
            return grouped(v);
        }
        if (level == 1) {
            return (v / 1000).toString() + "." + ((v % 1000) / 100).toString() + "K";
        }
        return (v / 1000).toString() + "K";
    }

    // 4812 -> "4,812"
    function grouped(v as Number?) as String {
        if (v == null) {
            return MISSING;
        }
        if (v < 1000) {
            return v.toString();
        }
        return (v / 1000).toString() + "," + (v % 1000).format("%03d");
    }
}

// Good / bad state of the four values under the clock. Pure, so it is tested.
module Status {
    const NONE = 0;     // no reading: drawn in the neutral colour
    const GOOD = 1;
    const BAD = 2;

    const HEART_HIGH = 100;     // above this the heart rate is flagged
    const BODY_LOW = 25;        // Garmin's own "low" band is 25 and under
    const BATTERY_LOW = 20;     // below this, time to charge

    function heart(hr as Number?) as Number {
        if (hr == null) {
            return NONE;
        }
        return (hr > HEART_HIGH) ? BAD : GOOD;
    }

    function body(bb as Number?) as Number {
        if (bb == null) {
            return NONE;
        }
        return (bb <= BODY_LOW) ? BAD : GOOD;
    }

    // No goal set means there is nothing to be behind on.
    function steps(count as Number?, goal as Number?) as Number {
        if (count == null || goal == null || goal <= 0) {
            return NONE;
        }
        return (count >= goal) ? GOOD : BAD;
    }

    function battery(percent as Number, charging as Boolean) as Number {
        return (percent < BATTERY_LOW && !charging) ? BAD : GOOD;
    }
}
