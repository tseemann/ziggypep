#!/usr/bin/env perl
use strict;
use warnings;

# Train a bacterial von Heijne (-13..+1) log-odds PWM from SignalP 6.0 train_set.fasta
# Excludes fold 2 by default so test/pos.faa and test/neg.faa.bz2 remain held-out.

my $infile = shift @ARGV // 'train_set.fasta';
my $holdout_fold = shift @ARGV // '2';

my @AA = split //, 'ACDEFGHIKLMNPQRSTVWY';
my %IS_AA = map { $_ => 1 } @AA;
my ($START_OFF, $END_OFF) = (-13, 2); # -13 .. +1 (15 columns)
my $WIDTH = $END_OFF - $START_OFF;

my %bg;
my $bg_total = 0;
my @pos_cnt = map { {} } (0 .. $WIDTH - 1);
my $n_pos = 0;

open my $fh, '<', $infile or die "Can't open $infile: $!\n";
while (my $hdr = <$fh>) {
  my $aa = <$fh>;
  my $ss = <$fh>;
  last unless defined $aa && defined $ss;
  chomp($hdr, $aa, $ss);
  $aa = uc($aa);
  $hdr =~ s/^>//;
  my ($id, $org, $typ, $fold) = split /\|/, $hdr;
  next unless defined $fold;
  next unless $org eq 'POSITIVE' || $org eq 'NEGATIVE';
  next if $fold eq $holdout_fold;

  if ($typ eq 'NO_SP') {
    my $prefix = substr($aa, 0, 50);
    for my $c (split //, $prefix) {
      next unless $IS_AA{$c};
      $bg{$c}++;
      $bg_total++;
    }
  }
  elsif ($typ eq 'SP') {
    next unless $ss =~ m/^(S+)/;
    my $clv = length($1);
    next if $clv + $START_OFF < 0 || $clv + $END_OFF > length($aa);
    $n_pos++;
    for my $k (0 .. $WIDTH - 1) {
      my $c = substr($aa, $clv + $START_OFF + $k, 1);
      $pos_cnt[$k]{$c}++ if $IS_AA{$c};
    }
  }
}
close $fh;

die "Insufficient training data (n_pos=$n_pos, bg_total=$bg_total)\n"
  unless $n_pos > 0 && $bg_total > 0;

my %bg_p = map { $_ => (($bg{$_} // 0) + 1) / ($bg_total + @AA) } @AA;

print "# Bacterial Sec/SPI von Heijne (-13..+1) log2-odds PWM\n";
print "# Trained on SignalP 6.0 POSITIVE+NEGATIVE folds != $holdout_fold (n_pos=$n_pos)\n";
print join("\t", "POS", @AA), "\n";
for my $k (0 .. $WIDTH - 1) {
  my $off = $START_OFF + $k;
  my $label = $off < 0 ? $off : '+' . ($off + 1);
  my @vals = map {
    my $p = (($pos_cnt[$k]{$_} // 0) + 0.5) / ($n_pos + 0.5 * @AA);
    sprintf('%.3f', log($p / $bg_p{$_}) / log(2));
  } @AA;
  print join("\t", $label, @vals), "\n";
}
