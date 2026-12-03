# Hacking — Security Roadmap

A hands-on path from first terminal commands to a full offensive-security lab.
This is the long-form reference for the **Hacking — Security** track in the
Sass launcher (`Learn → My Learning → Hacking — Security`).

Progress lives in the launcher, not in this file. Open this file from the
track's **Open reference** row, or edit it freely — it is a document, not state.

> **Scope and legality.** Only test systems you own, or labs that explicitly
> authorise you: TryHackMe, Hack The Box, PortSwigger Web Security Academy,
> OverTheWire, your own VMs and Docker networks. Never scan or attack a network
> you do not control. Record consent when working with a client.

---

## How to use this roadmap

- Work top to bottom. Each stage assumes the previous one.
- One stage = one launcher item. Tick it in the launcher when you can do the
  **Deliverable** without looking it up.
- Keep a lab journal (`~/notes/security/`). Write down commands, screenshots,
  and what failed. Interviewers ask about failures, not successes.
- Prefer one deep lab over ten shallow ones. Finish the write-up.
- Re-do a stage after a month. Speed matters; recognition matters more.

### Suggested cadence

| Weeks | Focus |
| --- | --- |
| 1–3 | Linux, networking, recon |
| 4–7 | Web fundamentals, Burp, OWASP |
| 8–10 | Tooling, privilege escalation |
| 11–13 | Windows/AD, scripting |
| 14–16 | CTFs, reporting, blue team, capstone |

---

## Stage map

| # | Stage | Launcher id |
| --- | --- | --- |
| 1 | Linux CLI, files & permissions | `linux` |
| 2 | TCP/IP, DNS, HTTP basics | `network` |
| 3 | Recon & enumeration | `recon` |
| 4 | Web: requests, cookies, auth | `web` |
| 5 | Burp Suite fundamentals | `burp` |
| 6 | OWASP Top 10 | `owasp` |
| 7 | Wireshark, tcpdump, netcat | `tools` |
| 8 | Linux privilege escalation | `privesc` |
| 9 | Windows & Active Directory basics | `windows` |
| 10 | Python/Bash for security automation | `scripting` |
| 11 | Complete 3 beginner CTF rooms | `ctf` |
| 12 | Write a vulnerability report | `report` |
| 13 | Hardening & detection basics | `blue` |
| 14 | Capstone: full lab walkthrough | `capstone` |

---

## 1. Linux CLI, files & permissions

**Goal:** move around, inspect, and modify a Linux box without a GUI.

Learn:
- Filesystem layout: `/etc`, `/var`, `/usr`, `/home`, `/tmp`
- `ls`, `find`, `grep`, `sed`, `awk`, `xargs`, `cut`, `sort`, `uniq`
- Permissions: `rwx`, octal, `chmod`, `chown`, `umask`, setuid/setgid, sticky bit
- Process and service basics: `ps`, `top`, `systemctl`, `journalctl`, `ss -tulpn`
- Users, groups, `sudo`, SSH keys, `~/.ssh/config`
- Pipes, redirection, `tee`, exit codes, `&&` / `||`

Practice:
- OverTheWire **Bandit** levels 0–20.
- Create a local user, give it a sudo rule, then remove it.
- Find every setuid binary on your machine and explain why each is setuid.

Deliverable: a one-page cheat sheet in your own words, and Bandit 0–20 solved.

Resource: <https://overthewire.org/wargames/bandit/>

---

## 2. TCP/IP, DNS, HTTP basics

**Goal:** explain what happens between typing a URL and seeing a page.

Learn:
- OSI vs TCP/IP, encapsulation, ports, sockets
- TCP handshake, UDP, ICMP, NAT, routing tables
- DNS: records (A, AAAA, CNAME, MX, TXT, NS), recursion, resolvers
- HTTP: methods, status codes, headers, cookies, TLS handshake, HTTP/2
- Subnetting: CIDR, private ranges, default gateway
- Reading a packet capture without panic

Practice:
- `dig`, `host`, `nslookup` against your own domains and public resolvers
- `curl -v` every method against `httpbin.org`
- `traceroute` / `mtr` to a host you own; explain each hop
- Capture your own HTTP traffic with Wireshark; follow one TCP stream

Deliverable: diagram of a request from browser → DNS → TCP → TLS → HTTP → response.

Resource: <https://www.cloudflare.com/learning/>

---

## 3. Recon & enumeration (nmap, DNS)

