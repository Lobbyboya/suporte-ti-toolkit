# KB-003: Slow computer

**Reported symptom:** "My computer keeps freezing" or "the system takes forever to open".

## Ask before touching anything

1. Is it slow all the time or only in one program?
2. Since when? Was anything installed or updated around then?
3. When was the machine last restarted (actually restarted, not just the screen turned off)?

## Diagnosis

Run `windows/machine-summary.ps1`. The script flags the three most common causes with `WARNING`:

| Warning | Cause | Fix |
|---|---|---|
| On for 7 days or more | Programs and updates piling up without a restart | Restart and test again before anything else |
| Memory at 90% or more | One program using too much, or too many tabs and programs open | Close what is at the top of the list; if it is always the same program, open a ticket about it |
| Disk with less than 10% free | Not enough room for the system to work | Windows Disk Cleanup; empty the Recycle Bin and Downloads folder together with the user |

## If there are no warnings

- In Task Manager, open the Startup tab and check what starts with Windows.
- If only one server-based system is slow, the network may be the problem: see [KB-001](001-no-internet.md).

## What to log in the ticket

The script output (`-Save` creates a file to attach), what was done and whether the slowness came back.

## When to escalate

It is still slow with plenty of free memory and disk after a fresh restart: it could be a failing disk or hardware that is too weak for the job.
