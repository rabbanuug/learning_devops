https://www.learnlinux.tv/getting-started-with-ansible-01-introduction/
https://www.learnlinux.tv/getting-started-with-ansible-02-ssh-overview-setup/
https://www.learnlinux.tv/getting-started-with-ansible-03-setting-up-the-git-repo/
https://www.learnlinux.tv/getting-started-with-ansible-04-executing-ad-hoc-commands/
https://www.learnlinux.tv/getting-started-with-ansible-05-running-elevated-commands/
https://www.learnlinux.tv/getting-started-with-ansible-06-writing-our-first-playbook/
https://www.learnlinux.tv/getting-started-with-ansible-07-the-when-conditional/
https://www.learnlinux.tv/getting-started-with-ansible-08-improving-your-playbook/
https://www.learnlinux.tv/getting-started-with-ansible-09-targeting-specific-nodes/
https://www.learnlinux.tv/getting-started-with-ansible-10-tags/
https://www.learnlinux.tv/getting-started-with-ansible-11-managing-files/
https://www.learnlinux.tv/getting-started-with-ansible-12-managing-services/
https://www.learnlinux.tv/getting-started-with-ansible-13-managing-users/
https://www.learnlinux.tv/getting-started-with-ansible-14-roles/
https://www.learnlinux.tv/getting-started-with-ansible-15-host-variables/
https://www.learnlinux.tv/getting-started-with-ansible-16-templates/

This is awesome Ansible repo

keep all the machines name same as ansible control machine.

Install ansible by creating venv, then install by pip.
python3 -m venv
. venv/bin/activate


# command before adding default key in ansible.cfg
ansible all --key-file ~/.ssh/ssh-key-2025-09-08.key -i inventory -m ping

# after adding default key in ansible.cfg
ansible all -m ping

# ansible.cfg
[defaults]
inventory = inventory
private_key_file = ~/.ssh/ssh-key-2025-09-08.key

# commands
ansible all --list-hosts

ansible all -m gather_facts
ansible all -m gather_facts --limit 192.168.1.76

# running elevated ad-hoc commands
# for this command, I made all the servers password same.
ansible all -m apt -a update_cache=true --become --ask-become-pass

# https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/apt_repository_module.html

# install vim-nox
ansible all -m apt -a name=vim-nox --become --ask-become-pass
ansible all -m apt -a name=tmux --become --ask-become-pass


ansible all -m apt -a name="snapd state=latest" --become --ask-become-pass

# dist-upgrade
ansible all -m apt -a "upgrade=dist" --become --ask-become-pass


ansible-playbook --ask-become-pass install_apache.yml

# when usage in playbook
  - name: updare repository index
    apt:
      update_cache: yes
    when: ansible_distribution in ["Ubuntu", "Debian"]

  - name: install vim-nox
    apt:
      name: vim-nox
    when: ansible_distribution == "Ubuntu" and ansible_distribution_version >= "20.04"

  - name: install snapd
    apt:
      name: snapd
    when: ansible_distribution == "Ubuntu" and ansible_distribution_version == "20.04"

# commands should be executed in CentOS after installing httpd (apache)
sudo systemctl start httpd
sudo firewall-cmd --add-port=80/tcp 