**Goal:** map a lab network before touching anything.

Learn:
- Passive recon: WHOIS, DNS history, certificate transparency, Shodan
- Active recon: host discovery, port scanning, service/version detection, NSE
- `nmap` timing templates, UDP vs TCP scans, output formats (`-oA`)
- Web enumeration: directories, vhosts, parameters (`ffuf`, `gobuster`)
- Scope discipline: stay inside the authorised range

Practice:
- Scan your own Docker lab: `nmap -sV -sC -oA lab 172.20.0.0/24`
- Enumerate a local web server with `ffuf` using a small wordlist
- Build an asset inventory table: host, ports, service, version, notes

Deliverable: an inventory of a 3-host lab with screenshots and open questions.

Resource: <https://tryhackme.com/module/network-security>

---

## 4. Web: requests, cookies, auth

**Goal:** read and reason about a web request like an attacker.

Learn:
- Request/response anatomy; parameters, JSON, form bodies
- Cookies, sessions, `HttpOnly`, `Secure`, `SameSite`
- Authentication vs authorisation; IDOR, broken access control
- CORS, CSRF, clickjacking basics
- Same-origin policy and why it matters

Practice:
- PortSwigger Academy: **Authentication**, **Access control** labs
- Intercept and replay a login request with Burp Repeater
- Change an object id and observe authorisation behaviour in a lab
- Write down every input the app trusts

Deliverable: a request/response walkthrough of one login flow, annotated.

Resource: <https://portswigger.net/web-security>

---

## 5. Burp Suite fundamentals

**Goal:** use Burp as a daily driver, not a demo tool.

Learn:
- Proxy setup, CA certificate, scope, intercept on/off
- Repeater, Intruder (attack types), Decoder, Comparer
- Target site map, filtering, search
- Scanner (where licensed) and manual testing discipline
- Saving and restoring project state

Practice:
- Complete the PortSwigger **Burp Suite** learning path
- Replay and fuzz one parameter with Intruder (Sniper)
- Use Decoder to decode a JWT; explain header/payload/signature
- Configure scope so out-of-scope traffic is never captured

Deliverable: a Burp project file plus a short note on each tool you used.

Resource: <https://portswigger.net/web-security/getting-started>

---

## 6. OWASP Top 10

**Goal:** recognise and explain the ten most common web risk classes.

Learn:
- Broken access control, cryptographic failures, injection
- Insecure design, security misconfiguration
- Vulnerable/outdated components, identification/auth failures
- Software/data integrity failures, logging/monitoring failures, SSRF
- How to map a finding to a category without forcing it

Practice:
- One PortSwigger lab per category (minimum)
- Build a table: category → example → impact → fix
- Reproduce one finding end to end in a lab and write the fix

Deliverable: a Top-10 matrix in your notes with a real lab example per row.

Resource: <https://owasp.org/www-project-top-ten/>

---

## 7. Wireshark, tcpdump, netcat

**Goal:** see and shape traffic on a network you control.

Learn:
- Capture filters vs display filters
- Following TCP/UDP streams, TLS metadata (not decryption)
- `tcpdump` on the CLI, writing/reading pcap
- `nc` for banners, simple listeners, file transfer in a lab
- Spotting cleartext credentials and unusual ports

Practice:
- Capture a login to a local lab app over HTTP; extract the credentials
- Use `tcpdump -w` then analyse the pcap in Wireshark
- Build a two-container lab and transfer a file with `nc`
- Identify the top talkers in a capture

Deliverable: a pcap plus a one-page analysis of what happened.

Resource: <https://tryhackme.com/module/network-security>

---

## 8. Linux privilege escalation

**Goal:** go from a low-privilege shell to root in a lab, methodically.

Learn:
- Enumeration: `id`, `sudo -l`, SUID/SGID, capabilities, cron, services
- Writable files and PATH hijacks
- Kernel and package versions (only exploit in a lab)
- Credential discovery: history, configs, environment, SSH keys
- `linPEAS` / `pspy` as aids, not answers

Practice:
- TryHackMe **Linux Privilege Escalation** room
- Complete 3 easy Linux boxes; document the exact escalation path
- Build a checklist you can run in under five minutes

Deliverable: a privesc checklist plus three lab write-ups with root proof.

Resource: <https://tryhackme.com/module/linux-privilege-escalation>

---

## 9. Windows & Active Directory basics

**Goal:** understand the identity layer most companies actually run.

