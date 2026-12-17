import pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
BG, INK, INK2, GRID = "#191919", "#efefef", "#9c9c9c", "#383838"
BLUE, ORANGE = "#338ced", "#e76624"
plt.rcParams.update({"figure.facecolor": BG, "axes.facecolor": BG, "axes.edgecolor": GRID, "axes.labelcolor": INK2,
    "xtick.color": INK2, "ytick.color": INK2, "text.color": INK, "font.size": 15, "axes.grid": True, "grid.color": GRID,
    "grid.linewidth": 0.8, "axes.spines.top": False, "axes.spines.right": False, "axes.titlesize": 22, "axes.titleweight": "bold",
    "axes.titlelocation": "left", "font.family": "DejaVu Sans"})
R = "results/"
def fig(): return plt.subplots(figsize=(16, 9), dpi=100)
def save(f, name, sub=None, left=0.12, move_title=True):
    ax0 = f.axes[0]; ttl = ax0.get_title(loc="left")
    if ttl and move_title: ax0.set_title("", loc="left"); f.text(0.04, 0.94, ttl, fontsize=24, fontweight="bold", color=INK)
    if sub: f.text(0.04, 0.895, sub, color=INK2, fontsize=15)
    f.text(0.99, 0.015, "Data: Olist Brazilian E-Commerce (Kaggle) • Analyst to AI", color=INK2, fontsize=11, ha="right")
    f.subplots_adjust(top=0.84, left=left, right=0.96, bottom=0.12); f.savefig("charts/" + name, facecolor=BG); plt.close(f)

d = pd.read_csv(R + "01_monthly_revenue.csv")
f, ax = fig(); ax.plot(d.month, d.revenue / 1e3, color=BLUE, lw=3, marker="o", ms=8)
i = d.revenue.idxmax(); ax.annotate("Nov 2017: Black Friday\n+53.6% vs October", (d.month[i], d.revenue[i] / 1e3), xytext=(-330, -70),
    textcoords="offset points", color=INK, fontsize=15, arrowprops=dict(arrowstyle="->", color=INK2))
ax.set_ylabel("Revenue (thousand R$)"); ax.set_ylim(0); plt.xticks(rotation=45)
ax.set_title("Revenue grew fast in 2017, then plateaued in 2018"); save(f, "01_monthly_revenue.png", "Delivered orders, items + freight, Jan 2017 - Aug 2018")

d = pd.read_csv(R + "02_top_categories.csv").iloc[::-1]
f, ax = fig(); ax.barh(d.category, d.revenue / 1e3, color=BLUE, height=0.7)
for y, (v, s) in enumerate(zip(d.revenue / 1e3, d.share_pct)): ax.text(v + 10, y, f"{v:,.0f}k  ({s}%)", va="center", color=INK, fontsize=14)
ax.set_xlabel("Revenue (thousand R$)"); ax.grid(axis="y", visible=False); ax.set_xlim(0, d.revenue.max() / 1e3 * 1.2)
ax.set_title("Top 10 categories: no single category dominates"); save(f, "02_top_categories.png", "Product price revenue, delivered orders; share of total revenue in brackets", left=0.2)

d = pd.read_csv(R + "03_late_delivery_reviews.csv").set_index("delivery").loc[["on time", "late"]]
f, axs = plt.subplots(1, 2, figsize=(16, 9), dpi=100)
for ax, col, ttl, fmt in ((axs[0], "avg_score", "Average review score (1-5)", "{:.2f}"), (axs[1], "pct_bad_reviews", "% of 1-2 star reviews", "{:.1f}%")):
    b = ax.bar(d.index, d[col], color=[BLUE, ORANGE], width=0.55)
    for r, v in zip(b, d[col]): ax.text(r.get_x() + r.get_width() / 2, v * 1.02, fmt.format(v), ha="center", fontsize=20, fontweight="bold")
    ax.set_title(ttl, fontsize=17, color=INK2, fontweight="normal", loc="center"); ax.grid(axis="x", visible=False); ax.set_ylim(0, d[col].max() * 1.2)
f.text(0.04, 0.94, "Late deliveries crush customer ratings", fontsize=24, fontweight="bold")
save(f, "03_late_delivery_reviews.png", move_title=False, sub=f"{int(d.orders['late']):,} late vs {int(d.orders['on time']):,} on-time delivered orders")

d = pd.read_csv(R + "04_delivery_by_state.csv").iloc[::-1]
f, ax = fig(); ax.barh(d.state, d.avg_days, color=BLUE, height=0.7)
for y, (v, p) in enumerate(zip(d.avg_days, d.pct_late)): ax.text(v + 0.3, y, f"{v} days  •  {p}% late", va="center", fontsize=14)
ax.set_xlabel("Average days from purchase to delivery"); ax.grid(axis="y", visible=False); ax.set_xlim(0, d.avg_days.max() * 1.35)
ax.set_title("The North-East waits the longest"); save(f, "04_delivery_by_state.png", "10 slowest states with 500+ delivered orders")

d = pd.read_csv(R + "06_cohort_retention.csv")
f, ax = fig(); ax.bar(d.cohort, d.retained_6m_pct, color=BLUE, width=0.7)
ax.axhline(d.retained_6m_pct.mean(), color=INK2, ls="--", lw=1.5); ax.text(-0.4, d.retained_6m_pct.mean() + 0.08, f"avg {d.retained_6m_pct.mean():.1f}%", ha="left", color=INK2, fontsize=14)
ax.set_ylabel("% customers who ordered again within 6 months"); ax.grid(axis="x", visible=False); plt.xticks(rotation=45)
ax.set_title("Fewer than 4% of new customers come back within 6 months"); save(f, "06_cohort_retention.png", "Monthly cohorts by first purchase")

d = pd.read_csv(R + "07_rfm_segments.csv"); d["segment"] = d.segment.str[2:]; d = d.iloc[::-1]
f, ax = fig(); ax.barh(d.segment, d.revenue_share_pct, color=BLUE, height=0.65)
for y, (v, c) in enumerate(zip(d.revenue_share_pct, d.customers)): ax.text(v + 0.5, y, f"{v}% of revenue  •  {c:,} customers", va="center", fontsize=14)
ax.set_xlabel("% of total revenue"); ax.grid(axis="y", visible=False); ax.set_xlim(0, 60)
ax.set_title("37% of revenue sits with high-value customers at risk"); save(f, "07_rfm_segments.png", "RFM segments (NTILE quartiles on recency and spend)", left=0.2)
print("ok")
