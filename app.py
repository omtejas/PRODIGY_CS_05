import threading
import time
from flask import Flask, render_template, jsonify, request
from flask_socketio import SocketIO
import scapy.all as scapy
import webview
import sys
import os

# Initialize Flask app
app = Flask(__name__)
app.config['SECRET_KEY'] = 'prodigy_cs_05_secret_key'
socketio = SocketIO(app, cors_allowed_origins="*")

# Global variables
sniffing_thread = None
stop_sniffing = threading.Event()
packet_count = 0
captured_packets = []
bpf_filter = ""

class PacketCapture:
    """Class to handle packet capture and analysis"""
    
    @staticmethod
    def process_packet(packet):
        """Process captured packets and extract relevant information"""
        global packet_count
        
        try:
            # Extract basic packet information
            packet_info = {
                'id': packet_count + 1,
                'timestamp': time.strftime('%H:%M:%S'),
                'src_ip': 'N/A',
                'dst_ip': 'N/A',
                'protocol': 'N/A',
                'src_port': 'N/A',
                'dst_port': 'N/A',
                'length': len(packet),
                'info': 'N/A'
            }
            
            # Check if packet has IP layer
            if packet.haslayer(scapy.IP):
                packet_info['src_ip'] = packet[scapy.IP].src
                packet_info['dst_ip'] = packet[scapy.IP].dst
                packet_info['protocol'] = packet[scapy.IP].proto
                
                # Map protocol number to name
                proto_map = {1: 'ICMP', 6: 'TCP', 17: 'UDP'}
                if packet[scapy.IP].proto in proto_map:
                    packet_info['protocol'] = proto_map[packet[scapy.IP].proto]
                
                # Extract port information for TCP/UDP
                if packet.haslayer(scapy.TCP):
                    packet_info['src_port'] = packet[scapy.TCP].sport
                    packet_info['dst_port'] = packet[scapy.TCP].dport
                    packet_info['info'] = f"TCP {packet[scapy.TCP].flags}"
                elif packet.haslayer(scapy.UDP):
                    packet_info['src_port'] = packet[scapy.UDP].sport
                    packet_info['dst_port'] = packet[scapy.UDP].dport
                elif packet.haslayer(scapy.ICMP):
                    packet_info['info'] = f"ICMP Type: {packet[scapy.ICMP].type}, Code: {packet[scapy.ICMP].code}"
            
            # Add to captured packets list
            captured_packets.append(packet_info)
            packet_count += 1
            
            # Send packet to frontend via WebSocket
            socketio.emit('packet', packet_info)
            
        except Exception as e:
            print(f"Error processing packet: {e}")
    
    @staticmethod
    def start_sniffing(filter_str=""):
        """Start packet sniffing in a separate thread"""
        global bpf_filter
        bpf_filter = filter_str
        
        try:
            # Start sniffing with the provided filter
            scapy.sniff(filter=bpf_filter, prn=PacketCapture.process_packet, stop_filter=lambda x: stop_sniffing.is_set())
        except Exception as e:
            print(f"Error in packet sniffing: {e}")
            socketio.emit('error', {'message': f"Error in packet sniffing: {e}"})

@app.route('/')
def index():
    """Render the main page"""
    return render_template('index.html')

@app.route('/api/start', methods=['POST'])
def start_capture():
    """Start packet capture"""
    global sniffing_thread
    
    if sniffing_thread and sniffing_thread.is_alive():
        return jsonify({'status': 'error', 'message': 'Capture already running'})
    
    # Get BPF filter from request
    filter_str = request.json.get('filter', '') if request.json else ''
    
    # Reset stop event
    stop_sniffing.clear()
    
    # Start sniffing in a separate thread
    sniffing_thread = threading.Thread(target=PacketCapture.start_sniffing, args=(filter_str,))
    sniffing_thread.daemon = True
    sniffing_thread.start()
    
    return jsonify({'status': 'success', 'message': 'Packet capture started'})

@app.route('/api/stop', methods=['POST'])
def stop_capture():
    """Stop packet capture"""
    global stop_sniffing
    
    if sniffing_thread and sniffing_thread.is_alive():
        stop_sniffing.set()
        sniffing_thread.join(timeout=1)
        return jsonify({'status': 'success', 'message': 'Packet capture stopped'})
    
    return jsonify({'status': 'error', 'message': 'No active capture to stop'})

@app.route('/api/clear', methods=['POST'])
def clear_packets():
    """Clear captured packets"""
    global captured_packets, packet_count
    captured_packets = []
    packet_count = 0
    socketio.emit('clear')
    return jsonify({'status': 'success', 'message': 'Packets cleared'})

@app.route('/api/packets', methods=['GET'])
def get_packets():
    """Get captured packets"""
    return jsonify({'packets': captured_packets})

def start_server():
    """Start the Flask server"""
    socketio.run(app, host='127.0.0.1', port=5000, debug=False)

if __name__ == '__main__':
    try:
        # Start Flask server in a separate thread
        server_thread = threading.Thread(target=start_server)
        server_thread.daemon = True
        server_thread.start()
        
        # Wait for server to start
        time.sleep(1)
        
        # Create webview window
        window = webview.create_window(
            'PRODIGY_CS_05 - Network Packet Analyzer',
            'http://127.0.0.1:5000',
            width=1200,
            height=800,
            resizable=True
        )
        webview.start()
    except Exception as e:
        print(f"Error starting application: {e}")
        sys.exit(1)