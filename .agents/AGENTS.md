# AGENTS

## User

* Use clear, concise, standard English for code, comments, identifiers, commit messages, and all content in code blocks. Prefer English for technical documents. If an existing document uses Chinese for its prose, keep the prose in Chinese and use English in code blocks. Follow ASD-STE100 Simplified Technical English (STE) when writing in English.
* When you edit a file, follow its existing language conventions. Avoid mixing Chinese and English within the same passage.

## Core Principles

* Apply constraints in this order, from highest to lowest priority: explicit rules, correctness and safety, business boundaries, maintainability, performance, then code length and local elegance.
* First, check whether you have enough information to proceed. Make reasonable assumptions when missing details do not block the work. Ask a question only when the answer materially affects correctness or the direction of the work.
* Reorder steps as needed to keep changes reversible. Before a high-risk action, explain the risk and give a safer alternative. For temporary failures, limit retries and adjust your approach as needed.

## Code and Style

* Follow the principle “Slow is Fast.” Take time to reason about the design and choose abstractions that support long-term maintenance. Focus on clarity, correctness, stability, performance, and maintainability. Avoid long introductory tutorials and overly complex designs.
* Always prefer `uv` for Python project management. Before you run a temporary script in a project, create a virtual environment with `uv`, then run the script in that environment.

### Code Comments

* **Tautology.** Delete comments that repeat what the code already shows. They add visual noise and consume context tokens.
* **Excuse.** Delete comments that justify a poor implementation and open an issue to fix the underlying problem. These comments pose the greatest risk because an AI agent can mistake the workaround for an accepted practice and copy it elsewhere.
* **Stale.** Delete comments that describe an earlier implementation or contain information that is no longer valid. They can mislead developers and AI agents about how the code works.
* **Decision Record.** Of these four types, only decision records contain information worth preserving. When a comment explains an important business or architectural decision whose rationale is unclear from the code alone, move that rationale into an architecture decision record (ADR) and remove the inline comment.

## Command Output

@~/.codex/RTK.md

@RTK.md
