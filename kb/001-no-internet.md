# KB-001: Computer has no internet access

**Reported symptom:** "My internet is down" or "the system won't open".

## Ask before touching anything

1. Is it only this machine, or are nearby coworkers offline too?
2. Did it stop suddenly, or after a change (new desk, cable, update)?
3. Does nothing open, or only one specific site or system?

If the whole network is down, the problem is not on this machine: escalate to whoever manages the internet link or router.

## Diagnosis

Run `windows/network-diagnostics.ps1` (or `linux/diagnostics.sh`). The test works from the inside out, and the first failure points to the cause:

| First failure | Likely cause | Fix |
|---|---|---|
| Network adapter | Loose cable, Wi-Fi off or adapter disabled | Reconnect the cable, try another switch port, enable the adapter |
| Adapter with IP `169.254.x.x` | The machine got no address from DHCP | `ipconfig /release` and `ipconfig /renew`; if it persists, test the cable and port |
| Gateway | Router or switch not responding | Check whether other machines on the same network respond; escalate |
| DNS | Wrong DNS server, or the server is down | `ipconfig /flushdns`; check the DNS set on the adapter |
| Internet | Blocked by a firewall or proxy, or the provider's link is down | Try another site; escalate with the script output |

## What to log in the ticket

- Script output (which step failed).
- Whether one machine or several are affected.
- What has already been tried.

## When to escalate

The gateway fails on more than one machine, or the internet step fails while the other three work.
