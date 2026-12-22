#!/bin/bash
# CONTROLLA: fa l'elenco dei file e segnala doppioni e file rovinati.
# LEGGE SOLTANTO: non sposta e non cancella niente.
#   bash controlla.sh                        -> Scrivania, Documenti e Download
#   bash controlla.sh "/Volumes/NOME"        -> una scheda, una chiavetta o un disco
#   bash controlla.sh ~/Documents ~/Movies   -> le cartelle che vuoi tu
# Crea sulla Scrivania il file elenco_file.txt (nomi, dimensioni e date: non il contenuto).
O="${ELENCO:-$HOME/Desktop/elenco_file.txt}"
[ $# -eq 0 ] && set -- "$HOME/Desktop" "$HOME/Documents" "$HOME/Downloads"
for D in "$@"; do [ -d "$D" ] || { echo "Non trovo la cartella: $D"; exit 1; }; done
/usr/bin/perl - "$O" "$@" <<'PL'
use strict; use warnings; use File::Find; use Digest::MD5; use POSIX 'strftime';
$|=1; my($out,@roots)=@ARGV; s{(.)/+$}{$1} for @roots; my(@f,%by,$dot,%pack); $dot=0;
print "1/3 Cerco i file...\n";
my %root=map{$_=>1}@roots;
for(@roots){ opendir(my $t,$_) or die "Non riesco ad aprire $_ ($!).\nSe il Mac chiede il permesso premi OK, poi riprova. Vedi 'Problemi comuni' nella guida.\n"; closedir $t }
my %visto; find({no_chdir=>1,wanted=>sub{
  my $p=$File::Find::name; my($n)=$p=~m{([^/]+)$};
  return if $root{$p} || $p eq $out;
  if($n=~/^\./){ $dot++; $File::Find::prune=1 if -d $p && !-l $p; return }
  return if -l $p || $visto{$p}++;
  if(-d _ && $n eq 'node_modules'){ $File::Find::prune=1; return }
  if(-d _ && $n=~/\.(app|photoslibrary|fcpbundle|imovielibrary|bundle|musiclibrary|tvlibrary|band|logicx|lrdata|sparsebundle|pages|numbers|key|xcodeproj)$/i){ $pack{$p}=1; $File::Find::prune=1; return }
  my @s=lstat $p; 
  if(!@s){ push @f,{p=>$p,s=>-1,m=>0,e=>'ILLEGGIBILE'}; return }
  return unless -f _;
  push @f,{p=>$p,s=>$s[7],m=>$s[9],e=>'ok'};
}},@roots);
print "    trovati ".@f." file\n2/3 Controllo se sono rovinati...\n";
my $i=0;
for my $x(@f){ $i++; print "    $i/".@f."\r" if $i%50==0; next if $x->{s}<0;
  if($x->{s}==0){$x->{e}='ZERO_BYTE';next}
  $x->{e}=check($x); push @{$by{$x->{s}}},$x if $x->{e} ne 'ILLEGGIBILE';
}
print "\n3/3 Confronto i possibili doppioni (la parte lunga)...\n";
my @g; for my $s(keys %by){ my %h; push @{$h{$_->{q}}},$_ for @{$by{$s}}; push @g,grep{@$_>1}values %h }
my($tot,$done)=(0,0); $tot+=$_->{s} for map{@$_}@g;
for my $x(map{@$_}@g){ $x->{h}=md5($x->{p}); if(!$x->{h}){$x->{e}='ILLEGGIBILE'}
  $done+=$x->{s}; printf "    %d%% di %.1f GB\r",100*$done/($tot||1),$tot/1e9 }
open(my $o,'>',$out) or die "Non riesco a scrivere $out: $!\n";
print $o "#elenco v1 file=".@f." nascosti=$dot\n";
print $o join("\t",$_->{s},strftime('%Y-%m-%d',localtime $_->{m}),$_->{e},$_->{h}||'-',clean($_->{p}))."\n" for sort{$a->{p} cmp $b->{p}}@f;
print $o join("\t",0,'-','PACCHETTO','-',clean($_))."\n" for sort keys %pack;
close $o or die "Errore di scrittura: $!\n";
my %c; $c{$_->{e}}++ for @f; my %d; my($n,$b)=(0,0);
for(@f){ next unless $_->{h}; if($d{$_->{h}}++){$n++;$b+=$_->{s}} }
printf "\n\nFATTO. File: %d. Copie in piu: %d (%.1f GB).\n",scalar @f,$n,$b/1e9;
print "  $_: $c{$_}\n" for grep{$_ ne 'ok'}sort keys %c;
print "Ora dai a Claude questo file: $out\n";
sub clean{my $p=shift;$p=~s/[\t\r\n]/?/g; my $h=$ENV{HOME}||''; $p=~s{^\Q$h\E/}{~/} if $h;$p}
sub md5{ open(my $h,'<:raw',$_[0]) or return; my $d=Digest::MD5->new; eval{$d->addfile($h);1} or return; $d->hexdigest }
sub rd{ my($h,$pos,$n)=@_; seek($h,$pos,0) or return; my $b=''; while(length $b<$n){ my $r=sysread_($h,\$b,$n-length $b); return unless defined $r; last if !$r } $b }
sub sysread_{ my($h,$b,$n)=@_; read($h,$$b,$n,length $$b) }
sub check{ my $x=shift; my $s=$x->{s}; open(my $h,'<:raw',$x->{p}) or return 'ILLEGGIBILE';
  my $n=$s<65600?$s:65600; my $a=rd($h,0,$n); my $z=rd($h,$s-$n,$n);
  return 'ILLEGGIBILE' unless defined $a && defined $z && length $a==$n && length $z==$n;
  $x->{q}=Digest::MD5::md5_hex($a.$z);
  return 'SOLO_ZERI' if $s>=512 && $a!~/[^\0]/ && $z!~/[^\0]/;
  my($e)=lc($x->{p})=~/\.([a-z0-9]+)$/; $e||='';
  if($e=~/^jpe?g$/){ 
    return $a=~/^(\x89PNG|RIFF|GIF8|....ftyp)/s?'ok':'SOSPETTO_inizio' if $a!~/^\xFF\xD8/;
    return 'SOSPETTO_tagliato' if $z!~/\xFF\xD9/ && $a!~/MotionPhoto|MicroVideo/ }
  elsif($e eq 'png'){ return $a=~/^(\xFF\xD8|RIFF|....ftyp)/s?'ok':'SOSPETTO_inizio' if $a!~/^\x89PNG/; return 'SOSPETTO_tagliato' if $z!~/IEND/ }
  elsif($e eq 'pdf'){ return 'SOSPETTO_inizio' if substr($a,0,1024)!~/%PDF/; return 'SOSPETTO_tagliato' if $z!~/%%EOF/ }
  elsif($e=~/^(zip|docx|xlsx|pptx|3mf)$/){ return 'SOSPETTO_tagliato' if $z!~/PK\x05\x06/ && $a!~/^\xD0\xCF\x11\xE0/ }
  elsif($e=~/^(mp4|mov|m4v|heic)$/){ my($p,$moov,$c)=(0,0,0);
    while($p+8<=$s && $c++<10000){ my $b=rd($h,$p,$s-$p<16?$s-$p:16); return 'ILLEGGIBILE' unless defined $b;
      my($l,$t)=unpack('Na4',$b); 
      if($t!~/^[\w \xA9-]{4}$/){ return $moov?'ok':'SOSPETTO_inizio' }
      $moov=1 if $t eq 'moov'||$t eq 'meta';
      if($l==1){ return 'SOSPETTO_tagliato' if length $b<16; my($hi,$lo)=unpack('x8NN',$b); $l=$hi*4294967296+$lo }
      last if $l==0; return 'SOSPETTO_inizio' if $l<8; $p+=$l }
    return 'SOSPETTO_tagliato' if $p>$s || !$moov }
  'ok' }
PL
