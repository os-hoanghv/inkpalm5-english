.class Lcom/moan/launcher/LocalReadStats$2;
.super Ljava/lang/Object;
.source "LocalReadStats.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/moan/launcher/LocalReadStats;->chooseTarget(Lcom/moan/launcher/MainActivity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$a:Lcom/moan/launcher/MainActivity;


# direct methods
.method constructor <init>(Lcom/moan/launcher/MainActivity;)V
    .registers 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 269
    iput-object p1, p0, Lcom/moan/launcher/LocalReadStats$2;->val$a:Lcom/moan/launcher/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 5

    .line 272
    iget-object v0, p0, Lcom/moan/launcher/LocalReadStats$2;->val$a:Lcom/moan/launcher/MainActivity;

    invoke-static {v0}, Lcom/moan/launcher/LocalReadStats;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    sget-object v1, Lcom/moan/launcher/LocalReadStats;->TARGETS:[I

    aget p2, v1, p2

    const-string v1, "target_minutes"

    invoke-interface {v0, v1, p2}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 273
    invoke-interface {p1}, Landroid/content/DialogInterface;->dismiss()V

    .line 274
    iget-object p1, p0, Lcom/moan/launcher/LocalReadStats$2;->val$a:Lcom/moan/launcher/MainActivity;

    invoke-static {p1}, Lcom/moan/launcher/LocalReadStats;->refresh(Lcom/moan/launcher/MainActivity;)V

    .line 275
    return-void
.end method
