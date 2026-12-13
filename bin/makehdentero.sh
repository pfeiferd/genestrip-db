#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Makes the three variants of the hd-entero_n_other database, which differ only in their
# config.properties:
#   hd-entero_n_other       only the genomes NCBI marks as reference genome
#   hd-entero_n_other_deep  at most 50 genomes per species: the reference genome, then complete genomes, then drafts
#   hd-entero_n_other_all   all complete genomes of the RefSeq, plus each species' reference genome
# By default each variant is made with 'ftgenall' (the k-mer matching database, the filtering
# database and the FT database), 'dbinfo' and 'ftdbinfo', then 'gddb' and 'gdftdb', which add
# the positions of the genome distributions to the two database files, and their info goals
# 'gddbinfo' and 'gdftdbinfo'. Goals given as arguments replace the whole list, e.g.
#   sh bin/makehdentero.sh db dbinfo
# The variable PROJECTS restricts the variants, e.g.
#   PROJECTS=hd-entero_n_other_deep sh bin/makehdentero.sh
# The largest variant goes last, so the others are done should it fail.
if [ -z "$1" ]
  then
	goals="ftgenall dbinfo ftdbinfo gddb gdftdb gddbinfo gdftdbinfo"
  else
  	goals="$@"
fi

projects=${PROJECTS:-"hd-entero_n_other hd-entero_n_other_deep hd-entero_n_other_all"}

for project in $projects
do
	for goal in $goals
	do
		case "$goal" in
			gd*) execution=gd ;;
			*) execution=db ;;
		esac
		mvn exec:exec@$execution -Dname=$project -Dgoal=$goal
	done
done
