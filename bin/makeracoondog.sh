#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Makes the projects racoon_dog (raccoon dog) and red_fox (red fox), both against all of
# vertebrate_mammalian. They are kept out of 'bin/makedbs.sh' because of their size: the
# category is some 327 GB of downloads, which the second project takes over from the first,
# and the two genomes of 2.4 Gbp each would be too many k-mers for one database.
#
# Usage: sh bin/makeracoondog.sh [<goal> ...]
#
# By default 'ftgenall' (the k-mer matching database, the filtering database and the FT
# database) followed by the SVG taxonomy trees 'svgtaxtree' and 'ftsvgtaxtree'. Goals given
# as arguments replace the whole list, e.g. 'sh bin/makeracoondog.sh tempdbinfo' to learn
# the numbers of k-mers from the temporary databases first.
if [ -z "$1" ]
  then
	goals="ftgenall svgtaxtree ftsvgtaxtree"
  else
	goals="$@"
fi

for project in racoon_dog red_fox
do
	for goal in $goals
	do
		mvn exec:exec@db -Dname=$project -Dgoal=$goal
	done
done
