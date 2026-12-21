# Introduction
* File csvdiff is is a ruby script that uses `arraydiff` to compare two spreadsheet files.  Normally these are .csv files,  but if Libreoffice is installed it can handle .ods .xlsx and .xls files. 
* File `arraydiff.rb` provide `class ArrayDiff` which compares two arrays.
* File `xlsx-to-csv` is a shell script that can be used to convert .ods or .xlsx files to csv format.
* Directory `test-files` contains several test files; see the file `Description` that explains the usage of some of the options to csvdiff.
## Installation
If required, adjust the first line of `csvdiff` to the location of ruby.

As ``csvdiff`` needs to "find" arraydiff it adds the directory of the script to the load path.  So the simplest method is to put both ``csvdiff`` and `arraydiff.rb` in one directory on your path,  e.g. ~/bin.   An alternative is to put both files in a different directory, e.g. ~/lib, and a symlink to csvdiiff in a directory in your path.
This is the approach used in the example Makefile.
Or, if you prefer to put the arraydiff in a different directory you can alter $LOAD_PATH in `csvdiff` to relect this.   Or of course you could replace the `require 'arraydiff'` line of `csvdiff` with the contents of `arraydiff.rb` itself if you have no other use for arraydiff.

`Csvdiff` expects .csv files.  However, if Libreoffice is available `csvdiff` will convert a .ods, .xls or .xlsx file to a .csv file in a temporary directory and use it.    This requires that either soffice is in the path or that environment variable SOFFICE is set to the executable.  (For example, on macos
```export SOFFICE=/Applications/LibreOffice.app/Contents/MacOS/soffice``` .)

If Libreoffice is installed, the shell script `xlsx-to-csv` can be used to convert .ods or .xlsx files  to .csv files in the current directory.  Adjust environent variable SOFFICE in the script as required.  `xlsx-to-csv` is not used by `csvdiff`.
## csvdiff
### Usage
```
Usage: ./csvdiff [options] file1 file2
Options:
-fs1 char   -- field separator for file 1
-fs2 char   -- field separator for file 2
-fs char    -- field separator for both files
-kf fields  -- key field(s) for differences (default 1)
-df fields  -- display field(s) for differences (default 1)
-f fields   -- same as -kf field -df field
		Fields may be a list of comma separated numbers
		e.g.  -f 3,2     The default is -f 1
-t title1 title2    -- rename title1 to title2 (headings, first row)
		This option may be given more than once for different fields' titles
-debug      -- enable debug output
-h          -- show help
```
Required arguments to this script are two files to be compared.
The field separators (typically comma, semicolon or tab) can be specified; otherwise they are deduced from the first line of each file.  The meaning of the key and display fields requires understanding how the files are compared.

### Comparison of the csv files
A normal `diff` of the two files can of course be done, but this typically shows the whole lines not just the changed fields.  The approach taken here is that there is a “key field” in both files.  When this field is the same in both files the other fields are compared.  If any differences are found these are shown:  first the old and new line number is output, then for each changed cell the old and new cell names, the display field (discussed below) and the changed value is output.

Rows where the key field does not match are output as either inserted lines or deleted lines.

Fields are numbered from 1.  The default key field is 1, in other words the first field.   In cases where more than one column needs to match, for example there is a column for first name and last name and both must match, the key fields may be specified as a comma separated list of numbers (e.g. `"1,2"`).

When displaying lines with changes the line number is shown along with display field(s).  If no display fields are specified the key fields are shown.  The distiction is useful if the key field is a number but the "more important" information is held in other fields.

The key field(s) may be in different columns in the two files.   If the key field is 1 in the first file and 2 in the second file the key field is specified as 1/2.

See file `test-files/Description` for examples of using key fields and display fields.
### Header Row
The csv files are assumed to have a header row.  While this is not critical, it allows comparing files where columns appear in different orders between the two files. 

That assumes that the headers for each column are the same between both files.  If that is not the case, the change can be specified using the -t option.  For example, if a column is called "dept" in file1 but "org" in file2,  the files can be compared using -t dept org.

Example showing the with and without the -t option:
```
% `csvdiff`  file2b.csv file2d.csv
Removed columns: ["dept"]
Added columns:   ["org"]
%
```
There is no useful information here because the columnis called "dept" in one file and "org" in the other!
```
% `csvdiff` -t dept org  file2b.csv file2d.csv

Changes for row 3:  2
   D3/E3   org: sales -> vp

Changes for row 4:  3
   D4/E4   org: techsupport -> engineering
%
```
Now we see the changes to rows 3 and 4.

Here the key field is column 1, a simple number.  To make the display nicer we can use the -df (displayfields) option to use fields 2 and 3, the first and last name:
```
% `csvdiff` -df 2,3 -t dept org  file2b.csv file2d.csv
displayfields set to [1, 2]

Changes for row 3:  Mary Smith
   D3/E3   org: sales -> vp

Changes for row 4:  Percy Smithers
   D4/E4   org: techsupport -> engineering
% 
```
## arraydiff.rb
### Usage
ArrayDiff.new is called with two arrays.  This creates an object that has various methods:
* common_indices This returns two arrays of equal length:  the indices of the first and second arrays that are equal.
* show_matches This can be called to produce a diff like listing (suitable on simple arrays) or passed with a block. In the latter cases the block is called with two parameters: the prefix denoting if the value has been deleted, is inserted or is changed.
* on_chunks    Here one of 3 procedures is called for each chunk:  one is called when the chunk is common, one when it only occurs in the first file (so is considered removed) and one when it only occurs in the second file (so is considered added).
