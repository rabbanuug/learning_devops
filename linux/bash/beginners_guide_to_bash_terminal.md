# Beginners Guide to Bash Terminal

## Navigation Commands

cd Downloads/
pushd /etc
popd

## File Information

file <file_name> or <folder_name1>

## Locate Command

locate fstab

## Which Command

which cat

## History Command

history # last one thousand unique commands

## Whatis Command

whatis 

## Directory Operations

mkdir <folder_name>
mkdir <folder_name1> <folder_name2>
mkdir -p <folder_name1>/<folder_name2>

## Touch Command
touch <file_name>
touch <file_name1> <file_name2>
touch -c <file_name> # do not create file if it does not exist

## Copy Command
cp <file_name> <file_name1>
cp <file_name1> <file_name2> <file_name3> # copy multiple files
cp -r <folder_name1> <folder_name2> # copy folder and its contents
## Move Command
mv <file_name> <file_name1>
mv <file_name1> <file_name2> <file_name3> # move multiple files
mv <folder_name1> <folder_name2> # move folder and its contents

## Remove Command

rm <file_name>
rm <file_name1> <file_name2> # remove multiple files
rm -r <folder_name1> <folder_name2> # remove folder and its contents
rm *
rm file*

## Remove Directory Command
rmdir <folder_name> # remove empty folder
rmdir <folder_name1> <folder_name2> # remove multiple empty folders

## Find Command

find <folder_name> -name <file_name> # find file in folder
find <folder_name> -name <file_name> -type f # find file in folder
find <folder_name> -name <file_name> -type d # find folder in folder
find <folder_name> -name <file_name> -type f -size +100M # find files larger than 100MB
find <folder_name> -name <file_name> -type f -size -100M # find files smaller than 100MB
find <folder_name> -name <file_name> -type f -mtime +7 # find files modified more than 7 days ago
find <folder_name> -name <file_name> -type f -mtime -7 # find files modified less than 7 days ago

## Cat Command
cat <file_name> # display file contents
cat <file_name1> <file_name2> # display multiple files contents
cat -n <file_name> # display file contents with line numbers
cat -b <file_name> # display file contents with line numbers for non-blank lines
cat >> <file_name> # append to file
cat > <file_name> # overwrite file

## Less Command
less <file_name> # view file contents with pagination
less <file_name1> <file_name2> # view multiple files contents with pagination
history | less # view command history with pagination
ls -al / > lsout.txt # redirect output to file and view with less

## Head Command
head <file_name> # display first 10 lines of file
head -n 20 <file_name> # display first 20 lines of file
head -c 100 <file_name> # display first 100 bytes of file
## Tail Command
tail <file_name> # display last 10 lines of file
tail -n 20 <file_name> # display last 20 lines of file
tail -c 100 <file_name> # display last 100 bytes of file
## Grep Command
grep <pattern> <file_name> # search for pattern in file
grep -i <pattern> <file_name> # case-insensitive search
grep -r <pattern> <folder_name> # search for pattern in folder recursively
grep -v <pattern> <file_name> # invert match, show lines not matching pattern

## Sudo Command

sudo -s

## Su Command

su <username> # switch user

## Users Command

users

## ID Command

id

## Whoami Command

whoami # display current user

## Who Command

who # display logged in users
w # display logged in users with additional info

## Chmod Command

chmod +x <file_name> # make file executable
chmod 700 <file_name> # set permissions to 700 (owner can read, write, execute; group and others have no permissions)
chmod 644 <file_name> # set permissions to 644 (owner can read, write; group and others can read)
chmod 755 <file_name> # set permissions to 755 (owner can read, write, execute; group and others can read and execute)

## Chown Command

chown <user>:<group> <file_name> # change file owner and group
chown <user> <file_name> # change file owner
chown :<group> <file_name> # change file group
chown -R <user>:<group> <folder_name> # change owner and group recursively for folder and its contents

## Watch Command

watch free -h # monitor free memory in real-time

## Process Management Commands

killall <process_name> # kill all processes with the given name
pkill <process_name> # kill processes by name
kill <pid> # kill process by PID
ps aux | grep <process_name> # find process by name and display its PID

## Keyboard Shortcuts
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

