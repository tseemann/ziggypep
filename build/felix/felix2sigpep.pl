#!/usr/bin/env perl
use strict;
use warnings;

while (my $id = <>) {
  my $aa = <>;
  my $ss = <>;
  last unless defined $aa && defined $ss;
  next unless $id =~ m/\|SP\|/;
  next unless $ss =~ m/^(S+)/;
  print $id, substr($aa, 0, length($1)), "\n";
}
