read -p "Write your name: " name
read -p "write your mail: " mail
git config --global user.name "$name"
git config --global user.email $mail