# Live Demo - Network Latency Analysis Using Three-Point Packet Capture

Team 23 | Section S11 | Guide: Dr D. Alekhya

Members: M. Naman (2520090194), Mekonda Abhi Sai Sagar (2520090173), Ch. Shanthi Swaroop (2520090224), Anthony Akshay (2520090065)

## Topology
host1 10.0.1.1/30 -> router 10.0.1.2/30 and 10.0.2.1/30 -> host2 10.0.2.2/30

Capture points: Cap1 at host1, Cap2 at router incoming interface, Cap3 at host2.

## How to run
Run commands in Ubuntu WSL one by one from live-demo-setup.sh, or run the script.
Do not close Ubuntu after setup. Namespaces are temporary and delete when Ubuntu closes.

## Live demo order for ma'am
1. sudo ip netns list
2. sudo ip netns exec host1 ping -c 3 10.0.2.2
3. sudo ip netns exec router tc qdisc show dev veth-r2
4. sudo tshark -r /tmp/cap1.pcap -T fields -e ip.src -e ip.dst -e ip.ttl
5. sudo tshark -r /tmp/cap3.pcap -T fields -e ip.src -e ip.dst -e ip.ttl
6. cat /tmp/msg.txt

## Results
- Ping before delay: average 1.228 ms, 0% packet loss
- Netem delay added: 20ms delay, 1% loss
- Ping after delay: average 20.401 ms
- Message received on host2: Hello from host1 Team 23
- TTL: Cap1 host1 = 64, Cap2 router incoming = 64, Cap3 host2 = 63
- Router forwarded packet and decreased TTL by 1
