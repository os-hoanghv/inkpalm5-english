.class public Lcom/moan/launcher/LocalReadStats;
.super Ljava/lang/Object;
.source "LocalReadStats.java"

# interfaces
.implements Ljava/lang/Runnable;


# static fields
.field static final DEFAULT_TARGET:I = 0x1e

.field static final ID_NUMBER:I = 0x7f090201

.field static final KEY_TARGET:Ljava/lang/String; = "target_minutes"

.field static final PREFS:Ljava/lang/String; = "local_read_stats"

.field static final READERS:[Ljava/lang/String;

.field static final READER_SET:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field static final TARGETS:[I


# instance fields
.field private final activity:Lcom/moan/launcher/MainActivity;

.field private background:Z

.field private bean:Lcom/moan/launcher/response/MainViewReadTimeBean;


# direct methods
.method static constructor <clinit>()V
    .registers 22

    .line 34
    const/16 v0, 0x8

    new-array v0, v0, [I

    fill-array-data v0, :array_50

    sput-object v0, Lcom/moan/launcher/LocalReadStats;->TARGETS:[I

    .line 35
    const-string v1, "org.koreader.launcher"

    const-string v2, "org.koreader.launcher.fdroid"

    const-string v3, "com.flyersoft.moonreader"

    const-string v4, "com.flyersoft.moonreaderp"

    const-string v5, "org.readera"

    const-string v6, "org.readera.premium"

    const-string v7, "com.foobnix.pdf.reader"

    const-string v8, "com.foobnix.pro.pdf.reader"

    const-string v9, "com.foobnix.librera"

    const-string v10, "org.geometerplus.zlibrary.ui.android"

    const-string v11, "com.fbreader"

    const-string v12, "com.amazon.kindle"

    const-string v13, "com.google.android.apps.books"

    const-string v14, "com.gitlab.mudlej.MjPdfReader"

    const-string v15, "com.github.axet.bookreader"

    const-string v16, "com.duokan.einkreader"

    const-string v17, "com.zhangyue.read.iReader.eink"

    const-string v18, "com.neverland.alreader"

    const-string v19, "com.prestigio.ereader"

    const-string v20, "org.coolreader"

    const-string v21, "com.obreey.reader"

    filled-new-array/range {v1 .. v21}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/moan/launcher/LocalReadStats;->READERS:[Ljava/lang/String;

    .line 47
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    sput-object v1, Lcom/moan/launcher/LocalReadStats;->READER_SET:Ljava/util/Set;

    .line 49
    array-length v1, v0

    const/4 v2, 0x0

    :goto_42
    if-ge v2, v1, :cond_4e

    aget-object v3, v0, v2

    sget-object v4, Lcom/moan/launcher/LocalReadStats;->READER_SET:Ljava/util/Set;

    invoke-interface {v4, v3}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    add-int/lit8 v2, v2, 0x1

    goto :goto_42

    .line 50
    :cond_4e
    return-void

    nop

    :array_50
    .array-data 4
        0xa
        0xf
        0x14
        0x1e
        0x2d
        0x3c
        0x5a
        0x78
    .end array-data
.end method

.method public constructor <init>(Lcom/moan/launcher/MainActivity;)V
    .registers 2

    .line 58
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 59
    iput-object p1, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    .line 60
    return-void
.end method

.method static chooseTarget(Lcom/moan/launcher/MainActivity;)V
    .registers 8

    .line 260
    invoke-static {p0}, Lcom/moan/launcher/LocalReadStats;->target(Landroid/content/Context;)I

    move-result v0

    .line 261
    sget-object v1, Lcom/moan/launcher/LocalReadStats;->TARGETS:[I

    array-length v1, v1

    new-array v1, v1, [Ljava/lang/String;

    .line 262
    nop

    .line 263
    const/4 v2, -0x1

    const/4 v3, 0x0

    :goto_c
    sget-object v4, Lcom/moan/launcher/LocalReadStats;->TARGETS:[I

    array-length v5, v4

    if-ge v3, v5, :cond_30

    .line 264
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    aget v6, v4, v3

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " minutes"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    aput-object v5, v1, v3

    .line 265
    aget v4, v4, v3

    if-ne v4, v0, :cond_2d

    move v2, v3

    .line 263
    :cond_2d
    add-int/lit8 v3, v3, 0x1

    goto :goto_c

    .line 267
    :cond_30
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 268
    const-string v3, "Daily reading goal"

    invoke-virtual {v0, v3}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v3, Lcom/moan/launcher/LocalReadStats$2;

    invoke-direct {v3, p0}, Lcom/moan/launcher/LocalReadStats$2;-><init>(Lcom/moan/launcher/MainActivity;)V

    .line 269
    invoke-virtual {v0, v1, v2, v3}, Landroid/app/AlertDialog$Builder;->setSingleChoiceItems([Ljava/lang/CharSequence;ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    .line 277
    const-string v0, "Cancel"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    .line 278
    invoke-virtual {p0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 279
    return-void
.end method

.method static compute(Landroid/content/Context;)Lcom/moan/launcher/response/MainViewReadTimeBean;
    .registers 20

    .line 184
    move-object/from16 v0, p0

    invoke-static/range {p0 .. p0}, Lcom/moan/launcher/LocalReadStats;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 185
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 186
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    .line 187
    const/4 v5, 0x0

    invoke-static {v5}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v6

    invoke-static {v0, v6, v7, v3, v4}, Lcom/moan/launcher/LocalReadStats;->readSeconds(Landroid/content/Context;JJ)J

    move-result-wide v6

    .line 188
    invoke-static {v5}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v8

    invoke-static {v8, v9}, Lcom/moan/launcher/LocalReadStats;->dayKey(J)Ljava/lang/String;

    move-result-object v8

    invoke-interface {v2, v8, v6, v7}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    .line 191
    const/4 v8, 0x1

    move v9, v8

    :goto_24
    const/4 v10, 0x7

    const-wide/16 v11, 0x0

    const-string v13, "_final"

    if-gt v9, v10, :cond_82

    .line 192
    invoke-static {v9}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v14

    invoke-static {v14, v15}, Lcom/moan/launcher/LocalReadStats;->dayKey(J)Ljava/lang/String;

    move-result-object v10

    .line 193
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v14, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    invoke-virtual {v14, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v14

    invoke-interface {v1, v14, v5}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v14

    if-nez v14, :cond_7a

    .line 194
    invoke-static {v9}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v14

    add-int/lit8 v16, v9, -0x1

    move-wide/from16 v17, v6

    invoke-static/range {v16 .. v16}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v5

    invoke-static {v0, v14, v15, v5, v6}, Lcom/moan/launcher/LocalReadStats;->readSeconds(Landroid/content/Context;JJ)J

    move-result-wide v5

    .line 195
    invoke-interface {v1, v10, v11, v12}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v11

    invoke-static {v5, v6, v11, v12}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v5

    invoke-interface {v2, v10, v5, v6}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    .line 196
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-interface {v2, v5, v8}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    goto :goto_7c

    .line 193
    :cond_7a
    move-wide/from16 v17, v6

    .line 191
    :goto_7c
    add-int/lit8 v9, v9, 0x1

    move-wide/from16 v6, v17

    const/4 v5, 0x0

    goto :goto_24

    .line 199
    :cond_82
    move-wide/from16 v17, v6

    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 201
    invoke-static/range {p0 .. p0}, Lcom/moan/launcher/LocalReadStats;->target(Landroid/content/Context;)I

    move-result v0

    .line 202
    nop

    .line 203
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "d_"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    new-instance v5, Ljava/text/SimpleDateFormat;

    const-string v6, "yyyy"

    sget-object v7, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v5, v6, v7}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v3

    invoke-virtual {v5, v3}, Ljava/text/SimpleDateFormat;->format(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 204
    int-to-long v3, v0

    const-wide/16 v5, 0x3c

    mul-long/2addr v3, v5

    .line 205
    invoke-interface {v1}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v1

    .line 206
    const/4 v5, 0x0

    invoke-static {v5}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v6

    invoke-static {v6, v7}, Lcom/moan/launcher/LocalReadStats;->dayKey(J)Ljava/lang/String;

    move-result-object v6

    .line 207
    invoke-interface {v1}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v7

    invoke-interface {v7}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v7

    :cond_c9
    :goto_c9
    invoke-interface {v7}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_10c

    invoke-interface {v7}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/util/Map$Entry;

    .line 208
    invoke-interface {v8}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/lang/String;

    .line 209
    invoke-virtual {v9, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_c9

    invoke-virtual {v9, v13}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_e8

    goto :goto_c9

    .line 210
    :cond_e8
    invoke-virtual {v9, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_f1

    move-wide/from16 v8, v17

    goto :goto_105

    :cond_f1
    invoke-interface {v8}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v9

    instance-of v9, v9, Ljava/lang/Long;

    if-eqz v9, :cond_104

    invoke-interface {v8}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/lang/Long;

    invoke-virtual {v8}, Ljava/lang/Long;->longValue()J

    move-result-wide v8

    goto :goto_105

    :cond_104
    move-wide v8, v11

    .line 211
    :goto_105
    cmp-long v8, v8, v3

    if-ltz v8, :cond_10b

    add-int/lit8 v5, v5, 0x1

    .line 212
    :cond_10b
    goto :goto_c9

    .line 213
    :cond_10c
    invoke-interface {v1, v6}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_118

    cmp-long v1, v17, v3

    if-ltz v1, :cond_118

    add-int/lit8 v5, v5, 0x1

    .line 215
    :cond_118
    new-instance v1, Lcom/moan/launcher/response/MainViewReadTimeBean;

    invoke-direct {v1}, Lcom/moan/launcher/response/MainViewReadTimeBean;-><init>()V

    .line 216
    invoke-virtual {v1, v0}, Lcom/moan/launcher/response/MainViewReadTimeBean;->setTargetTime(I)V

    .line 217
    invoke-virtual {v1, v5}, Lcom/moan/launcher/response/MainViewReadTimeBean;->setFinishDays(I)V

    .line 218
    move-wide/from16 v2, v17

    invoke-virtual {v1, v2, v3}, Lcom/moan/launcher/response/MainViewReadTimeBean;->setReadTimeToday(J)V

    .line 219
    return-object v1
.end method

.method static dayKey(J)Ljava/lang/String;
    .registers 6

    .line 150
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "d_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    new-instance v1, Ljava/text/SimpleDateFormat;

    const-string v2, "yyyyMMdd"

    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v1, v2, v3}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    invoke-static {p0, p1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/text/SimpleDateFormat;->format(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static dayStart(I)J
    .registers 4

    .line 140
    invoke-static {}, Ljava/util/Calendar;->getInstance()Ljava/util/Calendar;

    move-result-object v0

    .line 141
    const/16 v1, 0xb

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Ljava/util/Calendar;->set(II)V

    .line 142
    const/16 v1, 0xc

    invoke-virtual {v0, v1, v2}, Ljava/util/Calendar;->set(II)V

    .line 143
    const/16 v1, 0xd

    invoke-virtual {v0, v1, v2}, Ljava/util/Calendar;->set(II)V

    .line 144
    const/16 v1, 0xe

    invoke-virtual {v0, v1, v2}, Ljava/util/Calendar;->set(II)V

    .line 145
    const/4 v1, 0x6

    neg-int p0, p0

    invoke-virtual {v0, v1, p0}, Ljava/util/Calendar;->add(II)V

    .line 146
    invoke-virtual {v0}, Ljava/util/Calendar;->getTimeInMillis()J

    move-result-wide v0

    return-wide v0
.end method

.method static findNumber(Lcom/moan/launcher/MainActivity;)Landroid/view/View;
    .registers 6

    .line 97
    const v0, 0x7f090201

    invoke-virtual {p0, v0}, Lcom/moan/launcher/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object v1

    .line 98
    if-eqz v1, :cond_a

    return-object v1

    .line 100
    :cond_a
    :try_start_a
    const-class v1, Lcom/moan/launcher/MainActivity;

    const-string v2, "viewPagerAdapter"

    invoke-virtual {v1, v2}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v1

    .line 101
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 102
    invoke-virtual {v1, p0}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    .line 103
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    const-string v2, "getSubViewList"

    const/4 v3, 0x0

    new-array v4, v3, [Ljava/lang/Class;

    invoke-virtual {v1, v2, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    new-array v2, v3, [Ljava/lang/Object;

    invoke-virtual {v1, p0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/util/List;

    .line 104
    invoke-interface {p0, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/view/View;

    invoke-virtual {p0, v0}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object p0
    :try_end_39
    .catchall {:try_start_a .. :try_end_39} :catchall_3a

    return-object p0

    .line 105
    :catchall_3a
    move-exception p0

    .line 106
    const/4 p0, 0x0

    return-object p0
.end method

.method static fmt(J)Ljava/lang/String;
    .registers 3

    .line 223
    invoke-static {p0, p1}, Lcom/moan/launcher/LocalReadStats;->timeParts(J)[Ljava/lang/String;

    move-result-object p0

    .line 224
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v0, 0x0

    aget-object v0, p0, v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const/4 v0, 0x1

    aget-object p0, p0, v0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .registers 3

    .line 132
    const-string v0, "local_read_stats"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    return-object p0
.end method

.method static readSeconds(Landroid/content/Context;JJ)J
    .registers 21

    .line 155
    move-wide/from16 v0, p3

    const-string v2, "usagestats"

    move-object/from16 v3, p0

    invoke-virtual {v3, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/app/usage/UsageStatsManager;

    .line 156
    const-wide/16 v3, 0x0

    if-nez v2, :cond_11

    return-wide v3

    .line 157
    :cond_11
    move-wide/from16 v5, p1

    invoke-virtual {v2, v5, v6, v0, v1}, Landroid/app/usage/UsageStatsManager;->queryEvents(JJ)Landroid/app/usage/UsageEvents;

    move-result-object v2

    .line 158
    if-nez v2, :cond_1a

    return-wide v3

    .line 159
    :cond_1a
    new-instance v5, Landroid/app/usage/UsageEvents$Event;

    invoke-direct {v5}, Landroid/app/usage/UsageEvents$Event;-><init>()V

    .line 160
    nop

    .line 161
    move-wide v8, v3

    move-wide v10, v8

    const/4 v7, 0x0

    .line 162
    :goto_23
    invoke-virtual {v2}, Landroid/app/usage/UsageEvents;->hasNextEvent()Z

    move-result v12

    if-eqz v12, :cond_63

    .line 163
    invoke-virtual {v2, v5}, Landroid/app/usage/UsageEvents;->getNextEvent(Landroid/app/usage/UsageEvents$Event;)Z

    .line 164
    invoke-virtual {v5}, Landroid/app/usage/UsageEvents$Event;->getEventType()I

    move-result v12

    .line 165
    invoke-virtual {v5}, Landroid/app/usage/UsageEvents$Event;->getPackageName()Ljava/lang/String;

    move-result-object v13

    .line 166
    invoke-virtual {v5}, Landroid/app/usage/UsageEvents$Event;->getTimeStamp()J

    move-result-wide v14

    .line 167
    const/4 v6, 0x1

    if-ne v12, v6, :cond_4c

    .line 168
    if-eqz v7, :cond_48

    sget-object v6, Lcom/moan/launcher/LocalReadStats;->READER_SET:Ljava/util/Set;

    invoke-interface {v6, v7}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_48

    sub-long v6, v14, v10

    add-long/2addr v8, v6

    .line 169
    :cond_48
    nop

    .line 170
    move-object v7, v13

    move-wide v10, v14

    goto :goto_62

    .line 171
    :cond_4c
    const/4 v6, 0x2

    if-ne v12, v6, :cond_62

    .line 172
    if-eqz v13, :cond_62

    invoke-virtual {v13, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_62

    .line 173
    sget-object v6, Lcom/moan/launcher/LocalReadStats;->READER_SET:Ljava/util/Set;

    invoke-interface {v6, v7}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_61

    sub-long/2addr v14, v10

    add-long/2addr v8, v14

    .line 174
    :cond_61
    const/4 v7, 0x0

    .line 177
    :cond_62
    :goto_62
    goto :goto_23

    .line 178
    :cond_63
    if-eqz v7, :cond_6f

    sget-object v2, Lcom/moan/launcher/LocalReadStats;->READER_SET:Ljava/util/Set;

    invoke-interface {v2, v7}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_6f

    sub-long/2addr v0, v10

    add-long/2addr v8, v0

    .line 179
    :cond_6f
    const-wide/16 v0, 0x3e8

    div-long/2addr v8, v0

    invoke-static {v3, v4, v8, v9}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    return-wide v0
.end method

.method public static refresh(Lcom/moan/launcher/MainActivity;)V
    .registers 3

    .line 64
    new-instance v0, Lcom/moan/launcher/LocalReadStats;

    invoke-direct {v0, p0}, Lcom/moan/launcher/LocalReadStats;-><init>(Lcom/moan/launcher/MainActivity;)V

    .line 65
    const/4 p0, 0x1

    iput-boolean p0, v0, Lcom/moan/launcher/LocalReadStats;->background:Z

    .line 66
    new-instance p0, Ljava/lang/Thread;

    const-string v1, "LocalReadStats"

    invoke-direct {p0, v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    invoke-virtual {p0}, Ljava/lang/Thread;->start()V

    .line 67
    return-void
.end method

.method public static showDialog(Lcom/moan/launcher/MainActivity;)V
    .registers 19

    .line 229
    move-object/from16 v0, p0

    invoke-static/range {p0 .. p0}, Lcom/moan/launcher/LocalReadStats;->compute(Landroid/content/Context;)Lcom/moan/launcher/response/MainViewReadTimeBean;

    move-result-object v1

    .line 230
    invoke-static/range {p0 .. p0}, Lcom/moan/launcher/LocalReadStats;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v2

    .line 231
    invoke-static/range {p0 .. p0}, Lcom/moan/launcher/LocalReadStats;->target(Landroid/content/Context;)I

    move-result v3

    .line 232
    new-instance v4, Ljava/text/SimpleDateFormat;

    const-string v5, "EEE dd/MM"

    sget-object v6, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v4, v5, v6}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    .line 233
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    .line 234
    nop

    .line 235
    const-wide/16 v6, 0x0

    const/4 v8, 0x0

    move-wide v9, v6

    :goto_21
    const/4 v11, 0x7

    if-ge v8, v11, :cond_6e

    .line 236
    invoke-static {v8}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v11

    invoke-static {v11, v12}, Lcom/moan/launcher/LocalReadStats;->dayKey(J)Ljava/lang/String;

    move-result-object v11

    invoke-interface {v2, v11, v6, v7}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v11

    .line 237
    add-long/2addr v9, v11

    .line 238
    if-nez v8, :cond_36

    const-string v13, "Today"

    goto :goto_42

    :cond_36
    invoke-static {v8}, Lcom/moan/launcher/LocalReadStats;->dayStart(I)J

    move-result-wide v13

    invoke-static {v13, v14}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v13

    invoke-virtual {v4, v13}, Ljava/text/SimpleDateFormat;->format(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v13

    :goto_42
    invoke-virtual {v5, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    .line 239
    const-string v14, ":  "

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-static {v11, v12}, Lcom/moan/launcher/LocalReadStats;->fmt(J)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    .line 240
    int-to-long v14, v3

    const-wide/16 v16, 0x3c

    mul-long v14, v14, v16

    cmp-long v11, v11, v14

    if-ltz v11, :cond_60

    const-string v11, "  \u2713"

    goto :goto_62

    :cond_60
    const-string v11, ""

    :goto_62
    invoke-virtual {v13, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    const/16 v12, 0xa

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 235
    add-int/lit8 v8, v8, 0x1

    goto :goto_21

    .line 242
    :cond_6e
    const-string v2, "\nLast 7 days: "

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {v9, v10}, Lcom/moan/launcher/LocalReadStats;->fmt(J)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    .line 243
    const-string v4, "\nDaily goal: "

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " min"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    .line 244
    const-string v3, "\nGoal reached this year: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Lcom/moan/launcher/response/MainViewReadTimeBean;->getFinishDays()I

    move-result v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " days"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 245
    const-string v2, "\n\nCounts time spent in reading apps (KOReader, Moon+ Reader, ReadEra, Librera, Kindle...)."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 246
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, v0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 247
    const-string v2, "Reading statistics"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 248
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 249
    const-string v2, "Close"

    const/4 v3, 0x0

    invoke-virtual {v1, v2, v3}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    new-instance v2, Lcom/moan/launcher/LocalReadStats$1;

    invoke-direct {v2, v0}, Lcom/moan/launcher/LocalReadStats$1;-><init>(Lcom/moan/launcher/MainActivity;)V

    .line 250
    const-string v0, "Daily goal"

    invoke-virtual {v1, v0, v2}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 256
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 257
    return-void
.end method

.method static showTime(Lcom/moan/launcher/MainActivity;J)V
    .registers 6

    .line 111
    invoke-static {p0}, Lcom/moan/launcher/LocalReadStats;->findNumber(Lcom/moan/launcher/MainActivity;)Landroid/view/View;

    move-result-object p0

    .line 112
    instance-of v0, p0, Landroid/widget/TextView;

    if-nez v0, :cond_9

    return-void

    .line 113
    :cond_9
    check-cast p0, Landroid/widget/TextView;

    .line 114
    invoke-static {p1, p2}, Lcom/moan/launcher/LocalReadStats;->timeParts(J)[Ljava/lang/String;

    move-result-object p1

    .line 115
    const/4 p2, 0x0

    aget-object v0, p1, p2

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 116
    nop

    .line 117
    invoke-virtual {p0}, Landroid/widget/TextView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    instance-of v0, v0, Landroid/view/ViewGroup;

    if-eqz v0, :cond_5c

    .line 118
    invoke-virtual {p0}, Landroid/widget/TextView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    check-cast v0, Landroid/view/ViewGroup;

    .line 119
    invoke-virtual {v0}, Landroid/view/ViewGroup;->getChildCount()I

    move-result v1

    const/4 v2, 0x1

    if-le v1, v2, :cond_5c

    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v1

    instance-of v1, v1, Landroid/widget/TextView;

    if-eqz v1, :cond_5c

    .line 120
    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/TextView;

    .line 121
    aget-object v1, p1, v2

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 122
    invoke-virtual {v0}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v1

    aget-object p1, p1, v2

    invoke-virtual {v1, p1}, Landroid/text/TextPaint;->measureText(Ljava/lang/String;)F

    move-result p1

    float-to-double v1, p1

    invoke-static {v1, v2}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v1

    double-to-int p1, v1

    .line 123
    invoke-virtual {v0}, Landroid/widget/TextView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    .line 124
    instance-of v1, v0, Landroid/view/ViewGroup$MarginLayoutParams;

    if-eqz v1, :cond_5d

    check-cast v0, Landroid/view/ViewGroup$MarginLayoutParams;

    iget v0, v0, Landroid/view/ViewGroup$MarginLayoutParams;->leftMargin:I

    add-int/2addr p1, v0

    goto :goto_5d

    .line 128
    :cond_5c
    move p1, p2

    :cond_5d
    :goto_5d
    invoke-virtual {p0}, Landroid/widget/TextView;->getPaddingTop()I

    move-result v0

    invoke-virtual {p0}, Landroid/widget/TextView;->getPaddingBottom()I

    move-result v1

    invoke-virtual {p0, p1, v0, p2, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 129
    return-void
.end method

.method static target(Landroid/content/Context;)I
    .registers 3

    .line 136
    invoke-static {p0}, Lcom/moan/launcher/LocalReadStats;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v0, "target_minutes"

    const/16 v1, 0x1e

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result p0

    return p0
.end method

.method static timeParts(J)[Ljava/lang/String;
    .registers 10

    .line 88
    const-wide/16 v0, 0xe10

    cmp-long v2, p0, v0

    if-gez v2, :cond_14

    const-wide/16 v0, 0x3c

    div-long/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object p0

    const-string p1, "min"

    filled-new-array {p0, p1}, [Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 89
    :cond_14
    const-wide/16 v2, 0x64

    mul-long/2addr p0, v2

    const-wide/16 v4, 0x708

    add-long/2addr p0, v4

    div-long/2addr p0, v0

    .line 90
    rem-long v0, p0, v2

    .line 91
    div-long/2addr p0, v2

    invoke-static {p0, p1}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object p0

    .line 92
    const-wide/16 v2, 0x0

    cmp-long p1, v0, v2

    if-eqz p1, :cond_6c

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-wide/16 v4, 0xa

    rem-long v6, v0, v4

    cmp-long p1, v6, v2

    const-string v2, "."

    if-nez p1, :cond_4e

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    div-long/2addr v0, v4

    :goto_45
    invoke-virtual {p1, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    goto :goto_64

    :cond_4e
    cmp-long p1, v0, v4

    if-gez p1, :cond_5a

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, ".0"

    goto :goto_5f

    :cond_5a
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    :goto_5f
    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    goto :goto_45

    :goto_64
    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 93
    :cond_6c
    const-string p1, "h"

    filled-new-array {p0, p1}, [Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method


# virtual methods
.method public run()V
    .registers 4

    .line 72
    :try_start_0
    iget-boolean v0, p0, Lcom/moan/launcher/LocalReadStats;->background:Z

    if-eqz v0, :cond_15

    .line 73
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    invoke-static {v0}, Lcom/moan/launcher/LocalReadStats;->compute(Landroid/content/Context;)Lcom/moan/launcher/response/MainViewReadTimeBean;

    move-result-object v0

    iput-object v0, p0, Lcom/moan/launcher/LocalReadStats;->bean:Lcom/moan/launcher/response/MainViewReadTimeBean;

    .line 74
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/moan/launcher/LocalReadStats;->background:Z

    .line 75
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    invoke-virtual {v0, p0}, Lcom/moan/launcher/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 76
    return-void

    .line 78
    :cond_15
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->bean:Lcom/moan/launcher/response/MainViewReadTimeBean;

    if-nez v0, :cond_21

    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    invoke-static {v0}, Lcom/moan/launcher/LocalReadStats;->compute(Landroid/content/Context;)Lcom/moan/launcher/response/MainViewReadTimeBean;

    move-result-object v0

    iput-object v0, p0, Lcom/moan/launcher/LocalReadStats;->bean:Lcom/moan/launcher/response/MainViewReadTimeBean;

    .line 79
    :cond_21
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    iget-object v1, p0, Lcom/moan/launcher/LocalReadStats;->bean:Lcom/moan/launcher/response/MainViewReadTimeBean;

    invoke-static {v0, v1}, Lcom/moan/launcher/MainActivity;->access$300(Lcom/moan/launcher/MainActivity;Lcom/moan/launcher/response/MainViewReadTimeBean;)V

    .line 80
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats;->activity:Lcom/moan/launcher/MainActivity;

    iget-object v1, p0, Lcom/moan/launcher/LocalReadStats;->bean:Lcom/moan/launcher/response/MainViewReadTimeBean;

    invoke-virtual {v1}, Lcom/moan/launcher/response/MainViewReadTimeBean;->getReadTimeToday()J

    move-result-wide v1

    invoke-static {v0, v1, v2}, Lcom/moan/launcher/LocalReadStats;->showTime(Lcom/moan/launcher/MainActivity;J)V
    :try_end_33
    .catchall {:try_start_0 .. :try_end_33} :catchall_34

    .line 83
    goto :goto_3c

    .line 81
    :catchall_34
    move-exception v0

    .line 82
    const-string v1, "LocalReadStats"

    const-string v2, "update failed"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 84
    :goto_3c
    return-void
.end method
