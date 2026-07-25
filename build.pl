#!/usr/bin/perl
# ---------------------------------------------------------------------------
# Soru İngilizcesi — GERÇEK CÜMLE MOTORU
#
# data.js'i kalıplardan değil, Tatoeba açık korpusundan üretir:
#   * İngilizce soru cümlesi  -> gerçek insanların yazdığı cümle
#   * Türkçe karşılığı        -> gerçek insanların yaptığı çeviri
#
# Kullanım:
#   perl build.pl fetch     # Tatoeba dosyalarını indirir (~37 MB, bir kez)
#   perl build.pl           # data.js üretir
#
# Kaynak: https://downloads.tatoeba.org/exports/per_language/  (CC-BY 2.0 FR)
# ---------------------------------------------------------------------------
use strict;
use warnings;
use utf8;
binmode(STDOUT, ":utf8");
binmode(STDERR, ":utf8");

my $DIR    = $ENV{TAT_DIR} || "tatoeba";     # korpus klasörü
my $TARGET = $ENV{TARGET}  || 24000;         # kaç soru üretilecek
my $OUT    = "data.js";

# ---------------------------------------------------------------- fetch ----
if (@ARGV && $ARGV[0] eq "fetch") {
  mkdir $DIR unless -d $DIR;
  my %f = (
    "eng-tur_links.tsv" => "eng/eng-tur_links",
    "eng_sentences.tsv" => "eng/eng_sentences",
    "tur_sentences.tsv" => "tur/tur_sentences",
  );
  for my $name (sort keys %f) {
    next if -s "$DIR/$name";
    my $url = "https://downloads.tatoeba.org/exports/per_language/$f{$name}.tsv.bz2";
    print "indiriliyor: $name\n";
    system("curl -sS -L --max-time 600 -o \"$DIR/$name.bz2\" \"$url\"") == 0
      or die "indirme başarısız: $url\n";
    system("bunzip2 -f \"$DIR/$name.bz2\"") == 0 or die "bunzip2 başarısız\n";
  }
  print "tamam -> $DIR/\n";
  exit 0;
}

for my $n ("eng-tur_links.tsv", "eng_sentences.tsv", "tur_sentences.tsv") {
  -s "$DIR/$n" or die "eksik: $DIR/$n  (önce: perl build.pl fetch)\n";
}

