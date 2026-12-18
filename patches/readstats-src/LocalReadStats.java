package com.moan.launcher;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.usage.UsageEvents;
import android.app.usage.UsageStatsManager;
import android.content.Context;
import android.content.DialogInterface;
import android.content.SharedPreferences;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import com.moan.launcher.response.MainViewReadTimeBean;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Local replacement for the Moaan cloud reading statistics on the home screen.
 * Reading time = time a reading app was in the foreground (Android usage events), counted per day.
 * Card: big number = time read today (min, or hours with up to 2 decimals), bottom line = days in
 * the current year on which the daily goal was reached.
 */
public class LocalReadStats implements Runnable {
    static final String PREFS = "local_read_stats";
    static final String KEY_TARGET = "target_minutes";
    static final int DEFAULT_TARGET = 30;
    static final int[] TARGETS = {10, 15, 20, 30, 45, 60, 90, 120};
    static final String[] READERS = {
            "org.koreader.launcher", "org.koreader.launcher.fdroid",
            "com.flyersoft.moonreader", "com.flyersoft.moonreaderp",
            "org.readera", "org.readera.premium",
            "com.foobnix.pdf.reader", "com.foobnix.pro.pdf.reader", "com.foobnix.librera",
            "org.geometerplus.zlibrary.ui.android", "com.fbreader",
            "com.amazon.kindle", "com.google.android.apps.books",
            "com.gitlab.mudlej.MjPdfReader", "com.github.axet.bookreader",
            "com.duokan.einkreader", "com.zhangyue.read.iReader.eink",
            "com.neverland.alreader", "com.prestigio.ereader", "org.coolreader",
            "com.obreey.reader",
    };
    static final Set<String> READER_SET = new HashSet<>();
    static {
        for (String s : READERS) READER_SET.add(s);
    }

    static final int ID_NUMBER = 0x7f090201; // tv_today_finish_percent (big number, next to its unit)

    private final MainActivity activity;
    private boolean background;
    private MainViewReadTimeBean bean;

    public LocalReadStats(MainActivity activity) {
        this.activity = activity;
    }

    /** Recomputes off the UI thread, then updates the card. Safe to call from any thread. */
    public static void refresh(MainActivity a) {
        LocalReadStats r = new LocalReadStats(a);
        r.background = true;
        new Thread(r, "LocalReadStats").start();
    }

    @Override
    public void run() {
        try {
            if (background) {
                bean = compute(activity);
                background = false;
                activity.runOnUiThread(this);
                return;
            }
            if (bean == null) bean = compute(activity);
            MainActivity.access$300(activity, bean);
            showTime(activity, bean.getReadTimeToday());
        } catch (Throwable t) {
            android.util.Log.w("LocalReadStats", "update failed", t);
        }
    }

    /** "45" + "min" below one hour, else hours with up to 2 decimals: "1" "h", "1.5" "h", "1.25" "h". */
    static String[] timeParts(long sec) {
        if (sec < 3600) return new String[]{String.valueOf(sec / 60), "min"};
        long h100 = (sec * 100 + 1800) / 3600; // rounded to 2 decimals
        long r = h100 % 100;
        String v = String.valueOf(h100 / 100);
        if (r != 0) v += r % 10 == 0 ? "." + (r / 10) : (r < 10 ? ".0" + r : "." + r);
        return new String[]{v, "h"};
    }

    static View findNumber(MainActivity a) {
        View v = a.findViewById(ID_NUMBER);
        if (v != null) return v;
        try { // the card is page 0 of the home ViewPager (may not be attached yet)
            java.lang.reflect.Field f = MainActivity.class.getDeclaredField("viewPagerAdapter");
            f.setAccessible(true);
            Object ad = f.get(a);
            List<?> pages = (List<?>) ad.getClass().getMethod("getSubViewList").invoke(ad);
            return ((View) pages.get(0)).findViewById(ID_NUMBER);
        } catch (Throwable t) {
            return null;
        }
    }

    static void showTime(MainActivity a, long sec) {
        View v = findNumber(a);
        if (!(v instanceof TextView)) return;
        TextView num = (TextView) v;
        String[] parts = timeParts(sec);
        num.setText(parts[0]);
        int pad = 0;
        if (num.getParent() instanceof ViewGroup) {
            ViewGroup row = (ViewGroup) num.getParent();
            if (row.getChildCount() > 1 && row.getChildAt(1) instanceof TextView) {
                TextView unit = (TextView) row.getChildAt(1);
                unit.setText(parts[1]);
                pad = (int) Math.ceil(unit.getPaint().measureText(parts[1]));
                ViewGroup.LayoutParams lp = unit.getLayoutParams();
                if (lp instanceof ViewGroup.MarginLayoutParams) pad += ((ViewGroup.MarginLayoutParams) lp).leftMargin;
            }
        }
        // Same width on the left as the unit on the right: the number itself sits in the middle of the ring.
        num.setPadding(pad, num.getPaddingTop(), 0, num.getPaddingBottom());
    }

    static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    static int target(Context c) {
        return prefs(c).getInt(KEY_TARGET, DEFAULT_TARGET);
    }

    static long dayStart(int daysAgo) {
        Calendar cal = Calendar.getInstance();
        cal.set(Calendar.HOUR_OF_DAY, 0);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        cal.add(Calendar.DAY_OF_YEAR, -daysAgo);
        return cal.getTimeInMillis();
    }

