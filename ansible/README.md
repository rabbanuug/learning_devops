This is awesome Ansible repo

keep all the machines name same as ansible control machine.

Install ansible by creating venv, then install by pip.
python3 -m venv
. venv/bin/activate


# command before adding default key in ansible.cfg
ansible all --key-file ~/.ssh/ssh-key-2025-09-08.key -i inventory -m ping

# after adding default key in ansible.cfg
ansible all -i inventory -m ping

# ansible.cfg
[defaults]
inventory = inventory
private_key_file = ~/.ssh/ssh-key-2025-09-08.key

# commands
ansible all --list-hosts

ansible all -m gather_facts