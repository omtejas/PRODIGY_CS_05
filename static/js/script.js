// Network Packet Analyzer JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // DOM Elements
    const consentModal = document.getElementById('consentModal');
    const acceptBtn = document.getElementById('acceptBtn');
    const startBtn = document.getElementById('startBtn');
    const stopBtn = document.getElementById('stopBtn');
    const clearBtn = document.getElementById('clearBtn');
    const bpfFilter = document.getElementById('bpfFilter');
    const statusDot = document.getElementById('statusDot');
    const statusText = document.getElementById('statusText');
    const packetTableBody = document.getElementById('packetTableBody');
    const packetCount = document.getElementById('packetCount');
    const appContainer = document.querySelector('.app-container');
    
    // Socket.IO connection
    const socket = io();
    
    // State
    let isSniffing = false;
    let packets = [];
    
    // Event Listeners
    acceptBtn.addEventListener('click', function() {
        consentModal.style.display = 'none';
        startBtn.disabled = false;
        clearBtn.disabled = false;
    });
    
    startBtn.addEventListener('click', startCapture);
    stopBtn.addEventListener('click', stopCapture);
    clearBtn.addEventListener('click', clearPackets);
    
    // Socket.IO Event Handlers
    socket.on('packet', function(packet) {
        packets.push(packet);
        addPacketToTable(packet);
        updatePacketCount();
    });
    
    socket.on('clear', function() {
        packets = [];
        packetTableBody.innerHTML = '';
        updatePacketCount();
    });
    
    socket.on('error', function(data) {
        console.error('Socket error:', data.message);
        alert('Error: ' + data.message);
    });
    
    // Functions
    function startCapture() {
        const filter = bpfFilter.value.trim();
        
        fetch('/api/start', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ filter: filter })
        })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                isSniffing = true;
                updateUIState();
            } else {
                alert('Error: ' + data.message);
            }
        })
        .catch(error => {
            console.error('Error starting capture:', error);
            alert('Error starting capture: ' + error.message);
        });
    }
    
    function stopCapture() {
        fetch('/api/stop', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
        })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                isSniffing = false;
                updateUIState();
            } else {
                alert('Error: ' + data.message);
            }
        })
        .catch(error => {
            console.error('Error stopping capture:', error);
            alert('Error stopping capture: ' + error.message);
        });
    }
    
    function clearPackets() {
        fetch('/api/clear', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
        })
        .then(response => response.json())
        .then(data => {
            if (data.status !== 'success') {
                alert('Error: ' + data.message);
            }
        })
        .catch(error => {
            console.error('Error clearing packets:', error);
            alert('Error clearing packets: ' + error.message);
        });
    }
    
    function addPacketToTable(packet) {
        const row = document.createElement('tr');
        
        row.innerHTML = `
            <td>${packet.id}</td>
            <td>${packet.timestamp}</td>
            <td>${packet.src_ip}</td>
            <td>${packet.dst_ip}</td>
            <td>${packet.protocol}</td>
            <td>${packet.src_port}</td>
            <td>${packet.dst_port}</td>
            <td>${packet.length}</td>
            <td>${packet.info}</td>
        `;
        
        packetTableBody.appendChild(row);
        
        // Auto-scroll to the latest packet
        const tableContainer = document.querySelector('.table-container');
        tableContainer.scrollTop = tableContainer.scrollHeight;
    }
    
    function updatePacketCount() {
        packetCount.textContent = packets.length;
    }
    
    function updateUIState() {
        if (isSniffing) {
            startBtn.disabled = true;
            stopBtn.disabled = false;
            bpfFilter.disabled = true;
            statusDot.classList.add('active');
            statusText.textContent = 'Sniffing';
            appContainer.classList.add('sniffing');
        } else {
            startBtn.disabled = false;
            stopBtn.disabled = true;
            bpfFilter.disabled = false;
            statusDot.classList.remove('active');
            statusText.textContent = 'Idle';
            appContainer.classList.remove('sniffing');
        }
    }
    
    // Initial UI state
    updateUIState();
});