    static String dayKey(long start) {
        return "d_" + new SimpleDateFormat("yyyyMMdd", Locale.US).format(start);
    }

    /** Seconds a reading app was in the foreground between begin and end. */
    static long readSeconds(Context c, long begin, long end) {
        UsageStatsManager usm = (UsageStatsManager) c.getSystemService(Context.USAGE_STATS_SERVICE);
        if (usm == null) return 0;
        UsageEvents events = usm.queryEvents(begin, end);
        if (events == null) return 0;
        UsageEvents.Event e = new UsageEvents.Event();
        String cur = null;
        long curStart = 0, total = 0;
        while (events.hasNextEvent()) {
            events.getNextEvent(e);
            int type = e.getEventType();
            String pkg = e.getPackageName();
            long t = e.getTimeStamp();
            if (type == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                if (cur != null && READER_SET.contains(cur)) total += t - curStart;
                cur = pkg;
                curStart = t;
            } else if (type == UsageEvents.Event.MOVE_TO_BACKGROUND) {
                if (pkg != null && pkg.equals(cur)) {
                    if (READER_SET.contains(cur)) total += t - curStart;
                    cur = null;
                }
            }
        }
        if (cur != null && READER_SET.contains(cur)) total += end - curStart;
        return Math.max(0, total / 1000);
    }

    /** Updates stored daily totals (today and recent days) and returns the home screen values. */
    static MainViewReadTimeBean compute(Context c) {
        SharedPreferences p = prefs(c);
        SharedPreferences.Editor ed = p.edit();
        long now = System.currentTimeMillis();
        long today = readSeconds(c, dayStart(0), now);
        ed.putLong(dayKey(dayStart(0)), today);
        // Android keeps usage events for several days: fill in recent days not yet stored
        // (or stored while the day was still running).
        for (int i = 1; i <= 7; i++) {
            String k = dayKey(dayStart(i));
            if (!p.getBoolean(k + "_final", false)) {
                long s = readSeconds(c, dayStart(i), dayStart(i - 1));
                ed.putLong(k, Math.max(s, p.getLong(k, 0)));
                ed.putBoolean(k + "_final", true);
            }
        }
        ed.apply();

        int target = target(c);
        int days = 0; // goal reached, current year only
        String yearPrefix = "d_" + new SimpleDateFormat("yyyy", Locale.US).format(now);
        long need = target * 60L;
        Map<String, ?> all = p.getAll();
        String todayKey = dayKey(dayStart(0));
        for (Map.Entry<String, ?> en : all.entrySet()) {
            String k = en.getKey();
            if (!k.startsWith(yearPrefix) || k.endsWith("_final")) continue;
            long v = k.equals(todayKey) ? today : (en.getValue() instanceof Long ? (Long) en.getValue() : 0);
            if (v >= need) days++;
        }
        if (!all.containsKey(todayKey) && today >= need) days++;

        MainViewReadTimeBean bean = new MainViewReadTimeBean();
        bean.setTargetTime(target);
        bean.setFinishDays(days);
        bean.setReadTimeToday(today);
        return bean;
    }

    static String fmt(long sec) {
        String[] t = timeParts(sec);
        return t[0] + " " + t[1];
    }

    /** Dialog shown when the reading card on the home screen is tapped. */
    public static void showDialog(final MainActivity a) {
        MainViewReadTimeBean b = compute(a);
        SharedPreferences p = prefs(a);
        int target = target(a);
        SimpleDateFormat df = new SimpleDateFormat("EEE dd/MM", Locale.US);
        StringBuilder sb = new StringBuilder();
        long total = 0;
        for (int i = 0; i < 7; i++) {
            long s = p.getLong(dayKey(dayStart(i)), 0);
            total += s;
            sb.append(i == 0 ? "Today" : df.format(dayStart(i)))
              .append(":  ").append(fmt(s))
              .append(s >= target * 60L ? "  \u2713" : "").append('\n');
        }
        sb.append("\nLast 7 days: ").append(fmt(total))
          .append("\nDaily goal: ").append(target).append(" min")
          .append("\nGoal reached this year: ").append(b.getFinishDays()).append(" days")
          .append("\n\nCounts time spent in reading apps (KOReader, Moon+ Reader, ReadEra, Librera, Kindle...).");
        new AlertDialog.Builder(a)
                .setTitle("Reading statistics")
                .setMessage(sb.toString())
                .setPositiveButton("Close", null)
                .setNeutralButton("Daily goal", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface d, int w) {
                        chooseTarget(a);
                    }
                })
                .show();
    }

    static void chooseTarget(final MainActivity a) {
        int cur = target(a);
        String[] items = new String[TARGETS.length];
        int sel = -1;
        for (int i = 0; i < TARGETS.length; i++) {
            items[i] = TARGETS[i] + " minutes";
            if (TARGETS[i] == cur) sel = i;
        }
        new AlertDialog.Builder(a)
                .setTitle("Daily reading goal")
                .setSingleChoiceItems(items, sel, new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface d, int which) {
                        prefs(a).edit().putInt(KEY_TARGET, TARGETS[which]).apply();
                        d.dismiss();
                        refresh(a);
                    }
                })
                .setNegativeButton("Cancel", null)
                .show();
    }
}
