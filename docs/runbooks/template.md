# Runbook template

This works great in obsidian since it can use templates: Copy this file, name it `<system>-<symptom>.md`, and fill in each section. Feeling free to delete any section that does not apply. 

---

# Runbook: short description of the problem

| **Status**        | Draft or Verified                |
| ----------------- | -------------------------------- |
| **Last occurred** | YYYY-MM-DD                       |
| **Last tested**   | YYYY-MM-DD                       |
| **Applies to**    | Hosts, services or versions      |
| **Severity**      | What breaks if this is not fixed |

## Symptoms

**Exact** error messages, what stopped working, and when it started.

## Impact

What is and isn't affected.

## Diagnosis

Numbered checks, most likely first. Each check says what a good result and a bad result look like.

## Fix

Numbered steps. Include the exact commands or menu paths.

## Verify

How to confirm it is really fixed, not just "quiet".

## Root cause

Self-explanatory

## Prevention

What changes so it does not happen again: a backup step, a check before applying, a monitor, a documented default, something that'll help.

## Related

Links to the work-log entry, architecture pages and decisions.
