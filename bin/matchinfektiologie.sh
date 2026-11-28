#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Matches the samples of data/fastq/infektiologie.txt (data/fastq/InfektiologieHD) against
# the hd databases, by default with the goals 'match' and 'ftmatch'. Each sample gives a CSV
# file of its own under data/projects/<project>/csv. hd-pseudomonas comes last, as the
# largest: the others are done should it fail.
#
# Usage: sh bin/matchinfektiologie.sh [<goal> ...]
#
# The hd databases hold up to about 2.7 billion k-mers, hence the heap of 54G as for
# building them. Override with GS_MATCH_XMX if a machine has more or less.
: "${GS_MATCH_XMX:=54G}"

projects="hd-entero_n_other hd-enterobact2 hd-pseudomonas"

if [ -z "$1" ]
  then
	goals="match ftmatch"
  else
	goals="$@"
fi

for project in $projects
do
	for goal in $goals
	do
		case "$goal" in
			ft*) execution=ftmatch ;;
			*) execution=match ;;
		esac
		mvn exec:exec@$execution -Dfqmap=infektiologie.txt -Dname=$project -Dgoal=$goal \
			-Dgs.match.xmx=$GS_MATCH_XMX
	done
done
