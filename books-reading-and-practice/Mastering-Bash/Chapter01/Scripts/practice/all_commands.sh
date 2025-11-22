echo "This is some content"

# > 
# single right angle bracket overwrites the file
echo "This is some content" > output_file.txt

cat output_file.txt

# >>
# double right angle bracket appends to the file
echo "This is some other content" >> output_file.txt
cat output_file.txt

echo -e '5\n9\n4\n1\n0\n6\n2' > to_sort

cat to_sort

# <
# single left angle bracket takes input from a file
sort < to_sort

sort < to_sort > sorted

# |
# pipe takes output from one command and uses it as input for another command
ps aux | awk '{print $2, $3, $4}' | grep -v [A-Z] | sort -r -k 2 -g | head -n 3
# ps - process status
# options
# a - all users
# u - user-oriented format
# x - also show processes not attached to a terminal

# awk - text processing tool
# '{print $2, $3, $4}' - print the 2nd, 3rd and 4th columns
ps aux | awk '{print $2, $3, $4}'

# grep - filter output, searches lines for patterns.
# -v - invert match, show lines that do not match the pattern
# [A-Z]: matches lines containing uppercase letters.
# 👉 Why? Because the header line (PID %CPU %MEM) has uppercase letters.
ps aux | awk '{print $2, $3, $4}' | grep -v [A-Z]

# sort - sort lines of text files
# -r - reverse the result of comparisons
# -k 2 - sort by the 2nd column
# -g - compare according to general numerical value
ps aux | awk '{print $2, $3, $4}' | grep -v [A-Z] | sort -r -k 2 -g
# head - output the first part of files
# -n 3 - show only the first 3 lines
ps aux | awk '{print $2, $3, $4}' | grep -v [A-Z] | sort -r -k 2 -g | head -n 5


echo "Hello" > /dev/null

# Time for the interpreter: the sha-bang
echo "echo \"This should go under the sha-bang\"" > test.sh

file test.sh

sed -i '1s/^/#!\/bin\/sh\n/' test.sh
# sed → stream editor for modifying files.
# -i → edit file in-place (directly modifies test.sh).
# '1s/^/.../'
# 1 → only apply to line 1.
# s/^/.../ → substitute at the beginning of the line (^ = start).
# So, it adds text at the start of the first line.
#!\/bin\/sh\n
#! → shebang marker.

/bin/sh → shell interpreter (so script runs with /bin/sh).

\/ → escaped / (so sed doesn’t confuse it with delimiters).

\n → newline (so that the original first line of the file moves down).

cat test.sh

file test.sh

chmod 764 test.sh
ls -lah test.sh

chmod +t test.sh 
ls -lah test.sh
chmod o+x test.sh
ls -lah test.sh

chmod u+s test.sh
ls -lah test.sh

chmod u+rwx filename
chmod g+w filename
chmod o+r filename

# User - rwx: 4+2+1 =7
# Group - rw: 4+2 = 6
# Other - r = 4

chmod 764 filename

umask
umask -S

##### Variables #####
var1='This is ok'
echo var1
echo $var1

echo ${var1}
echo ${var1}ay
echo $var1ay

