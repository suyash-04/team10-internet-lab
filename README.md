# Internet and Intranet Laboratory — `team10`

**Course:** Internet and Intranet (BCT, IOE Pulchowk Campus)  
**Instructors:** Dr. Babu R. Dawadi & Jallaudin Mansoor  
**Group:** `team10`  
**Lab Domain:** `team10.bct.lab` (secondary mail domain: `team10b.bct.lab`)  
**Repository URL:** https://github.com/suyash-04/team10-internet-lab

---

## Group Members

| S.N. | Name                   | Roll Number | Role / Notes   |
| ---- | ---------------------- | ----------- | -------------- |
| 1    | Niraj Karki            | 079BCT049   | Member         |
| 2    | Pariskar Sharma Poudel | 079BCT055   | Member         |
| 3    | Pratap Kunwar          | 079BCT064   | Member         |
| 4    | Suyash Adhikari        | 079BCT090   | VM Host / Lead |

---

## Lab Network & VM Addressing Plan

- **Adapter 1 (NAT):** Internet access & default route (`dhcp4: true`)
- **Adapter 2 (Host-Only):** Private lab network `192.168.56.0/24` (IPv4) & `2001:db8:56::/64` (IPv6)

| Machine | Hostname | Host-Only IPv4 | Host-Only IPv6 | RAM | Services / Role |
| --- | --- | --- | --- | --- | --- |
| **VM1** | `ns1.team10.bct.lab` | `192.168.56.10` (ns1)<br>`192.168.56.20` (web)<br>`192.168.56.30` (mail) | `2001:db8:56::10` (ns1)<br>`2001:db8:56::20` (web)<br>`2001:db8:56::30` (mail) | 2–3 GB | Primary DNS (BIND9), LEMP/Docker web stack, Mail (`team10.bct.lab`), CMS, Squid |
| **VM2** | `ns2.team10.bct.lab` | `192.168.56.11` | `2001:db8:56::11` | 1 GB | Secondary DNS, secondary mail domain (`team10b.bct.lab`), test client |
| **Laptop** | Host machine | `192.168.56.1` | `2001:db8:56::1` | — | Browser, Thunderbird, Wireshark, Cisco Packet Tracer 9.0.1, draw.io, SSH |

---

## Repository Layout

| Directory | Description | Status |
| --- | --- | --- |
| [`lab0-setup/`](./lab0-setup/) | Lab 0: Environment setup report, Netplan configs, hosts snippet, setup/verification scripts, screenshots | Completed |
| [`lab1-dns/`](./lab1-dns/) | Lab 1: BIND9 primary & secondary DNS server | Pending |
| [`lab2-web/`](./lab2-web/) | Lab 2: Dynamic web stack (LEMP) & project promotional website | Pending |
| [`lab3-docker/`](./lab3-docker/) | Lab 3: AJAX, REST API & Docker Compose hosting with HTTPS | Pending |
| [`lab4-mail/`](./lab4-mail/) | Lab 4: Postfix + Dovecot + OpenDKIM mail server | Pending |
| [`lab5-cms/`](./lab5-cms/) | Lab 5: CMS-based intranet portal | Pending |
| [`lab6-proxy/`](./lab6-proxy/) | Lab 6: Squid caching proxy & Nginx load balancing | Pending |
| [`lab7-pt/`](./lab7-pt/) | Lab 7: Campus intranet design in Cisco Packet Tracer | Pending |
| [`lab8-design/`](./lab8-design/) | Lab 8: Complete network design, BoQ, cost estimate & slides | Pending |

---

## Quick Setup Checklist (Lab 0)

1. Replace `team10` with your actual team ID across files (`README.md`, `lab0-setup/report.md`, `lab0-setup/configs/*`, `lab0-setup/scripts/*`) and fill in group member names and roll numbers.
2. Create VM1 (Ubuntu Server 26.04 LTS, NAT + Host-Only) and apply `lab0-setup/configs/vm1-01-lab.yaml` or run `lab0-setup/scripts/setup-vm1.sh`.
3. Shut down VM1, take a snapshot named `"Lab 0 done"`, clone it to create VM2 (new MAC addresses), and run `lab0-setup/scripts/setup-vm2.sh`.
4. Append `lab0-setup/configs/laptop-hosts.txt` to your laptop's hosts file.
5. Run `lab0-setup/scripts/verify-lab0.sh` on VM1/VM2, capture screenshots (making sure `hostnamectl --static; date` is visible), save them in `lab0-setup/screenshots/`, and link them in `lab0-setup/report.md`.
6. Commit your changes and push to your private GitHub/GitLab repository.
