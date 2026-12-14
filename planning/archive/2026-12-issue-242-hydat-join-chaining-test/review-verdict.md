# /code-check verdict (#242)

mode: branch
ended: enumeration
rounds: 10
inside-fix: yes
reviewed: 17994bec23376dd041b9b365ba311e27fdca844d
set: the 84 enumerated inputs: round 3's 35 inputs of the join verdict and the reader's join path, round 5's 26 reads of load_all() and the script's system.file() path (pkgload 1.5.2's source), and enumeration-startup.md's 23 startup reads and launch routes (?Startup, R --help), R's own arguments held to a closed set
