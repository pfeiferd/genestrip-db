#!/bin/sh
set -e

scriptdir=$(dirname "$0")

cd $scriptdir/..

# Matches the samples of data/fastq/marderhund.txt (data/fastq/Marderhund) against the
# databases racoon_dog and red_fox, by default with the goals 'match' and 'ftmatch'. Each
# barcode gives a CSV file of its own under data/projects/<project>/csv.
#
# Usage: sh bin/matchmarderhund.sh [<goal> ...]
#
# Each database holds one mammalian genome of 2.4 Gbp, hence the heap of 54G as for
# building them. Override with GS_MATCH_XMX if a machine has more or less.
: "${GS_MATCH_XMX:=54G}"

projects="racoon_dog red_fox"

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
		mvn exec:exec@$execution -Dfqmap=marderhund.txt -Dname=$project -Dgoal=$goal \
			-Dgs.match.xmx=$GS_MATCH_XMX
	done
done
