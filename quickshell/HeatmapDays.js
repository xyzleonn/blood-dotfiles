.pragma library
// The weeks of Heatmap.qml. A day is "yyyy-MM-dd" in local time.

function key(date) { return date.getFullYear() + "-" + String(date.getMonth() + 1).padStart(2, "0") + "-" + String(date.getDate()).padStart(2, "0"); }

// Whole weeks from Monday, the last one holds `today` moved back by `skip` weeks. So the grid
// fills up with older days and only the rest of this week is still to come.
function days(all, today, weeks, skip) {
    const monday = today.getDate() - (today.getDay() + 6) % 7 - 7 * (weeks - 1 + skip), now = key(today), list = [];
    for (let i = 0; i < weeks * 7; i++) {
        const day = key(new Date(today.getFullYear(), today.getMonth(), monday + i, 12));
        list.push(Object.assign({ date: day, contributionCount: -1, contributionLevel: "NONE" }, all[day], { coming: day > now }));
    }
    return list;
}
// Where the names of the months go: above the week with the 1st. The first week gets one too if there is room.
function months(days) {
    const list = [];
    for (let i = 0; i < days.length; i++)
        if (days[i].date.endsWith("-01") && !days[i].coming) list.push({ week: Math.floor(i / 7), date: days[i].date });
    if (!list.length || list[0].week > 1) list.unshift({ week: 0, date: days[0].date });
    return list;
}
