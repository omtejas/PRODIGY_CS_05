# PRODIGY_CS_05 - Network Packet Analyzer

A hybrid web-desktop application for network packet analysis, developed as part of Prodigy InfoTech Cybersecurity Internship.

## The "Why" - Theory

Network packet analysis is a fundamental technique in cybersecurity for monitoring, troubleshooting, and securing networks. This application captures network traffic at the packet level, allowing for deep inspection of data flowing through a network interface.

### How Packets are Intercepted and Parsed

1. **Packet Capture**: The application uses Scapy, a powerful Python-based packet manipulation library, to capture network packets directly from the Network Interface Card (NIC) in promiscuous mode.

2. **OSI Layer Analysis**: 
   - Layer 3 (Network Layer): Extracts IP headers including source and destination IP addresses
   - Layer 4 (Transport Layer): Parses TCP, UDP, and ICMP headers to identify ports and protocol-specific information

3. **BPF Filtering**: Berkeley Packet Filter (BPF) syntax allows for selective packet capture, reducing noise by filtering for specific protocols, ports, or hosts

4. **Real-time Processing**: Captured packets are processed in real-time, extracting relevant metadata and displaying it in an organized format for analysis

## Installation Steps

### Prerequisites

- Python 3.8 or higher
- Administrative/root privileges (required for packet capture)

### Setup Instructions

1. Clone or download the project files to your local machine
2. Navigate to the project directory:
   ```bash
   cd PRODIGY_CS_05
   ```
3. Install the required dependencies:
   ```bash
   pip install -r requirements.txt
   ```

## Execution Instructions

### Running the Application

**IMPORTANT**: This application requires elevated privileges to capture network packets.

**Windows Users:**
```cmd
Right-click on Command Prompt or PowerShell and select "Run as Administrator"
```
Then navigate to the project directory and run:
```cmd
python app.py
```

**Linux/Mac Users:**
```bash
sudo python3 app.py
```

## Packaging Instructions

To package this application as a single executable:

**Windows:**
```cmd
pyinstaller --noconsole --onefile --add-data "templates;templates" --add-data "static;static" app.py
```

**Linux/Mac:**
```bash
pyinstaller --noconsole --onefile --add-data "templates:templates" --add-data "static:static" app.py
```

Note the difference in path separator: Windows uses semicolon (;) while Linux/Mac use colon (:).

## Features

- Real-time packet capture and analysis
- BPF filter support for selective packet capture
- Interactive "Cyber-Glass" themed UI with glassmorphism effects
- Visual status indicators for capture state
- Packet details including IP addresses, ports, protocols, and payload information
- Consent modal for ethical network monitoring
- Responsive design for different screen sizes

## Usage

1. Launch the application with administrative privileges
2. Accept the Network Surveillance Consent terms
3. Optionally specify a BPF filter to limit captured packets
4. Click "START CAPTURE" to begin packet sniffing
5. View captured packets in the real-time table
6. Click "STOP CAPTURE" to end the session
7. Use "CLEAR" to reset the packet table

## Disclaimer

This tool is intended for educational and authorized forensic use only. Users must have proper authorization before monitoring any network traffic. The developer is not responsible for any misuse of this application.

## Developer Credit

Developed by Tejas Anil Gavade | Prodigy InfoTech Cybersecurity Intern

#ProdigyInfoTech
