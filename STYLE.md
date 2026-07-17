# STYLE.md — Lesson Design Guide

Every module file follows the **same visual + structural template** so the whole
course reads consistently. Copy this skeleton for new modules.

## Module skeleton

```markdown
# Module NN.X — <Title>

🎯 **Learning Objective**
One or two sentences: what the reader will be able to do after this lesson.

---

📖 **Theory**
Plain-language explanation. Short paragraphs. Use code blocks for anything runnable.

💡 **Analogy**
A real-world metaphor that makes the concept click (e.g. nginx = a smart receptionist
routing visitors to the right office).

✍️ **Code Example**
```nginx
# minimal, correct, commented
```

🧪 **Exercise**
A small task the reader must do (write/modify a config).

✅ **Check Your Understanding**
3–5 quick questions (no answers here — they're for self-check).

📝 **Teacher's Notes**
How to explain this to a beginner; common misconceptions; a hook question to ask.

---
⬅️ **Prev:** [link](./prev.md)
➡️ **Next:** [link](./next.md)
```

## Visual conventions
- **Emoji section anchors** (🎯 📖 💡 ✍️ 🧪 ✅ 📝) — instant scannability.
- **Bold labels** for the objective and key terms on first use.
- **`---` horizontal rules** separate major sections.
- **Fenced code blocks** with a language tag (`nginx`, `bash`, `yaml`, `text`).
- **Prev/Next footer** on every module for navigation.

## Practice-file conventions (`practice/NN-*-practice.sh`)
- Every line is commented (this is teaching material).
- Split into **Part 1 (worked example)** and **Part 2 (YOUR TURN)**.
- Always runnable with `bash file.sh` and exits 0.
- The script writes the relevant `nginx.conf` snippets (and any Dockerfile/compose) into a
  temp dir via `mktemp -d` so nothing is left in the repo. Then, **only if `nginx` is
  installed**, it validates the config with `nginx -t -c <tempfile>` (or copies into a temp
  tree and tests). If `nginx` is NOT installed, it prints the generated config with a
  friendly note. Either way the script must exit 0.
- Keep the generated nginx config realistic and correct (real directives, `server`/`location`
  blocks, `proxy_pass`, headers, etc.).
- Use `command -v nginx` to guard any nginx invocation; never modify the system config.

## Tone
Encouraging, plain, student-to-student. No gatekeeping, no unexplained jargon.
