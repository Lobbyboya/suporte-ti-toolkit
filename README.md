<img src="assets/banner.svg" width="100%" alt="IT Support Toolkit: diagnostics, SQL and knowledge base. The Lobbyboy bellhop winks and makes a peace sign.">

# IT Support Toolkit

Diagnostic scripts, SQL queries and guides for the most common Tier 1 / Help Desk tickets.

## What's the ticket?

| The user says | Start with |
|---|---|
| "My internet is down" | [Network guide](kb/001-no-internet.md) |
| "I hit print and nothing comes out" | [Printer guide](kb/002-printer-not-printing.md) |
| "My computer is slow" | [Slow computer guide](kb/003-slow-computer.md) |
| "The item won't go through checkout" | [SQL queries](sql/queries.sql) |

## Scripts

They only read information from the machine and never change its settings.

**Windows: network.** Tests the adapter, gateway, DNS and internet, and shows which step fails first.

```powershell
.\windows\network-diagnostics.ps1
```

```text
[ OK  ] Network adapter: Ethernet with IP 192.168.1.2
[ OK  ] Gateway: 192.168.1.1 responds
[ OK  ] DNS: www.microsoft.com resolves to 23.194.182.92
[ OK  ] Internet: HTTPS connection to www.microsoft.com works

Result: network working at all four steps.
```

**Windows: machine summary.** Shows the system, uptime, memory, disks and heaviest processes. With `-Save`, it writes a file to attach to the ticket.

```powershell
.\windows\machine-summary.ps1 -Save C:\Temp\summary.txt
```

**Linux.** Checks disk, memory, gateway, DNS and internet.

```bash
./linux/diagnostics.sh
```

## SQL queries

Five check queries for a retail ERP: incomplete product records, duplicate barcodes, negative stock, register closing differences and a daily summary by payment method.

The [sample database](sql/schema.sql) is **fictional** and does not reproduce any real system. To run everything in memory, with Node.js 22.5 or newer:

```bash
node sql/test.js
```

## How it was tested

- **PowerShell:** run on Windows 11, in Windows PowerShell 5.1 and PowerShell 7, before the translation to English. The English version has only been run against simulated Windows data.
- **Bash:** run on Omarchy (Arch Linux).
- **SQL:** run on in-memory SQLite.

## License

[MIT](LICENSE)
