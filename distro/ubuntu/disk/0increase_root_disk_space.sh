# in code, which name what is it
# what is prometheus
# 

# Increase the root disk space on an Ubuntu system by extending the logical volume
sudo lvextend -l +100%FREE /dev/ubuntu-vg/ubuntu-lv

# After extending the logical volume, resize the filesystem to use the new space
sudo resize2fs /dev/mapper/ubuntu--vg-ubuntu--lv

