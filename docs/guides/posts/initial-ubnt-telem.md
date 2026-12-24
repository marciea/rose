---
authors: 
  - marciea
date: 2026-12-16
---

# Basic Linux Telemetry
<!-- more -->
## Environment:

**Host**: `virt-home-srv-ubnt-01`

**OS**: Ubuntu 24.04.05 LTS (Noble Numbat)

## Configuration

The Linux VM records every program execution (auditd), authentication (`auth.log` and journald)

After OS install: 
```bash
sudo timedatectl set-timezone UTC
sudo apt -y update && sudo apt -y upgrade
sudo apt install -y openssh-server audid audispd-plugins curl
```

**NTP**: set `NTP=10.0.30.1` in `/etc/systemd/timesyncd.conf`, then `sudo systemctl restart systemd-timesyncd`.

Snapshot: `pre-telemetry`

## First rule

>[!quote] Quote from [RH, CH.11 "Auditing the System"](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/8/html/security_hardening/auditing-the-system_security-hardening)
>Although Audit does not provide additional security to your system, you can use it to discover violations of security policies on your system. Then, you can prevent future such violations by configuring additional security measures such as SELinux.


Check if auditd is running
```bash
systemctl status auditd
sudo auditctl -l      # "No rules" should show
```

Entered root bash using `sudo -i`

Made `/etc/audi/rules.d/10-exec.rules`
```bash
## Record execve calls associated with logged-in user accounts
## for both 64-bit and 32-bit system-call tables
-a always,exit -F arch=b64 -S execve -F auid>=1000 -F auid!=unset -k exec
-a always,exit -F arch=b32 -S execve -F auid>=1000 -F auid!=unset -k exec
```

- `-a always,exit` tells Audit to record matching system calls when they complete.
- `-F arch=b64` and `-F arch=b32` select the 64-bit and 32-bit system-call tables. Separate rules cover native 64-bit programs and 32-bit compatibility programs.
- `-S execve` matches the `execve` system call, which programs use to start a new executable.
- `-F auid>=1000` limits matches to login UIDs at or above 1000. This is a common threshold for regular user accounts, but check your system’s `UID_MIN` setting because distributions can differ.
- `-F auid!=unset` excludes processes without a recorded login UID.
- `-k exec` adds the search key `exec` to matching audit events; you can use it to find them with `ausearch -k exec`.

This is an approximation of “interactive users,” not a strict check for an interactive terminal. Commands launched from a user’s session may still match when run in the background, and sessions may be missed if login-UID tracking isn’t configured. The filter uses the login UID, which generally remains associated with the original user even when they use `sudo`; it does not filter by the process’s current effective user.

The rules can still generate substantial log volume, depending on how often those users’ processes start programs. They match `execve`, not the separate `execveat` system call.

### Testing

```bash
whoami
sudo ausearch -k exec -i -ts recent | tail -n 40     # -i makes numeric fields readable
sudo ausearch -k exec -ts recent --raw | tail -n 10  # the raw form 
```

### Records


| Record      | What it contains                                                                                                |
| ----------- | --------------------------------------------------------------------------------------------------------------- |
| `SYSCALL`   | who and what: `auid` (the original login user, kept across sudo), `uid`/`euid`, `exe`, `ppid`, `pid`, `success` |
| `EXECVE`    | the arguments: `argc`, `a0`, `a1`, … (hex when they contain spaces or special characters)                       |
| `CWD`       | the working directory                                                                                           |
| `PATH`      | the files involved, with inode and mode                                                                         |
| `PROCTITLE` | the full command line, hex-encoded                                                                              

### Prevent overfill on these logs

In `/etc/audit/auditd.conf`:
```
max_log_file = 50
num_logs = 10
max_log_file_action = ROTATE
```

Then `sudo systemctl restart auditd`.
