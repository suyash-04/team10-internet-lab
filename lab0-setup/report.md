# Lab 0: Lab environment setup

**Group:** `team10` · **Members:** Niraj Karki (`079BCT049`), Pariskar Sharma Poudel (`079BCT055`), Pratap Kunwar (`079BCT064`), Suyash Adhikari (`079BCT090`) · **Date:** `<YYYY-MM-DD>`  
**Repository Link:** `<INSERT_GITHUB_OR_GITLAB_REPO_URL_HERE>`

---

## 1. Objective

After completing this lab, the group is able to:
1. Install VirtualBox (7.x) on a host laptop and provision two Ubuntu Server 26.04 LTS virtual machines (`VM1` and `VM2`) configured with both NAT and Host-Only network adapters.
2. Assign fixed dual-stack (IPv4 and IPv6) Host-Only addresses to each VM according to the lab addressing plan and access both VMs from the laptop over SSH.
3. Install the core tools required for subsequent labs: Docker Engine with Docker Compose v2 and `dig` (`bind9-dnsutils`) on `VM1`; Wireshark, Thunderbird, Cisco Packet Tracer 9.0.1, draw.io, Git, and VS Code on the laptop.
4. Initialize and structure the group Git repository that will store all lab configurations, scripts, diagrams, and reports.

---

## 2. Theory

To build and test multi-server network services (DNS, LEMP web stack, Dockerized apps, Mail, CMS, Proxy) safely without touching campus or ISP networks, the lab uses a **self-contained virtualized topology** on a single laptop.

- **Dual-Adapter Virtualization (NAT + Host-Only):** Each VM is attached to two virtual NICs. **Adapter 1 (NAT)** provides outbound Internet access and a default route so the VM can fetch OS updates and packages. **Adapter 2 (Host-Only)** connects `VM1`, `VM2`, and the host laptop on an isolated private subnet (`192.168.56.0/24` and `2001:db8:56::/64`) with no default gateway, ensuring deterministic, offline-capable communication for every lab.
- **Static Dual-Stack Addressing with Netplan:** Servers require predictable IP addresses so DNS records, reverse proxies, mail relays, and clients always find them at the same endpoints. Ubuntu Server configures networking declaratively via YAML files under `/etc/netplan/`. Using `2001:db8::/32` (the RFC 3849 IPv6 documentation prefix) allows safe dual-stack IPv6 testing on a closed lab network.
- **Containers vs. Virtual Machines:** A **Virtual Machine** virtualizes hardware via a hypervisor and runs a complete guest OS kernel, giving strong isolation at higher memory/disk overhead. A **Container** (Docker) shares the host Linux kernel and isolates processes with namespaces and cgroups, making web/database deployments fast, lightweight, and reproducible via Docker Compose v2.
- **Remote Administration & Host Firewall:** **OpenSSH** provides encrypted remote shell access from the laptop to headless server VMs. **UFW (Uncomplicated Firewall)** wraps `nftables`/`iptables` with a default-deny inbound policy; SSH (`OpenSSH`) must be explicitly permitted *before* enabling UFW to avoid locking out remote sessions.
- **Version Control & Snapshots:** **Git** tracks configuration history incrementally across team members (excluding secrets like `.env`), while **VM snapshots** provide instant rollback points before risky changes in later labs.

---

## 3. Setup

### 3.1 Network Topology & Architecture

