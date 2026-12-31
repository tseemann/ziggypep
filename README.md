[![CI](https://github.com/tseemann/ziggypep/workflows/CI/badge.svg)](https://github.com/tseemann/ziggypep/actions)
[![GitHub release](https://img.shields.io/github/release/tseemann/ziggypep.svg)](https://github.com/tseemann/ziggypep/releases)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Conda](https://img.shields.io/conda/dn/bioconda/ziggypep.svg)](https://anaconda.org/bioconda/ziggypep)
[![Language: Perl 5](https://img.shields.io/badge/Language-Perl%205-blue.svg)](https://www.perl.org/)

# ziggypep

Identify signal peptides in bacterial protein sequences

## Description

<img src="ziggypep-logo.jpg" width="256" align="right" />

I want to make a free, unencumbered tool to
identify signal peptides in bacterial protein sequences.
The existing tools are either not open source,
require an academic licence, only have a 
webserver, or not installable in Bioconda.

Ziggypep uses a fast, zero-dependency bacterial
von Heijne (-13..+1) position weight matrix (PWM)
with n-region charge and downstream hydropathy scoring.
On a homology-reduced held-out bacterial test set
(SignalP 6.0 Gram-positive and Gram-negative fold 2),
it achieves:
* **191/204 (93.6%)** sensitivity on the
  [positive bacterial test set](https://github.com/tseemann/ziggypep/blob/main/test/pos.faa)
  (**169/204, 82.8%** exact cleavage site accuracy)
* **569/597 (95.3%)** specificity on the
  [negative bacterial test set](https://github.com/tseemann/ziggypep/blob/main/test/neg.faa.bz2)

## Installation

```
conda install -c bioconda -c conda-forge ziggypep
```

## Quick start

```
% ziggypep test/test.faa.gz

WP_016198972.1  0
WP_271151124.1  0
WP_016198970.1  0
WP_016198969.1  0
WP_456262584.1  20      MLKRIIVFAAAFAFSASVYS
WP_016198967.1  0

# only list those with signal peptides
% ziggypep -s test/test.faa.gz

WP_456262584.1  20      MLKRIIVFAAAFAFSASVYS
WP_078792965.1  19      MQKKYLLPAAIFCITVSYA
WP_456262586.1  18      MNKLILLICSGIYTVSFA
WP_078792968.1  18      MKKIAVLITMLMTGIIFA
```

## Usage

### Input

You must provide bacterial protein FASTA files:
```
>WP_016198972.1 
MEQNITLVWENCLSFMRDNLNSIEEKEGVNKLDDSFDLL
LSLLSAALKKNIGKGVKLWYSVMENKPVGKIPPVTIQK
>WP_271151124.1
MVNIDSQLNAMLTFDNFIEGESNKFASTVARTIAKRPG
PDKVVLYVSSEKFIQQFVSAAKAQNKTDF
...
```
They can be compressed with `.gz` or `.bz2`.
You can provide multiple files if you like.
```
% ziggypep test/test.faa.gz test/pos.faa test/neg.faa.bz2 
```

### Output

Output is tab-separated 3 columns with no header.
* Column 1 = sequence name, from the `>` FASTA header
* Column 2 = length of signal peptide, 0 if none
* Column 3 = signal peptide sequence, empty if none
```
WP_456262584.1  20      MLKRIIVFAAAFAFSASVYS
WP_016198967.1  0
WP_078792965.1  19      MQKKYLLPAAIFCITVSYA
WP_016198966.1  0
```

### Options

```
  -h         Print this help
  -v         Print version and exit
  -C         Show citation and exit
  -q         No output while running, only errors
  -s         Only print positive results
  -t FLOAT   Minimum score threshold (default 7)
```

## Etymology

This tool finds signal peptides.
I like the name 
["Ziggy"](https://en.wiktionary.org/wiki/Ziggy) - I have
a family member with that name, I love 
[David Bowie's](https://en.wikipedia.org/wiki/David_Bowie) 
[Ziggy Stardust](https://en.wikipedia.org/wiki/Ziggy_Stardust_(character)).
Also, it rhymes with 
[Iggy Pop](https://en.wikipedia.org/wiki/Iggy_Pop)
who is also a rock legend who worked with Bowie in
his early career.
Ziggy was the 
["A.I"](https://en.wikipedia.org/wiki/List_of_Quantum_Leap_(1989_TV_series)_characters#Ziggy)
in the classic 1989 sci-fi series 
[Quantum Leap](https://en.wikipedia.org/wiki/Quantum_Leap_(1989_TV_series)).

## References

* [SignalP](https://github.com/fteufel/signalp-6.0)
* [Phobius](https://phobius.sbc.su.se/data.html)
* [Wikipedia](https://en.wikipedia.org/wiki/Signal_peptide)

## Feedback

File questions, bugs, or ideas on the 
[Issues page](https://github.com/tseemann/ziggypep/issues)

## License

[GPLv3](https://raw.githubusercontent.com/tseemann/ziggypep/master/LICENSE)

## Author

[Torsten Seemann](https://tseemann.github.io)