# ------------------------------------------------------------- filtreler ---
# İngilizce cümle gerçek hayattan, tek cümlelik ve temiz mi?
sub ok_en {
  my ($s) = @_;
  return 0 unless $s =~ /\?$/;                       # soru olacak
  return 0 if $s =~ /["“”«»\[\]{}<>*_\\|@#~^]/;      # alıntı/işaret kirliliği
  return 0 unless $s =~ /^[A-Za-z]/;                 # harfle başlasın
  return 0 unless $s =~ /^[A-Za-z0-9 ,.:;'’\-\/%\$&!?()]+$/;
  my @w = split /\s+/, $s;
  return 0 if @w < 3 || @w > 14;                     # çok kısa / çok uzun
  return 0 if $s =~ /\b[A-Z]{3,}\b/;                 # BAĞIRAN kısaltmalar
  # birden fazla cümle (kısaltmalar hariç)
  my $t = $s;
  $t =~ s/\b(Mr|Mrs|Ms|Dr|St|Mt|Jr|Sr|vs|etc)\.//g;
  return 0 if $t =~ /[.!?]\s+\S/;
  return 0 if $t =~ /\?.*\?/;                        # iki soru bir arada
  return 1;
}

# Türkçe çeviri de soru mu, temiz mi?
sub ok_tr {
  my ($s) = @_;
  return 0 unless $s =~ /\?$/;
  return 0 if $s =~ /["“”«»\[\]{}<>*_\\|@#~^]/;
  return 0 unless $s =~ /^[A-Za-zÇĞİÖŞÜçğıöşü]/;
  return 0 unless $s =~ /^[A-Za-zÇĞİÖŞÜçğıöşü0-9 ,.:;'’\-\/%\$&!?()]+$/;
  my @w = split /\s+/, $s;
  return 0 if @w < 2 || @w > 16;
  my $t = $s;
  $t =~ s/\b(Bay|Bayan|Dr|Prof)\.//g;
  return 0 if $t =~ /[.!?]\s+\S/;
  return 0 if $t =~ /\?.*\?/;
  return 1;
}

# ---------------------------------------------------------- kategoriler ----
# Gerçek cümlelerde "soru işlevi" dilbilgisinden okunur.
my %CATS = (
  c1 => "Ne / Hangi",
  c2 => "Nasıl",
  c3 => "Neden",
  c4 => "Kim / Nerede / Ne zaman",
  c5 => "Rica, izin, teklif",
  c6 => "Evet – hayır",
  c7 => "Eklenti & günlük",
);

sub categorize {
  my ($s) = @_;
  my $l = lc $s;
  $l =~ s/[^a-z0-9' ]//g;
  $l =~ s/^\s+|\s+$//g;

  # eklenti soru: "..., isn't it?", "..., right?", "..., okay?"
  return "c7" if $s =~ /,\s*(right|okay|ok|yes|no|huh|eh)\s*\?$/i;
  return "c7" if $s =~ /,\s*(is|are|am|was|were|do|does|did|have|has|had|will|would|can|could|should|shall|must)(n't| not)?\s+(it|he|she|they|we|you|i|there|that|this)\s*\?$/i;

  # rica / izin / teklif
  return "c5" if $l =~ /^(can|could|would|will|may|shall)\s+(you|i|we)\b/;
  return "c5" if $l =~ /^(do|would)\s+you\s+mind\b/;
  return "c5" if $l =~ /^(how about|what about|why don't (you|we|i)|shall we|let's)\b/;
  return "c5" if $l =~ /^(would you like|do you want me to|may i)\b/;

  # neden
  return "c3" if $l =~ /^(why|how come)\b/;
  return "c3" if $l =~ /^what\s+.*\bfor\b$/;

  # nasıl
  return "c2" if $l =~ /^how\b/;

  # kim / nerede / ne zaman
  return "c4" if $l =~ /^(who|whom|whose|where|when)\b/;

  # ne / hangi
  return "c1" if $l =~ /^(what|which)\b/;

  # evet-hayır
  return "c6" if $l =~ /^(do|does|did|is|are|am|was|were|have|has|had|will|would|can|could|should|shall|must|may|might|isn't|aren't|don't|doesn't|didn't|wasn't|weren't|haven't|hasn't|won't|wouldn't|couldn't|shouldn't|can't|ain't)\b/;

  return "c7";
}

# ------------------------------------------------------------- zorluk ------
sub difficulty {
  my ($en) = @_;
  my $l = lc $en;
  my @w = split /\s+/, $en;
  my $s = scalar(@w) * 10 + int(length($en) / 4);
  $s += 14 if $l =~ /\bwould\b|\bcould\b|\bmight\b/;
  $s += 12 if $l =~ /\bif\b|\bwere\b|\bhad not\b|\bhadn't\b/;
  $s += 9  if $l =~ /\bhave you\b|\bhas \b|\bhad \b|\bbeen\b/;
  $s += 8  if $l =~ /\bthat\b|\bwhich\b|\bwhile\b|\bbecause\b|\bwhether\b/;
  $s += 6  if $l =~ /\bwhen\b|\bbefore\b|\bafter\b|\bduring\b/;
  $s += 7  if $l =~ /,/;
  $s += 6  if $l =~ /\bnobody\b|\bnever\b|\bnot\b|\bwithout\b/;
  $s += 5  if $l =~ /\bexactly\b|\bstill\b|\banyone\b|\banything\b/;
  $s += 6  if $l =~ /\bof\b.*\bof\b|\babout\b.*\bthat\b/;
  return $s;
}

sub norm {                       # tekrar yakalamak için sadeleştirilmiş anahtar
  my ($s) = @_;
  $s = lc $s;
  $s =~ s/[^a-z0-9çğıöşü ]//g;
  $s =~ s/\s+/ /g;
  $s =~ s/^ | $//g;
  return $s;
}

# --------------------------------------------------------------- oku -------
print "korpus okunuyor...\n";

my %TR;                                          # tur id -> cümle
open my $ft, "<:encoding(UTF-8)", "$DIR/tur_sentences.tsv" or die $!;
while (<$ft>) {
  chomp;
  my ($id, undef, $s) = split /\t/, $_, 3;
  next unless defined $s;
  $s =~ s/\s+$//;
  next unless ok_tr($s);
  $TR{$id} = $s;
}
close $ft;
printf "  türkçe soru cümlesi: %d\n", scalar keys %TR;

my %LINK;                                        # eng id -> [tur id...]
open my $fl, "<:encoding(UTF-8)", "$DIR/eng-tur_links.tsv" or die $!;
while (<$fl>) {
  chomp;
  my ($e, $t) = split /\t/;
  next unless defined $t && exists $TR{$t};
  push @{ $LINK{$e} }, $t;
}
close $fl;
printf "  çevirisi olan ingilizce id: %d\n", scalar keys %LINK;

my @rows;
my (%seen_en, %seen_tr);
open my $fe, "<:encoding(UTF-8)", "$DIR/eng_sentences.tsv" or die $!;
while (<$fe>) {
  chomp;
  my ($id, undef, $s) = split /\t/, $_, 3;
  next unless defined $s;
  $s =~ s/\s+$//;
  next unless $LINK{$id};
  next unless ok_en($s);

  my $k = norm($s);
  next if $seen_en{$k}++;

  # en uygun çeviri: en kısa olan (en doğrudan karşılık)
  my ($tr) = sort { length($a) <=> length($b) } map { $TR{$_} } @{ $LINK{$id} };
  next unless $tr;
  my $tk = norm($tr);
  next if ($seen_tr{$tk} || 0) >= 2;             # aynı türkçe en çok 2 kez
  $seen_tr{$tk}++;

  push @rows, [ $s, $tr, categorize($s), "", difficulty($s) ];
}
close $fe;
printf "  filtreden geçen gerçek soru: %d\n", scalar @rows;

# ------------------------------------------------- Tom dengesi + seçim -----
# Tatoeba'da cümlelerin çoğu "Tom" ile başlar; tek isim tekrarını sınırlıyoruz.
my (@tom, @other);
for my $r (@rows) { ($r->[0] =~ /\bTom\b/) ? push(@tom, $r) : push(@other, $r) }
printf "  (Tom içeren: %d / diğer: %d)\n", scalar @tom, scalar @other;

my $tom_cap = int($TARGET * 0.15);
@$_ = sort { $a->[4] <=> $b->[4] } @$_ for (\@tom, \@other);

# her kategoriden dengeli çekmek için havuzlar
my %pool;
my $keep_tom = 0;
for my $r (@other, @tom) {
  next if $r->[0] =~ /\bTom\b/ && ++$keep_tom > $tom_cap;
  push @{ $pool{ $r->[2] } }, $r;
}
for my $c (keys %pool) {
  @{ $pool{$c} } = sort { $a->[4] <=> $b->[4] } @{ $pool{$c} };
  printf "  %-4s %-26s %6d\n", $c, $CATS{$c}, scalar @{ $pool{$c} };
}

# Her kategoriden eşit sayıda, havuzun TAMAMINA yayılarak seç (adım örneklemesi):
# böylece hem tür dengesi hem de kolaydan zora tüm zorluk aralığı temsil edilir.
my @cids  = sort keys %pool;
my $quota = int($TARGET / scalar @cids) + 1;
my @final;
for my $c (@cids) {
  my $p    = $pool{$c};
  my $have = scalar @$p;
  my $take = $have < $quota ? $have : $quota;
  my $step = $have / $take;
  push @final, $p->[ int($_ * $step) ] for 0 .. $take - 1;
}

# aynı zorluktakileri alfabetik değil, sabit-rastgele sırala
# (yoksa arka arkaya 40 tane "Are you ...?" gelir)
sub shuffle_key {
  my ($s) = @_;
  my $h = 2166136261;
  $h = (($h ^ ord $_) * 16777619) % 4294967296 for split //, $s;
  return $h;
}
my %sk = map { $_->[0] => shuffle_key($_->[0]) } @final;
@final = sort { $a->[4] <=> $b->[4] || $sk{ $a->[0] } <=> $sk{ $b->[0] } } @final;
splice(@final, $TARGET) if @final > $TARGET;
my $n = scalar @final;
for my $j (0 .. $n - 1) {
  $final[$j][3] = $j < $n / 3 ? "A" : $j < 2 * $n / 3 ? "B" : "C";
}

# ------------------------------------------------------------- yaz --------
sub jstr {
  my ($s) = @_;
  $s =~ s/\\/\\\\/g;
  $s =~ s/"/\\"/g;
  return "\"$s\"";
}

open my $out, ">:encoding(UTF-8)", $OUT or die $!;
print $out "// Tatoeba (CC-BY 2.0 FR) korpusundan üretildi — build.pl\n";
print $out "window.CATS={", join(",", map { "$_:" . jstr($CATS{$_}) } sort keys %CATS), "};\n";
print $out "window.DATA=[\n";
print $out join(",\n", map { "[" . jstr($_->[0]) . "," . jstr($_->[1]) . ",\"$_->[2]\",\"$_->[3]\",$_->[4]]" } @final);
print $out "\n];\n";
close $out;

printf "\n%s yazıldı: %d gerçek soru (%d..%d zorluk)\n",
  $OUT, $n, $final[0][4], $final[-1][4];
