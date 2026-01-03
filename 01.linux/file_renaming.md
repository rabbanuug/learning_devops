- "$f": wrap $f in quotes to handle filenames with spaces.
- the # operator removes the shortest match of a pattern from the beginning of the string.

Example: ${f#common}

- Remove suffix
the % operator removes the shortest match of a pattern from the end of the string.

Example: ${f%.txt}

- Find and Replace (replace only first occurrence)
The / operator searches for a string and replaces it with another.

Example: ${f/app/app_prod}
app_script.sh -> app_prod_script.sh

- Find and Replace (all occurrences)
Example: ${f//a/b}

- add echo to preview changes

for f in *common*; do
  echo mv $f "${f/common/}"
done

# remove commont string from middle of the file name
# think, common string is "common"
for f in *common*; do
  mv $f "${f/common/}"
done

# remove prefix
for f in common*; do
  mv "$f" "${f#common}"
done

# remove suffix
for f in *common; do
  mv "$f" "${f%common}"
done

# add prefix to filenames

for f in common_*; do
  mv "$f" "common_$f"
done

# add suffix before extension
for f in *.txt; do 
  mv "$f" "${f%.txt}_v2.txt"
done

file1.txt -> file1_v2.txt

# add suffix after extension
for f in *.txt; do
  mv "$f" "$f_old"
done

file1.txt -> file1.txt_old

# add string in the middle
for f in app*; do
  mv "$f" "${f/app/app_prod}"
done

# add prefix only if not already present.
for f in *; do
  [[ "$f" == backup_* ]] || mv "$f" "backup_$f"
done