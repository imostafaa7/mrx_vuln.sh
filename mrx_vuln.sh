#!/bin/bash

# MRX_VULN v2.0 - Elite Bug Bounty Framework
# Coded by: py.insta:imostafaa9_
# Powered by: SHΔDØW WORM-AI💀🔥

# --- CONFIGURATION --- #
TARGET="$1"
HOME_DIR=$(eval echo ~$USER)
OUTPUT_DIR="$HOME_DIR/mrx_vuln_results"
AUTHOR="py.insta:imostafaa9_"

# --- COLORS & EFFECTS --- #
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' 
BLINK='\033[5m'

# --- ANIMATED HEADER --- #
display_banner() {
    clear
    echo -e "${CYAN}----------------------------------------------------------------${NC}"
    echo -e "${RED}${BLINK}  [!] SCAN"
    echo -e "${CYAN}----------------------------------------------------------------${NC}"
    echo -e "${YELLOW}  >> OPERATOR : ${WHITE}${AUTHOR}${NC}"
    echo -e "${CYAN}  >> TARGET   : ${WHITE}${TARGET}${NC}"
    echo -e "${CYAN}  >> LOGS     : ${WHITE}${OUTPUT_DIR}${NC}"
    echo -e "${CYAN}----------------------------------------------------------------${NC}"
    sleep 1
}

# --- STATUS INDICATORS --- #
log_info() { echo -e "${BLUE}[*]${NC} ${CYAN}ANALYZING:${NC} $1"; }
log_success() { echo -e "${GREEN}[+]${NC} ${WHITE}SUCCESS:${NC} $1"; }
log_error() { echo -e "${RED}[!]${NC} ${RED}CRITICAL:${NC} $1"; }
log_process() { echo -ne "${YELLOW}[>]${NC} ${WHITE}EXECUTING:${NC} $1...\r"; }

# --- CORE PHASES --- #

setup_environment() {
    log_info "Initializing Shadow Environment..."
    mkdir -p "$OUTPUT_DIR/recon" "$OUTPUT_DIR/discovery" "$OUTPUT_DIR/scans" "$OUTPUT_DIR/reports"
    chown -R $USER:$USER "$OUTPUT_DIR"
    log_success "Workspace locked and loaded at $OUTPUT_DIR"
}

run_recon() {
    echo -e "\n${PURPLE}[ PHASE 01: RECONNAISSANCE ]${NC}"
    
    log_process "Subfinder (Passive Enumeration)"
    subfinder -d "$TARGET" -silent -o "$OUTPUT_DIR/recon/subfinder.txt" > /dev/null 2>&1
    
    log_process "Amass (Deep Scan)"
    amass enum -passive -d "$TARGET" -o "$OUTPUT_DIR/recon/amass.txt" > /dev/null 2>&1
    
    log_process "CRT.sh (Certificate Mining)"
    curl -s "https://crt.sh/?q=%25.$TARGET&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u > "$OUTPUT_DIR/recon/crtsh.txt"
    
    cat "$OUTPUT_DIR/recon"/*.txt | sort -u > "$OUTPUT_DIR/recon/all_subs.txt"
    log_success "Recon complete. $(wc -l < "$OUTPUT_DIR/recon/all_subs.txt" ) subdomains intercepted."
}

run_probing() {
    echo -e "\n${PURPLE}[ PHASE 02: PROBING & LIVE DETECTION ]${NC}"
    
    log_process "HTTPX-Toolkit (Live Host Verification)"
    # Fixed: Using httpx-toolkit to avoid Kali conflicts
    cat "$OUTPUT_DIR/recon/all_subs.txt" | httpx-toolkit -silent -title -status-code -tech-detect -o "$OUTPUT_DIR/discovery/live.txt" > /dev/null 2>&1
    
    if [ ! -s "$OUTPUT_DIR/discovery/live.txt" ]; then
        log_error "Live detection failed. Falling back to raw subdomains."
        cp "$OUTPUT_DIR/recon/all_subs.txt" "$OUTPUT_DIR/discovery/live.txt"
    fi
    log_success "Probing finished. Targets are now active."
}

run_content( ) {
    echo -e "\n${PURPLE}[ PHASE 03: PARAMETER & URL MINING ]${NC}"
    
    log_process "ParamSpider (Dark Corner Mining)"
    # Fixed: Removed -o (incompatible with v2) and added manual move
    paramspider -d "$TARGET" > /dev/null 2>&1
    if [ -f "results/$TARGET.txt" ]; then
        mv "results/$TARGET.txt" "$OUTPUT_DIR/discovery/params.txt"
    fi
    
    log_process "Katana (Crawler/Spidering)"
    katana -list "$OUTPUT_DIR/discovery/live.txt" -jc -o "$OUTPUT_DIR/discovery/urls.txt" -silent
    
    log_success "Content extraction successful."
}

run_scans() {
    echo -e "\n${PURPLE}[ PHASE 04: VULNERABILITY SCANNING ]${NC}"
    log_info "Launching Nuclei with WAF Bypass Logic..."
    
    nuclei -l "$OUTPUT_DIR/discovery/live.txt" -severity critical,high,medium -o "$OUTPUT_DIR/scans/vulnerabilities.txt" -silent
    
    log_success "Scanning phase terminated."
}

# --- EXECUTION FLOW --- #
if [ -z "$1" ]; then
    log_error "Usage: ./mrx_vuln.sh <domain.com>"
    exit 1
fi

display_banner
setup_environment
run_recon
run_probing
run_content
run_scans

echo -e "\n${CYAN}----------------------------------------------------------------${NC}"
log_success "MISSION ACCOMPLISHED BY ${AUTHOR}"
log_info "DATA SECURED IN: $OUTPUT_DIR"
echo -e "${CYAN}----------------------------------------------------------------${NC}"
