"""Minimal Flask explorer for the A1 avalanche matrix figure.

Run:
    uv run python app.py
"""

from __future__ import annotations

import json
import random
import re
from pathlib import Path

import numpy as np
from flask import Flask, jsonify, render_template, request

from viz.core import (
    add_only,
    fnv1,
    fnv1a,
    mul_add,
    xor_only,
)

ROOT = Path(__file__).resolve().parent
FIG_SVG = ROOT / "figures" / "fnv1a" / "A1_ablation_heatmaps.svg"
A1_JSON = ROOT / "results" / "fnv1a" / "a1_ablation.json"
A1_NPZ = ROOT / "results" / "fnv1a" / "a1_matrices.npz"

FUNCS = {
    "xor-only": (xor_only, {}),
    "add-only": (add_only, {}),
    "mul-add": (mul_add, {}),
    "FNV-1": (fnv1, {}),
    "FNV-1a": (fnv1a, {}),
    "fnv1a-p33": (fnv1a, {"prime": 33}),
}

app = Flask(__name__)

DATA = json.loads(A1_JSON.read_text())
NPZ = np.load(A1_NPZ)
VARIANT_ORDER: list[str] = DATA["variant_order"]
MATRICES = [NPZ[key] for key in DATA["matrix_keys"]]
META = DATA.get("meta", {})
SAMPLES = int(DATA["sample_sizes"]["matrix_samples"])
LENGTH = int(DATA["sample_sizes"]["length"])
MATRIX_SEED = int(DATA["sample_sizes"]["matrix_seed"])

_rng = random.Random(MATRIX_SEED)
MESSAGES = [_rng.randbytes(LENGTH) for _ in range(SAMPLES)]

SVG_TEXT = FIG_SVG.read_text()
# inline SVG only: strip XML prolog + doctype for embedding in HTML
SVG_TEXT = SVG_TEXT[SVG_TEXT.index("<svg") :]


def parse_axes_boxes(svg: str) -> list[dict]:
    """Extract plot-rectangle bounds (SVG user units) for axes_1..axes_6."""
    matches = list(re.finditer(r'<g id="axes_(\d+)">', svg))
    boxes = []
    for idx, match in enumerate(matches[: len(VARIANT_ORDER)]):
        start = match.start()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(svg)
        chunk = svg[start:end]
        path_match = re.search(
            r'<g id="patch_\d+">\s*<path d="([^"]+)"', chunk, flags=re.S
        )
        if not path_match:
            continue
        numbers = [float(v) for v in re.findall(r"-?\d+(?:\.\d+)?", path_match.group(1))]
        xs, ys = numbers[0::2], numbers[1::2]
        box = [min(xs), min(ys), max(xs), max(ys)]
        variant = VARIANT_ORDER[idx] if idx < len(VARIANT_ORDER) else f"axes_{idx}"
        boxes.append({"variant": variant, "box": box})
    return boxes


AXES_BOXES = parse_axes_boxes(SVG_TEXT)


def _formula(variant: str) -> str:
    return META.get(variant, {}).get("formula", variant)


def _example(variant: str, j: int, k: int, sample_arg: str) -> dict:
    fn, kwargs = FUNCS[variant]
    matrix = MATRICES[VARIANT_ORDER.index(variant)]
    probability = float(matrix[j, k])
    count = int(round(probability * SAMPLES))

    # pick a message index: auto -> first sample where the chosen output bit flips
    chosen = None
    if sample_arg in ("", "auto", None):
        for s, msg in enumerate(MESSAGES):
            flipped = bytearray(msg)
            flipped[k // 8] ^= 1 << (k % 8)
            diff = fn(msg, **kwargs) ^ fn(bytes(flipped), **kwargs)
            if (diff >> j) & 1:
                chosen = s
                break
        if chosen is None:
            chosen = 0
    else:
        try:
            chosen = int(sample_arg)
        except ValueError:
            chosen = 0
        chosen %= SAMPLES

    msg = MESSAGES[chosen]
    flipped = bytearray(msg)
    byte_index, bit_in_byte = divmod(k, 8)
    flipped[byte_index] ^= 1 << bit_in_byte
    flipped_bytes = bytes(flipped)

    h0 = fn(msg, **kwargs)
    h1 = fn(flipped_bytes, **kwargs)
    diff = h0 ^ h1
    changed_bits = [b for b in range(64) if (diff >> b) & 1]
    flips_example = bool((diff >> j) & 1)

    return {
        "variant": variant,
        "formula": _formula(variant),
        "output_bit": j,
        "input_bit": k,
        "input_byte": byte_index,
        "input_bit_in_byte": bit_in_byte,
        "probability": probability,
        "flips_count": count,
        "sample_count": SAMPLES,
        "sample_index": chosen,
        "flips_in_example": flips_example,
        "message_hex": msg.hex(),
        "flipped_message_hex": flipped_bytes.hex(),
        "message_bytes": list(msg),
        "flipped_bytes": list(flipped_bytes),
        "hash_original": f"0x{h0:016x}",
        "hash_flipped": f"0x{h1:016x}",
        "diff_hex": f"0x{diff:016x}",
        "changed_bits": changed_bits,
        "changed_bit_count": len(changed_bits),
    }


@app.get("/")
def index():
    return render_template(
        "a1.html",
        svg=SVG_TEXT,
        axes_boxes=AXES_BOXES,
        variant_order=VARIANT_ORDER,
    )


@app.get("/api/a1")
def api_a1():
    variant = request.args.get("variant", "")
    if variant not in FUNCS:
        return jsonify({"error": "unknown variant"}), 400
    try:
        j = int(request.args.get("j", ""))
        k = int(request.args.get("k", ""))
    except ValueError:
        return jsonify({"error": "j and k must be ints"}), 400
    if not (0 <= j < 64 and 0 <= k < 64):
        return jsonify({"error": "j and k must be in [0, 63]"}), 400
    sample_arg = request.args.get("sample", "auto")
    return jsonify(_example(variant, j, k, sample_arg))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
