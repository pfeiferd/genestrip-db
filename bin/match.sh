#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Matches the fastq files of a mapping file against a project's databases, by default
# with the goals 'match' (the plain database) and 'ftmatch' (the FT database). Each key
# of the mapping file gives a CSV file of its own under data/projects/<project>/csv.
#
# Usage: sh bin/match.sh <project> <fastq map> [<goal> ...]
#
#   <project>    e.g. 'tick-borne'.
#   <fastq map>  The mapping file, e.g. 'zecken.txt'. A name without a path is looked for
#                in data/projects/<project>/fastq and then in data/fastq. Its format is
#                described in Genestrip's README, section "Usage and goals".
#   <goal>       'match' and 'ftmatch' by default. Goals of Genestrip go through the
#                execution 'match', FT goals (named 'ft...') through 'ftmatch'.

if [ -z "$2" ]
  then
	echo "Usage: sh bin/match.sh <project> <fastq map> [<goal> ...]" >&2
	echo "  e.g. sh bin/match.sh tick-borne zecken.txt" >&2
	exit 1
fi

project=$1
fqmap=$2
shift 2

if [ -z "$1" ]
  then
	goals="match ftmatch"
  else
	goals="$@"
fi

for goal in $goals
do
	case "$goal" in
		gd*) execution=gdmatch ;;
		ft*) execution=ftmatch ;;
		*) execution=match ;;
	esac
	mvn exec:exec@$execution -Dfqmap=$fqmap -Dname=$project -Dgoal=$goal
done
