# nmap-fast-scanner
Script for fast port-service scanning.
Might be helpful in solving machines in HTB platform.
The core was copied from "xakep"-journal.
It operates in two stages. The first one performs a normal quick scan, the second one performs a more thorough scan using the available scripts (option -A).
Final version contains flags **--ping**, **--list** and **--cve**

**Usage:**

0. Basic usage (fast_scan):

_./nmap-fast-scan.sh example.com_

1. Usage with pingability check (just adds -Pn to nmap if host is unreachable):

_./nmap-fast-scan.sh --ping example.com_

2. Usage with CVE check:

_./nmap-fast-scan.sh --cve example.com_

3. Usage with list of hosts:

_./nmap-fast-scan.sh --list hosts.txt_

4. Basic fast scan of several hosts without list:

_./nmap-fast-scan.sh 192.168.1.1 192.168.1.2 192.168.1.3_

5. Usage with UDP scan:

    ```bash
    sudo ./nmap-fast-scan.sh --udp 127.0.0.1
    ```

6. Usage with fast port discovery only (performs only the first
   stage of scanning without detailed service scanning):

    ```bash
    ./nmap-fast-scan.sh --ports-only 127.0.0.1
    ```

7. Usage with UDP port discovery only:

    ```bash
    sudo ./nmap-fast-scan.sh --udp --ports-only 127.0.0.1
    ```

Every scans saves in /tmp/nmap_scans/ with unique name.


**Requirements:**
1. uuidgen
2. nmap