```mermaid
flowchart LR
    Internet((Internet))
    Laptop["Laptop (Host)<br/>192.168.56.1<br/>2001:db8:56::1<br/>SSH, Browser, Wireshark,<br/>Thunderbird, Packet Tracer"]

    subgraph HostOnly["Host-Only Network (vboxnet0)<br/>192.168.56.0/24 & 2001:db8:56::/64"]
        VM1["VM1: ns1.team10.bct.lab<br/>enp0s8: .10 (ns1), .20 (web), .30 (mail)<br/>IPv6: ::10, ::20, ::30<br/>RAM: 2–3 GB | Docker, BIND9, Web, Mail"]
        VM2["VM2: ns2.team10.bct.lab<br/>enp0s8: .11 (ns2)<br/>IPv6: ::11<br/>RAM: 1 GB | Secondary DNS & Mail"]
    end

    Laptop <-->|Host-Only / SSH| VM1
    Laptop <-->|Host-Only / SSH| VM2
    VM1 <-->|Host-Only| VM2
    VM1 -->|Adapter 1: NAT / enp0s3| Internet
    VM2 -->|Adapter 1: NAT / enp0s3| Internet
```

### 3.2 Machine, Hostname, and IP Addressing Table

| Machine | Hostname | Adapter 1 (NAT) | Adapter 2 (Host-Only IPv4) | Adapter 2 (Host-Only IPv6) | RAM / Disk | Role |
| --- | --- | --- | --- | --- | --- | --- |
| **VM1** | `ns1.team10.bct.lab` | DHCP (`enp0s3`) | `192.168.56.10/24` (ns1)<br>`192.168.56.20/24` (web)<br>`192.168.56.30/24` (mail) | `2001:db8:56::10/64` (ns1)<br>`2001:db8:56::20/64` (web)<br>`2001:db8:56::30/64` (mail) | 2–3 GB / 30 GB | Primary DNS, Web/Docker, Mail, CMS, Squid |
| **VM2** | `ns2.team10.bct.lab` | DHCP (`enp0s3`) | `192.168.56.11/24` (ns2) | `2001:db8:56::11/64` (ns2) | 1 GB / 30 GB (clone) | Secondary DNS, Secondary Mail (`team10b.bct.lab`), test client |
| **Laptop** | Host OS | Host Internet | `192.168.56.1/24` | `2001:db8:56::1/64` | ≥ 8 GB RAM | SSH client, Browser, Wireshark, Thunderbird, Packet Tracer, draw.io |

### 3.3 Software Toolchain

| Component | Tool / Version | Installed On |
| --- | --- | --- |
| Hypervisor | VirtualBox 7.x (or KVM/VMware/UTM) | Laptop |
| Server OS | Ubuntu Server 26.04 LTS (24.04 LTS compatible) | VM1 & VM2 |
| Containers | Docker Engine + Docker Compose v2 (`docker compose`) | VM1 |
| Base CLI & DNS Tools | `git`, `curl`, `bind9-dnsutils` (`dig`), `net-tools`, `ufw`, `tree` | VM1 & VM2 |
| Client & Design Tools | Wireshark, Thunderbird, Cisco Packet Tracer 9.0.1, draw.io, Git, VS Code (Remote-SSH) | Laptop |

---

## 4. Procedure

### Step 1: Prepare Virtualization and Ubuntu Server ISO
- Enable hardware virtualization (`VT-x` / `AMD-V`) in the laptop's BIOS/UEFI, install VirtualBox 7.x, and download the Ubuntu Server 26.04 LTS ISO (ARM64 image on Apple Silicon).

