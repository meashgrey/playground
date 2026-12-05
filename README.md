# Playground

A personal **Playground** repository for experimenting, learning, and prototyping.

This repo is intentionally flexible and may contain small demos, throwaway
experiments, notes, or proofs of concept across different languages and
technologies.

---

## 📌 Purpose

+ Try out new ideas quickly
+ Test libraries, frameworks, or algorithms
+ Keep minimal reproducible examples
+ Store learning artifacts and code snippets

Nothing here is guaranteed to be production-ready.

---

## 🧩 Structure

The repository holds two kinds of content:

```
playground/
├── demo/            # standalone demos and prototypes (self-contained folders)
│   ├── emoji-steg/
│   └── virtual-screening/
├── cpp/             # C++ learning: C++26 + xmake + clice LSP
├── lean/            # Lean 4 learning: lake project + VSCodium extension
├── japanese/        # language-learning notes
├── category.yaml    # machine-readable index of the folders above
└── README.md
```

- **`demo/`** — finished-ish demos, each with its own README or notes.
- **Topic folders** (`cpp/`, `lean/`, ...) — ongoing learning material, usually
  one toolchain per folder, each self-contained.

Each folder documents its own setup or intent. `category.yaml` lists every
folder with a short description so the tree is discoverable without reading
each README.

---

## 🚀 Getting Started

Clone the repository:

```bash
git clone https://github.com/meashgrey/playground.git
cd playground
```

Then navigate into any subdirectory and follow its local README or comments.

A quick tour:

| Folder | What it is | Enter it with |
| --- | --- | --- |
| `demo/emoji-steg` | Browser steganography toy (hide text in emoji) | open `index.html` |
| `demo/virtual-screening` | YTHDF1 virtual screening pipeline (Python + uv) | see its README |
| `cpp` | C++26 sandbox: xmake, clang, clice completion | `nix develop` then `xmake` |
| `lean` | Lean 4 sandbox: lake, Lean 4 VSCodium extension | `nix develop` then `lake build` |
| `japanese` | vocabulary / grammar notes | read the markdown |

---

## 🫟 Notes

* Code quality varies by design
* APIs and interfaces may change or break
* Some experiments may be incomplete or abandoned

---

## 📄 License

Unless stated otherwise in a subdirectory, this repository is licensed under
the **MIT License**.

---

## 🙌 Acknowledgements

Inspired by curiosity and the need for a safe place to break things.
