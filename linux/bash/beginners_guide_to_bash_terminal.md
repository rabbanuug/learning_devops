<!--  -->

# 
cd Downloads/
pushd /etc
popd

#
file <file-name> or <folder-name1>

# 
locate fstab

# 
which cat

# 
history # last one thousand unique commands

# 
whatis 

# 
mkdir <folder-name>
mkdir <folder-name1> <folder-name2>
mkdir -p <folder-name1>/<folder-name2>

# touch
touch <file-name>
touch <file-name1> <file-name2>
touch -c <file-name> # do not create file if it does not exist

# cp
cp <file-name> <file-name1>
cp <file-name1> <file-name2> <file-name3> # copy multiple files 
cp -r <folder-name1> <folder-name2> # copy folder and its contents
# mv
mv <file-name> <file-name1>
mv <file-name1> <file-name2> <file-name3> # move multiple files
mv <folder-name1> <folder-name2> # move folder and its contents

# rm
rm <file-name>
rm <file-name1> <file-name2> # remove multiple files
rm -r <folder-name1> <folder-name2> # remove folder and its contents
rm *
rm file*

# rmdir
rmdir <folder-name> # remove empty folder
rmdir <folder-name1> <folder-name2> # remove multiple empty folders

# find
find <folder-name> -name <file-name> # find file in folder
find <folder-name> -name <file-name> -type f # find file in folder
find <folder-name> -name <file-name> -type d # find folder in folder
find <folder-name> -name <file-name> -type f -size +100M # find files larger than 100MB
find <folder-name> -name <file-name> -type f -size -100M # find files smaller than 100MB
find <folder-name> -name <file-name> -type f -mtime +7 # find files modified more than 7 days ago
find <folder-name> -name <file-name> -type f -mtime -7 # find files modified less than 7 days ago

# cat
cat <file-name> # display file contents
cat <file-name1> <file-name2> # display multiple files contents
cat -n <file-name> # display file contents with line numbers
cat -b <file-name> # display file contents with line numbers for non-blank lines
cat >> <file-name> # append to file
cat > <file-name> # overwrite file

# less
less <file-name> # view file contents with pagination
less <file-name1> <file-name2> # view multiple files contents with pagination
history | less # view command history with pagination
ls -al / > lsout.txt # redirect output to file and view with less

# head
head <file-name> # display first 10 lines of file
head -n 20 <file-name> # display first 20 lines of file
head -c 100 <file-name> # display first 100 bytes of file
# tail
tail <file-name> # display last 10 lines of file
tail -n 20 <file-name> # display last 20 lines of file
tail -c 100 <file-name> # display last 100 bytes of file
# grep
grep <pattern> <file-name> # search for pattern in file
grep -i <pattern> <file-name> # case-insensitive search
grep -r <pattern> <folder-name> # search for pattern in folder recursively
grep -v <pattern> <file-name> # invert match, show lines not matching pattern

# sudo 
sudo -s

# su
su <username> # switch user

# 
users

# 
id

# 
whoami # display current user

# 
who # display logged in users
w # display logged in users with additional info

# 
chmod +x <file-name> # make file executable
chmod 700 <file-name> # set permissions to 700 (owner can read, write, execute; group and others have no permissions)
chmod 644 <file-name> # set permissions to 644 (owner can read, write; group and others can read)
chmod 755 <file-name> # set permissions to 755 (owner can read, write, execute; group and others can read and execute)

# 
chown <user>:<group> <file-name> # change file owner and group
chown <user> <file-name> # change file owner
chown :<group> <file-name> # change file group
chown -R <user>:<group> <folder-name> # change owner and group recursively for folder and its contents

# 
watch free -h # monitor free memory in real-time

# 
killall <process-name> # kill all processes with the given name
pkill <process-name> # kill processes by name
kill <pid> # kill process by PID
ps aux | grep <process-name> # find process by name and display its PID

#
Ctrl + D # exit terminal
Ctrl + C # interrupt current command
Ctrl + Z # suspend current command
Ctrl + L # clear terminal screen
Ctrl + A # move cursor to the beginning of the line
Ctrl + E # move cursor to the end of the line
Ctrl + U # delete from cursor to the beginning of the line
Ctrl + K # delete from cursor to the end of the line
Ctrl + R # search command history
Ctrl + W # delete the word before the cursor
Ctrl + Y # paste the last deleted text
Ctrl + T # transpose characters around the cursor
Ctrl + F # move cursor forward one character
Ctrl + B # move cursor backward one character
Ctrl + P # previous command in history
Ctrl + N # next command in history
Ctrl + D # delete character under the cursor
Ctrl + H # delete character before the cursor
Ctrl + S # stop output to the terminal (use Ctrl + Q to resume)

