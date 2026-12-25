# KB-002: Printer won't print (stuck queue)

**Reported symptom:** "I hit print and nothing comes out", with documents sitting in the queue.

## Ask before touching anything

1. Is the printer on, loaded with paper and showing no error light?
2. Is it a USB printer, a network printer or one shared by another computer?
3. Can other users print to it?

## Most common cause

A failed document gets stuck at the front of the queue and blocks everything behind it.

## Fix

1. Open the printer queue and cancel all documents.
2. If the documents don't leave the queue, restart the print service from PowerShell running as administrator:

   ```powershell
   Stop-Service Spooler -Force
   Remove-Item "$env:SystemRoot\System32\spool\PRINTERS\*" -Force
   Start-Service Spooler
   ```

   The second command deletes pending jobs for **every** printer on the machine. Warn the user that they will need to print again.
3. Print a test page.

## If that doesn't fix it

| Situation | Check |
|---|---|
| Network printer shows as offline | Whether the printer's IP answers ping and hasn't changed |
| Only one user can't print | That user's default printer and the driver installed on their machine |
| Blank pages or strange characters | Wrong driver: reinstall the driver for the exact model |

## What to log in the ticket

Printer model, connection type, how many users were affected and which step fixed it.
