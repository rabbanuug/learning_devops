VM_LIST=("192.168.2.175")
USER="jenkins1"
CMD="uptime"  # Replace with your command

for VM in "${VM_LIST[@]}"; do
  ssh "$USER@$VM" -i /home/sky/Documents/ssh-secret-keys/id_ed25519.jenkins_master "$CMD" &  # 
done

wait  # Wait for all background jobs to finish
echo "All commands executed."