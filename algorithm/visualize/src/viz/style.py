"""Shared plotting style: 3b1b-inspired black canvas, serif text, Computer Modern math.

Only SVG figures are emitted. Text is drawn as vector paths so the SVGs look the
same on machines without DejaVu Serif; math uses matplotlib's built-in
Computer Modern fontset (no external LaTeX needed).
"""

from __future__ import annotations

from contextlib import contextmanager
import os
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parents[2]
FIG_DIR = ROOT / "figures" / "fnv1a"
RESULT_DIR = ROOT / "results" / "fnv1a"

BLACK = "#000000"
BG = "#000000"
FG = "#ECECEC"
MUTED = "#9A9A9A"
DIM = "#4A4A4A"
GRID = "#262626"

BLUE = "#58C4DD"
TEAL = "#5CD0B3"
GREEN = "#83C167"
YELLOW = "#FFFF00"
GOLD = "#F0AC5F"
ORANGE = "#FF862F"
RED = "#FC6255"
PURPLE = "#9A72AC"

SERIF = "DejaVu Serif"

COLORMAP = LinearSegmentedColormap.from_list(
    "3b1b_heat", ["#0B1116", "#1F5A73", "#58C4DD", "#83C167", "#FFFF00"]
)
COLORMAP_AVALANCHE = LinearSegmentedColormap.from_list(
    "avalanche", ["#0B1116", "#1F5A73", "#58C4DD", "#FFFF00"]
)


def apply_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": BG,
            "savefig.facecolor": BG,
            "axes.facecolor": BG,
            "axes.edgecolor": DIM,
            "axes.labelcolor": FG,
            "axes.titlecolor": FG,
            "axes.linewidth": 1.1,
            "axes.grid": False,
            "grid.color": GRID,
            "grid.linewidth": 0.8,
            "xtick.color": MUTED,
            "ytick.color": MUTED,
            "xtick.labelcolor": FG,
            "ytick.labelcolor": FG,
            "text.color": FG,
            "font.family": "serif",
            "font.serif": [SERIF, "DejaVu Serif", "STIXGeneral"],
            "font.size": 11,
            "mathtext.fontset": "cm",
            "legend.frameon": False,
            "legend.labelcolor": FG,
            "figure.dpi": 110,
            "savefig.dpi": 110,
            "svg.fonttype": "path",
            "svg.hashsalt": "viz",
            "axes.titlesize": 13,
            "axes.titleweight": "normal",
            "axes.labelsize": 11,
            "xtick.labelsize": 9.5,
            "ytick.labelsize": 9.5,
            "legend.fontsize": 9.5,
            "lines.linewidth": 1.8,
            "lines.markersize": 4.5,
        }
    )


@contextmanager
def styled():
    apply_style()
    try:
        yield
    finally:
        plt.close("all")


def new_figure(nrows: int = 1, ncols: int = 1, figsize=(9.0, 5.0), **kwargs):
    apply_style()
    fig, axs = plt.subplots(nrows, ncols, figsize=figsize, **kwargs)
    return fig, axs


def style_axes(ax, grid_axis: str | None = None) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.tick_params(length=3, width=0.9)
    if grid_axis:
        ax.grid(True, axis=grid_axis, color=GRID, linewidth=0.8, alpha=0.9)
        ax.set_axisbelow(True)


def save_svg(fig, name: str, extra_artists=None) -> Path:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    path = FIG_DIR / (name if name.endswith(".svg") else f"{name}.svg")
    fig.savefig(
        path,
        format="svg",
        bbox_inches="tight",
        pad_inches=0.18,
        facecolor=BG,
        edgecolor="none",
        metadata={"Date": None, "Creator": "viz"},
    )
    if os.environ.get("VIZ_PNG"):
        prev_dir = Path("/tmp/opencode/preview")
        prev_dir.mkdir(parents=True, exist_ok=True)
        fig.savefig(
            prev_dir / (path.stem + ".png"),
            format="png",
            dpi=100,
            bbox_inches="tight",
            pad_inches=0.18,
            facecolor=BG,
        )
    plt.close(fig)
    print(f"figure  {path.relative_to(ROOT)}")
    return path