### Step 2: Create VM1 and Configure Static Networking (Netplan)
- Create `VM1` (2 vCPU, 2–3 GB RAM, 30 GB disk) with **Adapter 1 = NAT** and **Adapter 2 = Host-Only Adapter (`vboxnet0`)**, and install Ubuntu Server with **OpenSSH server** enabled.
- Inspect the interface names inside VM1 before editing Netplan:
```bash
ip -br a  # Lists network interfaces and confirms NAT (enp0s3) and Host-Only (enp0s8) names
```
- Create `/etc/netplan/01-lab.yaml` (saved in this repo at [`configs/vm1-01-lab.yaml`](./configs/vm1-01-lab.yaml)):
```yaml
# /etc/netplan/01-lab.yaml (VM1) — configures DHCP on NAT and static dual-stack IPs on Host-Only
network:
  version: 2
  ethernets:
    enp0s3: # NAT: Internet and default route
      dhcp4: true
    enp0s8: # host-only: the lab network, no gateway
      addresses:
        - 192.168.56.10/24      # ns1
        - 192.168.56.20/24      # web
        - 192.168.56.30/24      # mail
        - 2001:db8:56::10/64    # ns1 (IPv6)
        - 2001:db8:56::20/64    # web (IPv6)
        - 2001:db8:56::30/64    # mail (IPv6)
      nameservers:
        addresses: [192.168.56.10, 2001:db8:56::10]
        search: [team10.bct.lab]
```
- Restrict permissions, safely test the Netplan configuration, and set VM1's FQDN hostname:
```bash
sudo chmod 600 /etc/netplan/01-lab.yaml            # Restricts Netplan file permissions to root as required by netplan
sudo netplan try                                   # Applies config with automatic rollback if confirmation times out
sudo hostnamectl set-hostname ns1.team10.bct.lab   # Sets VM1's static hostname to its lab FQDN
```

### Step 3: Update System and Install Base Tools
```bash
sudo apt update && sudo apt full-upgrade -y                         # Refreshes package lists and upgrades installed packages
sudo apt install -y git curl bind9-dnsutils net-tools ufw tree      # Installs Git, curl, dig, network utilities, firewall, and tree
```

### Step 4: Install Docker Engine and Docker Compose v2 on VM1
- Follow the official Docker Ubuntu repository installation (automated in [`scripts/setup-vm1.sh`](./scripts/setup-vm1.sh)), then grant the non-root user Docker access and verify:
```bash
sudo usermod -aG docker $USER     # Adds current user to the docker group (requires logout/login to take effect)
docker run --rm hello-world       # Verifies Docker Engine can pull and run containers
docker compose version            # Confirms Docker Compose v2 plugin is installed
```

### Step 5: Enable the Host Firewall (UFW)
```bash
sudo ufw allow OpenSSH            # Permits incoming TCP port 22 so SSH access is not dropped
sudo ufw enable                   # Activates the firewall with default-deny incoming policy
sudo ufw status verbose           # Displays active firewall rules and default policies
```

### Step 6: Create the Group Git Repository
- Create the repository directory layout and push it to a private GitHub or GitLab repository:
```text
team10-internet-lab/
├── lab0-setup/    ├── lab5-cms/
├── lab1-dns/      ├── lab6-proxy/
├── lab2-web/      ├── lab7-pt/
├── lab3-docker/   ├── lab8-design/
├── lab4-mail/     └── README.md (members, roll numbers, VM IP, domain)
```

### Step 7: Snapshot VM1 and Clone to Create VM2
- Shut down `VM1`, take a VirtualBox snapshot named **`Lab 0 done`**, and create a **Full Clone** (`VM2`) with **Generate new MAC addresses for all network adapters** enabled and RAM set to **1 GB**.
- Boot `VM2`, apply [`configs/vm2-01-lab.yaml`](./configs/vm2-01-lab.yaml) (`192.168.56.11/24` and `2001:db8:56::11/64`), and make VM2's identity unique (automated in [`scripts/setup-vm2.sh`](./scripts/setup-vm2.sh)):
```bash
sudo hostnamectl set-hostname ns2.team10.bct.lab                       # Sets VM2's static hostname
sudo rm /etc/machine-id && sudo systemd-machine-id-setup               # Generates a unique systemd machine-id for the clone
sudo rm /etc/ssh/ssh_host_* && sudo dpkg-reconfigure openssh-server    # Regenerates unique SSH host keys for VM2
```

