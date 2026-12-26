#!/bin/bash
# CNNP Project Team 23 - Live Demo Setup
# Run in Ubuntu WSL. Do not close Ubuntu after setup, namespaces will delete.

sudo ip netns add host1
sudo ip netns add router
sudo ip netns add host2

sudo ip link add veth-h1 type veth peer name veth-r1
sudo ip link add veth-r2 type veth peer name veth-h2

sudo ip link set veth-h1 netns host1
sudo ip link set veth-r1 netns router
sudo ip link set veth-r2 netns router
sudo ip link set veth-h2 netns host2

sudo ip netns exec host1 ip addr add 10.0.1.1/30 dev veth-h1
sudo ip netns exec host1 ip link set veth-h1 up
sudo ip netns exec router ip addr add 10.0.1.2/30 dev veth-r1
sudo ip netns exec router ip link set veth-r1 up
sudo ip netns exec router ip addr add 10.0.2.1/30 dev veth-r2
sudo ip netns exec router ip link set veth-r2 up
sudo ip netns exec host2 ip addr add 10.0.2.2/30 dev veth-h2
sudo ip netns exec host2 ip link set veth-h2 up

sudo ip netns exec router sysctl -w net.ipv4.ip_forward=1
sudo ip netns exec host1 ip route add 10.0.2.0/30 via 10.0.1.2
sudo ip netns exec host2 ip route add 10.0.1.0/30 via 10.0.2.1

sudo ip netns exec host1 ping -c 3 10.0.2.2
sudo ip netns exec router tc qdisc add dev veth-r2 root netem delay 20ms loss 1%
sudo ip netns exec host1 ping -c 3 10.0.2.2

sudo ip netns exec host1 tshark -i veth-h1 -w /tmp/cap1.pcap > /tmp/cap1.log 2>&1 &
sudo ip netns exec router tshark -i veth-r1 -w /tmp/cap2.pcap > /tmp/cap2.log 2>&1 &
sudo ip netns exec host2 tshark -i veth-h2 -w /tmp/cap3.pcap > /tmp/cap3.log 2>&1 &

sudo ip netns exec host2 nc -l 1234 > /tmp/msg.txt 2>&1 &
echo "Hello from host1 Team 23" | sudo ip netns exec host1 nc -w 3 10.0.2.2 1234
sudo ip netns exec host1 ping -c 3 10.0.2.2
sudo pkill tshark

cat /tmp/msg.txt
sudo tshark -r /tmp/cap1.pcap -T fields -e ip.src -e ip.dst -e ip.ttl
sudo tshark -r /tmp/cap2.pcap -T fields -e ip.src -e ip.dst -e ip.ttl
sudo tshark -r /tmp/cap3.pcap -T fields -e ip.src -e ip.dst -e ip.ttl
