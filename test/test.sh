#!/usr/bin/env bats

setup () {
  name="ziggypep"
  bats_require_minimum_version 1.5.0
  dir=$(dirname "$BATS_TEST_FILENAME")
  cd "$dir"
  exe="$dir/../bin/$name"
}

@test "Script syntax check" {
  run -0 perl -c "$exe"
}
@test "Version" {
  run -0 "$exe" -v
  [[ "$output" =~ "$name " ]]
}
@test "Help" {
  run -0 "$exe" -h
  [[ "$output" =~ "peptide" ]]
  [[ "$output" =~ "-t FLOAT" ]]
}
@test "Citation" {
  run -0 "$exe" -C
  [[ "$output" =~ "Seemann" ]]
}
@test "No parameters" {
  run ! "$exe"
}
@test "Bad option" {
  run ! "$exe" --doesnotexist
}
@test "Bad threshold" {
  run ! "$exe" -t notanumber pos.faa
  [[ "$output" =~ "ERROR" ]]
}
@test "Null input" {
  run ! "$exe" /dev/null
  [[ "$output" =~ "ERROR" ]]
}
@test "Uncompressed input" {
  run -0 "$exe" pos.faa
  [[ "$output" =~ "P06279|POSITIVE|SP|clv=34" ]]
  [[ ! "$output" =~ "WARNING" ]]
}
@test "Gzipped input" {
  run -0 "$exe" test.faa.gz
  [[ "$output" =~ "WP_016198974.1" ]]
  [[ "$output" =~ "has non" ]]
  [[ "$output" =~ "does not" ]]
}
@test "Bzipped input" {
  run -0 "$exe" neg.faa.bz2
  [[ "$output" =~ "Q7PC63|POSITIVE|NO_SP" ]]
  [[ ! "$output" =~ "WARNING" ]]
}
@test "STDIN input" {
  run -0 "$exe" /dev/stdin < neg.faa.bz2
  [[ "$output" =~ "is $name" ]]
  [[ "$output" =~ "Q7PC63|POSITIVE|NO_SP" ]]
}
@test "Quiet mode -q" {
  run -0 "$exe" -q pos.faa
  [[ ! "$output" =~ "is $name" ]]
  [[ "$output" =~ "P06279|POSITIVE|SP|clv=34" ]]
}
@test "Signals only -s" {
  run -0 "$exe" -s pos.faa
  [[ "$output" =~ "P06279|POSITIVE|SP|clv=34" ]]
  run -0 "$exe" -s neg.faa.bz2
  [[ ! "$output" =~ "Q7PC63|POSITIVE|NO_SP" ]]
}
@test "Threshold option -t" {
  run -0 "$exe" -q -s -t 100 pos.faa
  [[ -z "$output" ]]
  run -0 "$exe" -q -s -t 3 pos.faa
  [[ "$output" =~ "P06279|POSITIVE|SP|clv=34" ]]
}
@test "TSV prediction output" {
  run -0 "$exe" -q -s pos.faa
  [[ "$output" =~ $'P06279|POSITIVE|SP|clv=34\t34\tMLTFHRIIRKGWMFLLAFLLTALLFCPTGQPAKA' ]]
}
@test "Empty FASTA header" {
  run ! bash -c 'printf ">seq1\nMAAAA\n>\nMTTTT\n" | "$1" /dev/stdin' _ "$exe"
  [[ "$output" =~ "ERROR" ]]
}
@test "Truncated gzip input" {
  run ! bash -c 'head -c 100 test.faa.gz | "$1" /dev/stdin' _ "$exe"
  [[ "$output" =~ "ERROR" ]]
}
@test "DNA input" {
  run ! bash -c 'printf ">dna1\nATGGCTAGCTAGCTAGCTAGCTAGCTAGCTAG\n" | "$1" /dev/stdin' _ "$exe"
  [[ "$output" =~ "ERROR" ]]
  [[ "$output" =~ "DNA" ]]
}