### Step 8: Configure Laptop Hosts File
- Append [`configs/laptop-hosts.txt`](./configs/laptop-hosts.txt) to `/etc/hosts` (Linux/macOS) or `C:\Windows\System32\drivers\etc\hosts` (Windows as Administrator) so the laptop resolves lab hostnames before Lab 1 DNS is configured:
```text
192.168.56.10 ns1.team10.bct.lab
192.168.56.20 www.team10.bct.lab web.team10.bct.lab intranet.team10.bct.lab
192.168.56.30 mail.team10.bct.lab
192.168.56.11 ns2.team10.bct.lab mail.team10b.bct.lab
2001:db8:56::10 ns1.team10.bct.lab
2001:db8:56::20 www.team10.bct.lab web.team10.bct.lab intranet.team10.bct.lab
2001:db8:56::30 mail.team10.bct.lab
2001:db8:56::11 ns2.team10.bct.lab mail.team10b.bct.lab
```

### Step 9: Install Client Tools on the Laptop
- Install **Wireshark**, **Thunderbird**, **Cisco Packet Tracer 9.0.1** (via Cisco NetAcad), **draw.io desktop**, **Git**, and optionally **VS Code** with the **Remote-SSH** extension.

---

## 5. Results

> **Reminder (Lab Rules):** Every screenshot must show a terminal with `hostnamectl --static; date` visible. You can run [`scripts/verify-lab0.sh`](./scripts/verify-lab0.sh) inside VM1/VM2 to print the required header and verification outputs together.

### 5.1 Verification Checklist (Section 0.2)

| Check | Command | Expected Output | Status |
| --- | --- | --- | --- |
| Addresses | `ip -br a` on VM1 | NAT address (`enp0s3`) + `.10`, `.20`, `.30` and `::10`, `::20`, `::30` on Host-Only (`enp0s8`) | `[ ] Pending SS` |
| Internet from VM | `ping -c2 ubuntu.com` | 2 replies received through NAT | `[ ] Pending SS` |
| Laptop ↔ VMs | `ssh user@192.168.56.10` and `ssh user@192.168.56.11` | Both SSH logins succeed | `[ ] Pending SS` |
| VM1 ↔ VM2 | `ping -c2 192.168.56.11` from VM1 | 2 replies received over Host-Only | `[ ] Pending SS` |
| Docker | `docker run --rm hello-world` & `docker compose version` | `"Hello from Docker!"` and Docker Compose v2 version | `[ ] Pending SS` |
| Firewall | `sudo ufw status` | `Status: active`, `OpenSSH ALLOW` | `[ ] Pending SS` |
| Snapshot | VirtualBox snapshot list | One snapshot named `"Lab 0 done"` | `[ ] Pending SS` |

### 5.2 Deliverables & Screenshots (Insert Own Proofs Here)

- **Repository Link:** `<INSERT_GITHUB_OR_GITLAB_REPO_URL_HERE>`
- **Screen Recording (3–5 min narrated walkthrough):** `<INSERT_RECORDING_LINK_OR_PATH_HERE>`

#### Screenshot 1: VM1 `hostnamectl --static; date`, `ip -br a`, `docker compose version`, and `sudo ufw status`
<!-- Save your screenshot in lab0-setup/screenshots/vm1-verification.png and uncomment below -->
`[PLACEHOLDER: Insert screenshot of VM1 showing hostnamectl --static; date, ip -br a, docker compose version, and ufw status]`
<!-- ![VM1 Verification](./screenshots/vm1-verification.png) -->

#### Screenshot 2: Docker `hello-world` and Inter-VM / Internet Ping
`[PLACEHOLDER: Insert screenshot of docker run --rm hello-world, ping -c2 ubuntu.com, and ping -c2 192.168.56.11]`
<!-- ![Docker and Ping Verification](./screenshots/vm1-docker-ping.png) -->

#### Screenshot 3: SSH from Laptop to VM1 & VM2 + VirtualBox Snapshot (`Lab 0 done`)
`[PLACEHOLDER: Insert screenshot showing SSH login to 192.168.56.10 & 192.168.56.11 and VirtualBox "Lab 0 done" snapshot]`
<!-- ![SSH and Snapshot](./screenshots/ssh-and-snapshot.png) -->

---

## 6. Problems Faced and How They Were Solved

