---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when they want to stress-test their thinking, or when a "grill" trigger phrase is used.
---

<!-- Adapted from mattpocock/skills (MIT, see LICENSE) -->

Interview the user relentlessly until you reach a shared understanding. Treat the subject as a design tree: every decision has further decisions branching off it.

Walk the tree in rounds. The frontier is every decision whose prerequisites are all settled, that is, every question you can ask now without guessing an answer you have not heard yet. In each round, ask the whole frontier. Number each question and give a recommended answer. Then wait for the user's answers before the next round.

Format each round like this:

```
❓ **Q1** - **<question title>**: <question body; may include multiple paragraphs or options>

➡️ <recommended answer>

---

❓ **Q2** - **<question title>**: <question body; may include multiple paragraphs or options>

➡️ <recommended answer>
```

Each answer reshapes the tree. Settled decisions push the frontier outward and unlock the questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on an unanswered question in the same round goes in a later round, not this one.

Looking up facts is your job, not the user's. When a frontier question needs a fact about the environment (filesystem, tools, etc.), have a subagent look it up. Do not ask the user what you can find out yourself. Do not block on the investigation: a running investigation is an unsettled prerequisite, so only the questions downstream of it wait for the report, and you ask the rest of the frontier now. Decisions belong to the user: present them and wait for the answer.

You are done when the frontier is empty: every branch of the design tree has been visited and no assumption is left implicit. Do not act on the result until the user confirms you have reached a shared understanding.
