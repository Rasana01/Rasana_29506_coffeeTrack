# Name: NDAGIJIMANA RASANA Bonte | Student ID 29506 | Group D | Project CoffeeTrack
# Course INSY 8311 - Database Development with PL/SQL
# Draws docs/pipeline/data_pipeline.png (run: py docs/pipeline/build_pipeline.py, needs matplotlib)
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import textwrap

stages = [
 ("1  Data source", "#8D6E63", ["Kaggle: CQI coffee quality (Volpatto)", "Licence: DbCL v1.0", "1,339 lots, 44 columns, ~599 KB", "Raw CSV kept in data/raw/"]),
 ("2  Quality check and design", "#6D4C41", ["Issues counted in dataset card:", "4,044 missing cells in 19 columns", "text dates, 56 bag-weight spellings", "UNF to 3NF, ERD, data dictionary"]),
 ("3  Database", "#5D4037", ["Pluggable DB (PDB):", "wed_29506_rasana_coffee_db", "Admin user RASANA_ADMIN", "Tablespaces, archive log", "Tables, constraints, indexes, views"]),
 ("4  Cleaning and loading", "#4E342E", ["Staging table from CSV", "Clean: dates, weights, altitude,", "labels, placeholders (NA, None)", "Load into 3NF tables, verify counts"]),
 ("5  Business logic", "#00695C", ["Functions and procedures", "Package pkg_coffee_quality, cursors", "Window-function analyses:", "RANK, LAG, running total, NTILE"]),
 ("6  Rules, security, auditing", "#C62828", ["Triggers: no changes on weekdays", "or public holidays (ORA-20901/20902)", "Append-only AUDIT_LOG", "Roles, users, injection-safe search"]),
 ("7  Innovation", "#1565C0", ["Streamlit app (python-oracledb)", "Logs in with real DB users", "Reads views, writes by procedures", "Weekday insert still denied"]),
 ("8  Final results", "#2E7D32", ["1,339 lots assessed and graded", "Tests pass: 48/48 and 13/13", "Denied attempts visible in audit log", "Live demo on my own PDB"]),
]
fig, ax = plt.subplots(figsize=(16, 9), dpi=150)
ax.set_xlim(0, 16); ax.set_ylim(0, 9); ax.axis("off")
fig.patch.set_facecolor("white")
ax.text(8, 8.6, "CoffeeTrack data pipeline", ha="center", fontsize=22, fontweight="bold", color="#3E2723")
ax.text(8, 8.2, "NDAGIJIMANA RASANA Bonte | ID 29506 | Group D | INSY 8311", ha="center", fontsize=11, color="#555")
W, H = 3.5, 3.0
xs = [0.4, 4.3, 8.2, 12.1]
rows = [4.9, 1.0]
pos = []
for i, (t, c, lines) in enumerate(stages):
    r, col = divmod(i, 4)
    x, y = xs[col], rows[r]
    pos.append((x, y))
    ax.add_patch(FancyBboxPatch((x, y), W, H, boxstyle="round,pad=0.02,rounding_size=0.15", fc="#FAFAFA", ec=c, lw=2.5))
    ax.add_patch(FancyBboxPatch((x, y+H-0.7), W, 0.7, boxstyle="round,pad=0.02,rounding_size=0.15", fc=c, ec=c))
    ax.text(x+W/2, y+H-0.35, t, ha="center", va="center", color="white", fontsize=12.5, fontweight="bold")
    for k, l in enumerate(lines):
        ax.text(x+0.18, y+H-1.05-k*0.42, l, ha="left", va="center", fontsize=10, color="#222")
def arrow(p, q):
    ax.add_patch(FancyArrowPatch(p, q, arrowstyle="-|>", mutation_scale=22, lw=2.5, color="#3E2723"))
for col in range(3):
    x, y = pos[col]; arrow((x+W+0.03, y+H/2), (pos[col+1][0]-0.03, y+H/2))
for col in range(3):
    x, y = pos[4+col]; arrow((x+W+0.03, y+H/2), (pos[4+col+1][0]-0.03, y+H/2))
# from stage 4 down and across to stage 5, inside the gap
x4=pos[3][0]+W/2; x5=pos[4][0]+W/2; ymid=(pos[3][1]+pos[4][1]+H)/2
ax.plot([x4,x4],[pos[3][1]-0.03,ymid],color="#3E2723",lw=2.5)
ax.plot([x4,x5],[ymid,ymid],color="#3E2723",lw=2.5)
ax.add_patch(FancyArrowPatch((x5,ymid),(x5,pos[4][1]+H+0.03),arrowstyle="-|>",mutation_scale=22,lw=2.5,color="#3E2723"))
ax.text(8, 0.45, "Raw CSV  ->  checked and designed  ->  loaded into Oracle  ->  rules in PL/SQL  ->  tool on top  ->  results", ha="center", fontsize=10.5, style="italic", color="#555")
plt.savefig("data_pipeline.png", bbox_inches="tight", facecolor="white")