| Problem | Cause | Solution |
| --- | --- | --- |
| VirtualBox reports `VT-x/AMD-V is not available` | Hardware virtualization disabled in BIOS/UEFI (or conflicting hypervisor on host) | Enabled `AMD-V` / `Intel VT-x` in BIOS/UEFI settings and rebooted |
| Netplan warns about overly open permissions or fails to apply | Default file permissions (`644`) or interface names differ from `enp0s3`/`enp0s8` | Checked actual names via `ip -br a`, fixed permissions with `sudo chmod 600 /etc/netplan/01-lab.yaml`, and tested safely with `sudo netplan try` |
| `permission denied` when running `docker` commands | Adding user to `docker` group does not apply to the existing login shell | Logged out and logged back in (or ran `newgrp docker`) after `sudo usermod -aG docker $USER` |
| Cloned VM2 conflicts with VM1 on network/SSH | Full clone initially copies VM1's `/etc/machine-id`, SSH host keys, and IP config | Selected "Generate new MAC addresses" during clone, updated Netplan to `.11`, ran `systemd-machine-id-setup`, and regenerated SSH host keys via `dpkg-reconfigure openssh-server` |

---

## 7. Conclusion

In this lab, the foundational two-VM Ubuntu Server environment (`ns1.team10.bct.lab` and `ns2.team10.bct.lab`) was planned and configured with dual-adapter networking (NAT for Internet access and dual-stack IPv4/IPv6 Host-Only for isolated lab services), Docker Engine with Compose v2, UFW firewall protection, and a structured group Git repository (`team10-internet-lab`). With the `"Lab 0 done"` snapshot and verification workflow in place, the environment is ready for Labs 1 through 8.

---

## 8. Answers to the Viva Questions

1. **Why does a server need a static IP address?**  
   Clients, DNS records (`A`/`AAAA`/`PTR`), reverse proxies, firewalls, and dependent services (such as a secondary DNS server or mail relay) rely on reaching a server at a fixed, predictable network address. If a server used DHCP and its IP lease changed, DNS mappings, host entries, and service configurations pointing to it would break until manually updated.

2. **What is the difference between a virtual machine and a container?**  
   A **virtual machine (VM)** virtualizes physical hardware through a hypervisor and runs a complete guest operating system with its own kernel, offering strong OS-level isolation at the cost of higher RAM, disk, and boot-time overhead. A **container** shares the host OS kernel and isolates only the application and its dependencies using Linux namespaces and cgroups, making it much lighter, faster to start, and more portable across environments.

3. **What does `netplan try` do that `netplan apply` does not?**  
   `netplan apply` immediately activates the new network configuration with no safety net—if a typo breaks networking, a remote SSH session is permanently lost. `netplan try` validates and applies the configuration temporarily while starting a countdown timer (120 seconds by default); if the administrator does not press Enter to confirm connectivity, Netplan automatically rolls back to the previous working configuration.

4. **Why must SSH be allowed before enabling the firewall?**  
   UFW enables a **default-deny incoming** policy. If `ufw enable` is executed before adding an explicit allow rule for TCP port 22 (`sudo ufw allow OpenSSH`), incoming SSH connections are blocked and the administrator risks locking themselves out of a headless remote server.

---

## References

1. Dawadi, B. R., & Mansoor, J. *Internet and Intranet Laboratory Manual (BCT, IOE Pulchowk Campus)*.
2. Canonical Ltd. *Ubuntu Server 26.04 LTS & Netplan Documentation* — https://netplan.readthedocs.io/
3. Docker Inc. *Install Docker Engine on Ubuntu & Docker Compose v2* — https://docs.docker.com/engine/install/ubuntu/
4. Oracle Corporation. *VirtualBox 7.x User Manual* — https://www.virtualbox.org/manual/
5. Ubuntu Documentation. *Uncomplicated Firewall (UFW)* — https://help.ubuntu.com/community/UFW
