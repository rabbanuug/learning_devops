apt-get update
apt-get install -y python3 python3-pip python3-venv
cd /root/scripts
rm -rf venv                # optional but avoids old-state issues
python3 -m venv venv
source venv/bin/activate
python3 -m pip install -U pip setuptools wheel
python3 -m pip install -r requirements.txt