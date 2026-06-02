# 💀 MRX_VULN v2.0 | Elite Recon Framework

> **The ultimate automated pipeline for high-speed reconnaissance and vulnerability discovery.**

---

### ⚡ Quick Overview
**MRX_VULN** is a powerful, multi-threaded security framework engineered for **Bug Bounty Hunters** and **Pentesters**. It automates the entire attack lifecycle—from deep subdomain mining to critical vulnerability scanning—optimized for **Kali Linux**.

### 🚀 Core Capabilities
*   **Shadow Recon:** Aggregates subdomains from `Subfinder`, `Amass`, and `CRT.sh`.
*   **Live Probing:** Rapid host verification and tech-stack detection via `httpx-toolkit`.
*   **Deep Mining:** Advanced URL & parameter extraction using `Katana` and `ParamSpider`.
*   **Elite Scanning:** Automated exploit delivery with `Nuclei` for Critical/High vulnerabilities.
*   **WAF Resilience:** Built-in logic to bypass filters and identify hidden assets.

### 🛠️ Technical Stack
| Phase | Tools Integrated |
| :--- | :--- |
| **Recon** | `Subfinder`, `Amass`, `Assetfinder` |
| **Probing** | `httpx-toolkit`, `DNSX` |
| **Discovery** | `Katana`, `ParamSpider`, `GAU` |
| **Security** | `Nuclei`, `FFuF` |

### 🏁 Fast Execution
```bash
chmod +x mrx_vuln.sh
./mrx_vuln.sh <target.com>
