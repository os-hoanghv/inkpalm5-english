.class Lcom/moan/launcher/LocalReadStats$1;
.super Ljava/lang/Object;
.source "LocalReadStats.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/moan/launcher/LocalReadStats;->showDialog(Lcom/moan/launcher/MainActivity;)V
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

    .line 250
    iput-object p1, p0, Lcom/moan/launcher/LocalReadStats$1;->val$a:Lcom/moan/launcher/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 253
    iget-object p1, p0, Lcom/moan/launcher/LocalReadStats$1;->val$a:Lcom/moan/launcher/MainActivity;

    invoke-static {p1}, Lcom/moan/launcher/LocalReadStats;->chooseTarget(Lcom/moan/launcher/MainActivity;)V

    .line 254
    return-void
.end method