Learn:
- Windows users, groups, services, registry, PowerShell basics
- AD: domains, OUs, users, computers, groups, GPOs
- Kerberos and NTLM at a conceptual level
- Common lab attacks: password spraying, Kerberoasting, ACL abuse
- Defensive telemetry: Event IDs worth knowing

Practice:
- TryHackMe **Windows Fundamentals** and **Active Directory** basics
- Enumerate a lab domain with `BloodHound` (authorised lab only)
- Map one attack path and one mitigation
- Write down the logs that would have caught it

Deliverable: an AD lab diagram plus one attack path with detection notes.

Resource: <https://tryhackme.com/module/windows-fundamentals>

---

## 10. Python/Bash for security automation

**Goal:** stop repeating manual work; make small, reliable tools.

Learn:
- Python: files, `requests`, `argparse`, `subprocess`, JSON, error handling
- Bash: strict mode, functions, quoting, `trap`
- Parsing tool output (`nmap -oX`, JSON APIs)
- Rate limiting, logging, resumability
- Packaging a script so future-you can run it

Practice:
- Write a recon wrapper that runs `nmap` and writes a JSON summary
- Write a log parser that flags failed logins
- Add `--help`, sensible defaults, and a dry-run mode
- Test against your own lab only

Deliverable: two small tools in a git repo with a README.

Resource: <https://automatetheboringstuff.com/>

---

## 11. Complete 3 beginner CTF rooms

**Goal:** perform under time pressure without a walkthrough.

Learn:
- Reading a room brief and defining scope
- Note-taking that survives a context switch
- Time-boxing: when to pivot vs persist
- Asking for a hint strategically

Practice:
- Three beginner rooms on TryHackMe (different categories)
- No walkthrough until 45 minutes of genuine attempts
- After each: write what you missed and the one command you will remember

Deliverable: three write-ups with screenshots and a "what I'd do faster" note.

Resource: <https://tryhackme.com/hacktivities>

---

## 12. Write a vulnerability report

**Goal:** communicate a finding so a developer can fix it.

Learn:
- Title, severity, affected asset, summary
- Reproduction steps that a stranger can follow
- Impact in business terms, not jargon
- Evidence: requests, responses, screenshots, timestamps
- Remediation and verification steps
- CVSS basics; when a score helps and when it distracts

Practice:
- Take one lab finding and write it as a client-ready report
- Have someone else reproduce it from your steps alone
- Rewrite the summary in one sentence for a non-technical reader

Deliverable: one polished report (Markdown or PDF) with evidence.

Resource: <https://www.hackerone.com/vulnerability-management/report>

---

## 13. Hardening & detection basics

**Goal:** switch sides and defend the same lab.

Learn:
- Baseline hardening: updates, SSH, firewall, least privilege, sudo
- Logging: `journald`, auditd, web/proxy logs, Windows Event Log
- Detection ideas: failed logins, new users, unusual processes, egress
- Backups, snapshots, and recovery testing
- Reading a detection rule and explaining false positives

Practice:
- Harden one of your own lab hosts; document before/after
- Write three detection queries for attacks you performed earlier
- Run a small incident exercise: detect, contain, document

Deliverable: a hardening checklist plus three working detection queries.

Resource: <https://tryhackme.com/module/cyber-defence>

---

## 14. Capstone: full lab walkthrough

**Goal:** one complete engagement, from scope to report, on your own lab.

Structure:
1. Scope and rules of engagement (written by you)
2. Recon and inventory
3. Vulnerability discovery and validation
4. Exploitation (only what is in scope)
5. Privilege escalation
6. Post-exploitation notes and cleanup
7. Report with evidence and remediation
8. Retrospective: what you would change

Constraints:
- No walkthroughs.
- Time-box: 8–12 hours across several sessions.
- Keep an activity log with timestamps.
- End with a debrief you would be comfortable showing an employer.

Deliverable: a complete engagement folder: scope, notes, evidence, report.

Resource: <https://tryhackme.com/module/offensive-security-introduction>

---

## After the roadmap

Pick one direction and go deeper:

- **Web/AppSec:** PortSwigger Academy full paths, bug bounty (in-scope only)
- **Infrastructure/AD:** Hack The Box Pro Labs, CRTP-style labs
- **Blue team:** detection engineering, SIEM labs, threat hunting
- **Cloud:** AWS/Azure security labs, IAM misconfiguration practice

Keep the journal. Keep the reports. They are your portfolio.
