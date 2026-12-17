#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Matches the samples of data/fastq/infektiologie.txt (data/fastq/InfektiologieHD) against
# the hd databases, by default with the goals 'match', 'ftmatch', 'gdmatch' and 'gdftmatch'.
# Each sample gives a CSV file of its own under data/projects/<project>/csv. hd-pseudomonas
# comes last, as the largest: the others are done should it fail.
#
# 'gdmatch' and 'gdftmatch' write the CSV file of 'match' or 'ftmatch' with one more column,
# 'genome distribution': per data node, the reads per part of its genome. They need the
# positions of 'gddb' or 'gdftdb' in the database file; a database without them gets them
# first, which reads all its genomes twice.
#
# Usage: sh bin/matchinfektiologie.sh [<goal> ...]
#
# The hd databases hold up to about 2.7 billion k-mers, hence the heap of 54G as for
# building them. Override with GS_MATCH_XMX if a machine has more or less.
: "${GS_MATCH_XMX:=54G}"

# Hits are counted with 2 bits per stored k-mer, so the CSV files carry Chao's estimate of the
# shared fraction and the evolutionary distance, with their confidence intervals, for the tax
# ids of rank species and below (see Genestrip's SharedFraction.md).

projects="hd-entero_n_other  hd-entero_n_other_deep hd-entero_n_other_all hd-enterobact2 hd-pseudomonas"

if [ -z "$1" ]
  then
	goals="match ftmatch gdmatch gdftmatch"
  else
	goals="$@"
fi

for project in $projects
do
	for goal in $goals
	do
		case "$goal" in
			gd*) execution=gdmatch ;;
			ft*) execution=ftmatch ;;
			*) execution=match ;;
		esac
		mvn exec:exec@$execution -Dfqmap=infektiologie.txt -Dname=$project -Dgoal=$goal \
			-Dgs.match.xmx=$GS_MATCH_XMX -Dgs.match.hitbits=2
	done
done
