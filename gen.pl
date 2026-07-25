#!/usr/bin/perl
# Soru İngilizcesi - 20.000 takip/derinleştirme sorusu üretici
use strict; use warnings; use utf8;
binmode(STDOUT, ':encoding(UTF-8)');

# ---------------------------------------------------------------- Türkçe ekler
# kalın ünlüyle bitmesine rağmen ince ek alan alıntı kelimeler (hayali, alkolü, şefkate)
my %FRONT = ("hayal"=>1, "alkol"=>1, "şefkat"=>1, "ishal"=>1);

sub forms {
  my ($base, $stem2, $p3) = @_;
  $stem2 = '' unless defined $stem2; $p3 ||= 0;
  my @ch = split //, $base;
  my $lv = 'a';
  for my $c (reverse @ch) { if ($c =~ /[aeıioöuü]/) { $lv = $c; last } }
  my $front = ($lv =~ /[eiöü]/ || $FRONT{$base}) ? 1 : 0;
  my $round = ($lv =~ /[oöuü]/) ? 1 : 0;
  my $hi = $front ? ($round ? 'ü' : 'i') : ($round ? 'u' : 'ı');
  my $lo = $front ? 'e' : 'a';
  my $last = $ch[-1];
  my $ev = ($last =~ /[aeıioöuü]/) ? 1 : 0;
  my $d  = ($last =~ /[fstkçşhp]/) ? 't' : 'd';
  my $vs = $stem2 ne '' ? $stem2 : $base;
  my %f = (base => $base);
  if ($p3) {                                    # zaten 3. tekil iyelikli (baş ağrısı)
    $f{acc} = $base."n".$hi;      $f{dat} = $base."n".$lo;
    $f{loc} = $base."nd".$lo;     $f{abl} = $base."nd".$lo."n";
    $f{ins} = $base."yl".$lo;     $f{gen} = $base."n".$hi."n";
    $f{p3}  = 1;
  } else {
    $f{acc} = $ev ? $base."y".$hi : $vs.$hi;
    $f{dat} = $ev ? $base."y".$lo : $vs.$lo;
    $f{loc} = $base.$d.$lo;
    $f{abl} = $base.$d.$lo."n";
    $f{ins} = $ev ? $base."yl".$lo : $base."l".$lo;
    $f{gen} = $ev ? $base."n".$hi."n" : $vs.$hi."n";
    # 2. tekil iyelik: sesliyle bitende sadece -n (para -> paran), ünsüzde -ın (kriz -> krizin)
    my $p2 = $ev ? $base."n" : $vs.$hi."n";
    my @p = split //, $p2; my $plv = 'a';
    for my $c (reverse @p) { if ($c =~ /[aeıioöuü]/) { $plv = $c; last } }
    my $pf = ($plv =~ /[eiöü]/) ? 1 : 0; my $pr = ($plv =~ /[oöuü]/) ? 1 : 0;
    my $phi = $pf ? ($pr ? 'ü' : 'i') : ($pr ? 'u' : 'ı');
    my $plo = $pf ? 'e' : 'a';
    $f{p2}    = $p2;             $f{p2acc} = $p2.$phi;
    $f{p2dat} = $p2.$plo;        $f{p2loc} = $p2."d".$plo;
    $f{p2abl} = $p2."d".$plo."n";$f{p2ins} = $p2."l".$plo;
    $f{p2gen} = $p2.$phi."n";
  }
  return \%f;
}

# ---------------------------------------------------------------- KONULAR (T)
# olay/dönem niteliğinde konular: "sırasında / ne kadar sürdü / kaç kez oldu" şablonları
# yalnızca bunlarla eşleşir (yoksa "para ne kadar sürdü" gibi anlamsız cümleler çıkar)
my %EV = map { $_ => 1 } (
 "crisis","situation","decision","problem","move","breakup","loss","exam","trip","interview",
 "argument","fight","illness","appointment","panic","accident","injury","meeting","project",
 "betrayal","apology","change","marriage","divorce","misunderstanding","conflict","treatment",
 "therapy","diagnosis","phone call","message","email","return","departure","mistake","promise",
 "agreement","contract","choice","fever","migraine",
);
# [ EN bare, uncountable?, TR, yumuşayan gövde, p3 ]
my @T = map { my @a=@$_; { enb=>$a[0], u=>$a[1], tr=>$a[2], st=>($a[3]//''), p3=>($a[4]//0),
                           ev=>($EV{$a[0]} ? 1 : 0) } } (
 ["crisis",0,"kriz"],["situation",0,"durum"],["decision",0,"karar"],["problem",0,"sorun"],
 ["relationship",0,"ilişki"],["job",0,"iş"],["treatment",0,"tedavi"],["sleep",1,"uyku"],
 ["plan",0,"plan"],["move",0,"taşınma"],["breakup",0,"ayrılık","ayrılığ"],["loss",0,"kayıp","kayb"],
 ["money",1,"para"],["health",1,"sağlık","sağlığ"],["family",0,"aile"],
 ["friendship",0,"arkadaşlık","arkadaşlığ"],["school",0,"okul"],["exam",0,"sınav"],
 ["trip",0,"yolculuk","yolculuğ"],["interview",0,"görüşme"],["argument",0,"tartışma"],
 ["fight",0,"kavga"],["illness",0,"hastalık","hastalığ"],["medication",1,"ilaç","ilac"],
 ["appointment",0,"randevu"],["therapy",1,"terapi"],["panic",1,"panik","paniğ"],
 ["anxiety",1,"kaygı"],["anger",1,"öfke"],["fear",0,"korku"],
 ["loneliness",1,"yalnızlık","yalnızlığ"],["habit",0,"alışkanlık","alışkanlığ"],
 ["sport",1,"spor"],["diet",0,"diyet"],["debt",0,"borç","borc"],["rent",1,"kira"],
 ["home",0,"ev"],["boss",0,"patron"],["project",0,"proje"],["meeting",0,"toplantı"],
 ["email",0,"e-posta"],["phone call",0,"arama"],["message",0,"mesaj"],["promise",0,"söz"],
 ["trust",1,"güven"],["betrayal",0,"ihanet"],["apology",0,"özür","özr"],["change",0,"değişim"],
 ["choice",0,"seçim"],["goal",0,"hedef"],["dream",0,"hayal"],
 ["regret",1,"pişmanlık","pişmanlığ"],["guilt",1,"suçluluk","suçluluğ"],
 ["shame",1,"utanç","utanc"],["pride",1,"gurur"],["hope",1,"umut","umud"],
 ["courage",1,"cesaret"],["patience",1,"sabır","sabr"],["stress",1,"stres"],
 ["pressure",1,"baskı"],["conflict",0,"çatışma"],["misunderstanding",0,"yanlış anlaşılma"],
 ["silence",1,"sessizlik","sessizliğ"],["distance",1,"mesafe"],["routine",0,"rutin"],
 ["responsibility",0,"sorumluluk","sorumluluğ"],["mistake",0,"hata"],["accident",0,"kaza"],
 ["injury",0,"yaralanma"],["pain",1,"ağrı"],["migraine",0,"migren"],["diagnosis",0,"teşhis"],
 ["expectation",0,"beklenti"],["disappointment",1,"hayal kırıklığı","",1],["report",0,"rapor"],["result",0,"sonuç","sonuc"],
 ["process",0,"süreç","sürec"],["need",0,"ihtiyaç","ihtiyac"],["limit",0,"sınır"],
 ["rule",0,"kural"],["agreement",0,"anlaşma"],["contract",0,"sözleşme"],["salary",0,"maaş"],
 ["career",0,"kariyer"],["education",1,"eğitim"],["sacrifice",0,"fedakârlık","fedakârlığ"],["jealousy",1,"kıskançlık","kıskançlığ"],
 ["compassion",1,"şefkat"],["return",0,"dönüş"],["departure",0,"gidiş"],
 ["marriage",0,"evlilik","evliliğ"],["divorce",0,"boşanma"],["child",0,"çocuk","çocuğ"],
 ["childhood",1,"çocukluk","çocukluğ"],["memory",0,"anı"],["story",0,"hikâye"],
 ["truth",1,"gerçek","gerçeğ"],["lie",0,"yalan"],["secret",0,"sır","sırr"],
 ["feeling",0,"duygu"],["thought",0,"düşünce"],["doubt",0,"şüphe"],["question",0,"soru"],
 ["answer",0,"cevap","cevab"],["support",1,"destek","desteğ"],["longing",1,"özlem"],
 ["belief",0,"inanç","inanc"],["identity",0,"kimlik","kimliğ"],["future",1,"gelecek","geleceğ"],
 ["past",1,"geçmiş"],["addiction",0,"bağımlılık","bağımlılığ"],["alcohol",1,"alkol"],
 ["smoking",1,"sigara"],["weight",1,"kilo"],["appetite",1,"iştah"],["energy",1,"enerji"],
 ["motivation",1,"motivasyon"],
);

# ---------------------------------------------------------------- BELİRTİLER (S)
# [ EN (artikelli hâliyle), TR, yumuşayan gövde, p3 ]
my @S = map { my @a=@$_; { en=>$a[0], tr=>$a[1], st=>($a[2]//''), p3=>($a[3]//0) } } (
 ["the excessive sleepiness","aşırı uyku"],["the insomnia","uykusuzluk","uykusuzluğ"],
 ["the fatigue","yorgunluk","yorgunluğ"],["the dizziness","baş dönmesi","",1],
 ["the shortness of breath","nefes darlığı","",1],["the chest pain","göğüs ağrısı","",1],
 ["the fast heartbeat","çarpıntı"],["the nausea","bulantı"],["the vomiting","kusma"],
 ["the fever","ateş"],["the cough","öksürük","öksürüğ"],["the itching","kaşıntı"],
 ["the rash","döküntü"],["the weight loss","kilo kaybı","",1],
 ["the weight gain","kilo artışı","",1],["the loss of appetite","iştahsızlık","iştahsızlığ"],
 ["the forgetfulness","unutkanlık","unutkanlığ"],["the irritability","sinirlilik","sinirliliğ"],
 ["the restlessness","huzursuzluk","huzursuzluğ"],["the weakness","halsizlik","halsizliğ"],
 ["the nightmare","kâbus"],["the tremor","titreme"],["the numbness","uyuşma"],
 ["the blurred vision","bulanık görme"],["the back pain","sırt ağrısı","",1],
 ["the stomach ache","mide ağrısı","",1],["the diarrhoea","ishal"],
 ["the constipation","kabızlık","kabızlığ"],["the swelling","şişlik","şişliğ"],
 ["the hair loss","saç dökülmesi","",1],["the night sweating","gece terlemesi","",1],
 ["the low mood","çökkünlük","çökkünlüğ"],["the crying spell","ağlama nöbeti","",1],
 ["the panic attack","panik atağı","",1],
 ["the concentration problem","dikkat dağınıklığı","",1],["the muscle pain","kas ağrısı","",1],
);

# ---------------------------------------------------------------- KİŞİLER (P)
my @P = map { my @a=@$_; { en=>$a[0], tr=>$a[1] } } (
 ["your brother","kardeşin"],["your sister","kız kardeşin"],["your mother","annen"],
 ["your father","baban"],["your partner","eşin"],["your wife","karın"],["your husband","kocan"],
 ["your boyfriend","erkek arkadaşın"],["your girlfriend","kız arkadaşın"],
 ["your best friend","en yakın arkadaşın"],["your boss","patronun"],
 ["your colleague","iş arkadaşın"],["your teacher","öğretmenin"],["your doctor","doktorun"],
 ["your therapist","terapistin"],["your neighbour","komşun"],["your son","oğlun"],
 ["your daughter","kızın"],["your child","çocuğun"],["your grandmother","babaannen"],
 ["your grandfather","deden"],["your uncle","amcan"],["your aunt","halan"],
 ["your cousin","kuzenin"],["your landlord","ev sahibin"],["your manager","müdürün"],
 ["your classmate","sınıf arkadaşın"],["your roommate","oda arkadaşın"],
 ["your ex","eski sevgilin"],["your family","ailen"],["your friend","arkadaşın"],
 ["your mother-in-law","kayınvaliden"],["your team","ekibin"],["your lawyer","avukatın"],
 ["your coach","koçun"],
);

# ---------------------------------------------------------------- DUYGULAR (F)
my @F = map { my @a=@$_; { en=>$a[0], tr=>$a[1] } } (
 ["alone","yalnız"],["guilty","suçlu"],["helpless","çaresiz"],["tired","yorgun"],
 ["empty","boş"],["worthless","değersiz"],["safe","güvende"],["uneasy","huzursuz"],
 ["angry","kızgın"],["sad","üzgün"],["happy","mutlu"],["confused","şaşkın"],
 ["hopeless","umutsuz"],["hopeful","umutlu"],["tense","gergin"],["burned out","tükenmiş"],
 ["rejected","reddedilmiş"],["misunderstood","anlaşılmamış"],["abandoned","terk edilmiş"],
 ["blamed","suçlanmış"],["appreciated","takdir edilmiş"],["invisible","görünmez"],
 ["strong","güçlü"],["weak","zayıf"],["lost","kaybolmuş"],["stuck","sıkışmış"],
 ["free","özgür"],["ashamed","utanmış"],["regretful","pişman"],["jealous","kıskanç"],
 ["hurt","kırgın"],["disappointed","hayal kırıklığına uğramış"],["overwhelmed","bunalmış"],
 ["calm","sakin"],["relieved","rahatlamış"],
);

# ---------------------------------------------------------------- ZAMANLAR (M)
my @M = map { my @a=@$_; { en=>$a[0], tr=>$a[1] } } (
 ["last night","dün gece"],["that day","o gün"],["that morning","o sabah"],
 ["after the trip","yolculuktan sonra"],["before the trip","yolculuktan önce"],
 ["when you came back to Turkey","Türkiye'ye döndüğünde"],["when you were a child","çocukken"],
 ["during the winter","kış boyunca"],["last week","geçen hafta"],["last month","geçen ay"],
 ["last year","geçen yıl"],["this morning","bu sabah"],["in the beginning","başlangıçta"],
 ["at the end","sonunda"],["for the first time","ilk kez"],["since then","o zamandan beri"],
 ["right after it happened","olay olduktan hemen sonra"],
 ["while you were abroad","yurt dışındayken"],
 ["after you started the medication","ilaca başladıktan sonra"],
 ["before you saw the doctor","doktoru görmeden önce"],
 ["during the argument","tartışma sırasında"],["after the funeral","cenazeden sonra"],
 ["when you moved out","evden çıktığında"],["when you lost your job","işini kaybettiğinde"],
 ["the day it started","başladığı gün"],["the night before","bir önceki gece"],
 ["in the last three months","son üç ayda"],["over the past year","geçen yıl boyunca"],
 ["after the diagnosis","teşhisten sonra"],["when you were alone","yalnız kaldığında"],
 ["while you were driving","araba kullanırken"],
 ["after you told your family","ailene söyledikten sonra"],["in those days","o günlerde"],
 ["by the time you noticed it","fark ettiğinde"],["on your first day back","döndüğün ilk gün"],
);

# ---------------------------------------------------------------- ŞABLONLAR
my %CAT = (
 c1 => ["Açıklayıcı", [
  ["What exactly do you mean by %Tb%?","%T% derken tam olarak neyi kastediyorsun?"],
  ["Could you explain what %Tb% means to you?","%T% senin için ne anlama geliyor, açıklayabilir misin?"],
  ["When you say %Tb%, what comes to your mind first?","%T% dediğinde aklına ilk ne geliyor?"],
  ["Can you give me a concrete example of %T%?","%T% için bana somut bir örnek verebilir misin?"],
  ["What does %Tp% look like in daily life?","%T:p2% günlük hayatta nasıl görünüyor?"],
  ["How would you describe %Tp% in one sentence?","%T:p2acc% tek bir cümleyle nasıl anlatırsın?"],
  ["Which part of %Tp% is still unclear?","%T:p2gen% hangi kısmı hâlâ belirsiz?"],
  ["Which %Tb% are you talking about exactly?","Tam olarak hangi %T:abl% bahsediyorsun?"],
  ["How long have you been calling it %Tb%?","Buna ne zamandan beri %T% diyorsun?"],
  ["Who else uses the word %Tb% for this?","Bunun için %T% kelimesini başka kim kullanıyor?"],
  ["Why did you choose the word %Tb%?","Neden %T% kelimesini seçtin?"],
  ["What would someone else call %Tp%?","Başkası %T:p2dat% ne derdi?"],
  ["Can you describe %Tp% without using that word?","%T:p2acc% o kelimeyi kullanmadan anlatabilir misin?"],
  ["What is the difference between %T% and stress for you?","Senin için %T% ile stres arasındaki fark nedir?"],
  ["When did you start seeing it as %Tb%?","Bunu ne zaman %T% olarak görmeye başladın?"],
  ["What exactly happened with %Tp%?","%T:p2ins% tam olarak ne oldu?"],
  ["Which part of the story is about %T%?","Hikâyenin hangi kısmı %T:ins% ilgili?"],
  ["What do you include in %Tb%, and what do you leave out?","%T% dediğin şeye neyi dâhil ediyorsun, neyi dışarıda bırakıyorsun?"],
  ["In which situations does %T% appear?","%T% hangi durumlarda ortaya çıkıyor?"],
  ["Can you put %Tp% into your own words?","%T:p2acc% kendi kelimelerinle anlatabilir misin?"],
  ["What is the clearest sign of %Tp%?","%T:p2gen% en belirgin işareti nedir?"],
  ["How is %Tp% different from what you expected?","%T:p2% beklediğinden nasıl farklı?"],
  ["What is not %Tb%, in your opinion?","Sence %T% olmayan şey nedir?"],
  ["How would you explain %T% to a child?","%T:acc% bir çocuğa nasıl anlatırdın?"],
  ["Which detail of %Tp% do people always misunderstand?","%T:p2gen% hangi detayını insanlar hep yanlış anlıyor?"],
  ["What is the first thing to know about %Tp%?","%T:p2% hakkında bilinmesi gereken ilk şey nedir?"],
  ["What does %Tp% mean for your daily routine?","%T:p2% günlük rutinin için ne anlama geliyor?"],
  ["Where is the limit of %T% for you?","Senin için %T:gen% sınırı nerede?"],
  ["Can you explain %Tp% step by step?","%T:p2acc% adım adım anlatabilir misin?"],
  ["Do you and %P% mean the same thing by this word?","Sen ve %P% bu kelimeyle aynı şeyi mi kastediyorsunuz?"],
  ["How does %P% describe the same situation?","%P% aynı durumu nasıl anlatıyor?"],
  ["What exactly did %P% say about it?","%P% bu konuda tam olarak ne dedi?"],
  ["What do you mean by %S%?","%S% dediğinde neyi kastediyorsun?"],
  ["How exactly does %S% feel in your body?","%S% vücudunda tam olarak nasıl hissediliyor?"],
  ["Where exactly do you notice %S%?","%S:acc% tam olarak nerede fark ediyorsun?"],
  ["Which word describes %S% best?","%S:acc% en iyi hangi kelime anlatıyor?"],
  ["What exactly did %P% say about %Tp%?","%P% %T:p2ins% ilgili tam olarak ne dedi?"],
  ["How would you explain %T% to %P%?","%T:acc% %P:dat% nasıl anlatırdın?"],
  ["What does %P% mean when they say %Tb%?","%P% %T% dediğinde neyi kastediyor?"],
  ["Do you mean %S% or something else?","%S% %mi% demek istiyorsun, başka bir şey mi?"],
 ]],
 c2 => ["Derinleştirici", [
  ["How long did %T% last?","%T% ne kadar sürdü?"],
  ["When exactly did %T% start?","%T% tam olarak ne zaman başladı?"],
  ["What happened right before %T%?","%T:abl% hemen önce ne oldu?"],
  ["What happened right after %T%?","%T:abl% hemen sonra ne oldu?"],
  ["What do you think caused %T%?","Sence %T:dat% ne sebep oldu?"],
  ["How often does %T% happen?","%T% ne sıklıkla oluyor?"],
  ["What makes %T% worse?","%T:acc% ne kötüleştiriyor?"],
  ["What makes %T% better?","%T:acc% ne iyileştiriyor?"],
  ["Who was there when %T% happened?","%T% olduğunda orada kim vardı?"],
  ["Where were you when %T% started?","%T% başladığında neredeydin?"],
  ["How did %T% change over time?","%T% zamanla nasıl değişti?"],
  ["What was the turning point in %Tp%?","%T:p2gen% dönüm noktası neydi?"],
  ["What did you try first about %Tp%?","%T:p2ins% ilgili ilk ne denedin?"],
  ["Why do you think %T% happened then?","Sence %T% neden o zaman oldu?"],
  ["How did %T% affect your sleep?","%T% uykunu nasıl etkiledi?"],
  ["How did %T% affect your work?","%T% işini nasıl etkiledi?"],
  ["What did you notice first about %Tp%?","%T:p2ins% ilgili ilk neyi fark ettin?"],
  ["How many times has %T% happened before?","%T% daha önce kaç kez oldu?"],
  ["What usually comes before %T%?","Genelde %T:abl% önce ne gelir?"],
  ["What else was going on in your life during %T%?","%T% sırasında hayatında başka neler oluyordu?"],
  ["What was the hardest moment of %Tp%?","%T:p2gen% en zor anı neydi?"],
  ["How did %T% end?","%T% nasıl bitti?"],
  ["What did you learn from %Tp%?","%T:p2abl% ne öğrendin?"],
  ["What would have prevented %T%?","%T:acc% ne engellemiş olurdu?"],
  ["How did %P% react to it?","%P% buna nasıl tepki verdi?"],
  ["What did %P% do that helped?","%P% ne yaptı da işe yaradı?"],
  ["What did %P% do that made it harder?","%P% ne yaptı da işleri zorlaştırdı?"],
  ["How long have you had %S%?","%S% ne zamandan beri var?"],
  ["When is %S% strongest during the day?","%S% gün içinde ne zaman en şiddetli?"],
  ["What triggers %S%?","%S:acc% ne tetikliyor?"],
  ["Does %S% change when you rest?","Dinlendiğinde %S% değişiyor mu?"],
  ["What happened %M%?","%M% ne oldu?"],
  ["How did you feel %M%?","%M% nasıl hissettin?"],
  ["What changed %M%?","%M% ne değişti?"],
  ["Who did you talk to %M%?","%M% kiminle konuştun?"],
  ["How did %P% react to %T%?","%P% %T:dat% nasıl tepki verdi?"],
  ["What did %P% say about %Tp%?","%P% %T:p2ins% ilgili ne dedi?"],
  ["How did %T% change %M%?","%T% %M% nasıl değişti?"],
  ["What did you do about %T% %M%?","%M% %T:ins% ilgili ne yaptın?"],
  ["How long did %S% last %M%?","%M% %S% ne kadar sürdü?"],
 ]],
 c3 => ["Anahtar", [
  ["Did anything change about %Tp% recently?","Son zamanlarda %T:p2ins% ilgili bir şey değişti mi?"],
  ["Have you told anyone about %Tp%?","%T:p2acc% birine anlattın mı?"],
  ["Did you see a doctor about %S%?","%S% için doktora gittin mi?"],
  ["Did you take your medication regularly during %T%?","%T% sırasında ilaçlarını düzenli kullandın mı?"],
  ["Was anyone with you during %T%?","%T% sırasında yanında biri var mıydı?"],
  ["Did %T% happen before, in the same way?","%T% daha önce de aynı şekilde oldu mu?"],
  ["Is %T% still going on right now?","%T% şu anda hâlâ devam ediyor mu?"],
  ["Did you sleep at all %M%?","%M% hiç uyudun mu?"],
  ["Did you eat normally %M%?","%M% normal beslendin mi?"],
  ["Did you drink alcohol %M%?","%M% alkol aldın mı?"],
  ["Did you miss any doses %M%?","%M% hiç doz atladın mı?"],
  ["Did you tell %P% the whole story?","%P:dat% her şeyi anlattın mı?"],
  ["Does %P% know about it?","%P% bunu biliyor mu?"],
  ["Did %P% notice the change?","%P% değişimi fark etti mi?"],
  ["Have you ever felt %F% before this?","Bundan önce hiç kendini %F% hissetmiş miydin?"],
  ["Do you still feel %F% today?","Bugün hâlâ kendini %F% hissediyor musun?"],
  ["Is there anything about %Tp% you have not told me?","%T:p2ins% ilgili bana söylemediğin bir şey var mı?"],
  ["Has anyone in your family had %S%?","Ailende %S% yaşayan biri oldu mu?"],
  ["Did %S% start suddenly or slowly?","%S% aniden mi başladı, yavaş yavaş mı?"],
  ["Is %S% getting worse day by day?","%S% gün geçtikçe kötüleşiyor mu?"],
  ["Did you stop anything before %T%?","%T:abl% önce bir şeyi bıraktın mı?"],
  ["Did you start anything new before %T%?","%T:abl% önce yeni bir şeye başladın mı?"],
  ["Was there any warning sign before %T%?","%T:abl% önce herhangi bir uyarı işareti var mıydı?"],
  ["Do you have any record or note about %Tp%?","%T:p2ins% ilgili bir kaydın ya da notun var mı?"],
  ["Did anyone else see what happened %M%?","%M% olanları başka biri gördü mü?"],
  ["Were you alone %M%?","%M% yalnız mıydın?"],
  ["Did you go to hospital because of %S%?","%S:abl% dolayı hastaneye gittin mi?"],
  ["Has %S% ever happened while you were sleeping?","%S% hiç uyurken oldu mu?"],
  ["Is %T% connected to your work?","%T% işinle bağlantılı mı?"],
  ["Is %T% connected to money?","%T% parayla bağlantılı mı?"],
  ["Did you make any decision because of %T%?","%T:abl% dolayı bir karar aldın mı?"],
  ["Would %P% describe it the same way?","%P% da aynı şekilde anlatır mıydı?"],
  ["Have you tried anything for %S%?","%S% için bir şey denedin mi?"],
  ["Do you know when %S% first appeared?","%S% ilk ne zaman ortaya çıktı, biliyor musun?"],
  ["Is there a pattern in %Tp%?","%T:p2loc% bir örüntü var mı?"],
  ["Did %T% affect anyone else?","%T% başka birini etkiledi mi?"],
  ["Did you talk to %P% about %Tp%?","%T:p2ins% ilgili %P:ins% konuştun mu?"],
  ["Did %S% happen during %T% as well?","%T% sırasında da %S% oldu mu?"],
  ["Did you feel %F% %M%?","%M% kendini %F% hissettin mi?"],
  ["Was %P% there %M%?","%M% %P% orada mıydı?"],
 ]],
 c4 => ["Tanısal", [
  ["Did %S% start after you changed your medication?","%S% ilaç değişikliğinden sonra mı başladı?"],
  ["Could %S% have started %M%?","%S% %M% başlamış olabilir mi?"],
  ["Does %S% happen only at night, or also during the day?","%S% sadece geceleri mi oluyor, gündüz de mi?"],
  ["Is %S% worse when you are alone?","%S% yalnızken daha kötü mü?"],
  ["Is %S% related to stress or to your medication?","%S% stresle mi ilgili, ilaçlarınla mı?"],
  ["Does %S% stop when you sleep well?","İyi uyuduğunda %S% geçiyor mu?"],
  ["Did %S% appear before or after %T%?","%S% %T:abl% önce mi çıktı, sonra mı?"],
  ["Does %S% get better on holidays?","Tatillerde %S% düzeliyor mu?"],
  ["Does %S% appear at the same time every day?","%S% her gün aynı saatte mi ortaya çıkıyor?"],
  ["Is %S% worse after eating?","Yemekten sonra %S% daha kötü mü?"],
  ["Is %S% worse in the morning or in the evening?","%S% sabah mı daha kötü, akşam mı?"],
  ["Does %S% happen only at work?","%S% sadece işte mi oluyor?"],
  ["Does %S% happen on days off too?","%S% izin günlerinde de oluyor mu?"],
  ["Did %S% start with a new dose?","%S% yeni bir dozla mı başladı?"],
  ["Does %S% improve when you stop the medication?","İlacı bıraktığında %S% düzeliyor mu?"],
  ["Is %T% the cause or the result here?","Burada %T% neden mi, sonuç mu?"],
  ["Would %T% explain everything, or is something missing?","%T% her şeyi açıklar mı, yoksa eksik bir şey mi var?"],
  ["Could %T% be a coincidence?","%T% tesadüf olabilir mi?"],
  ["Did %T% start at the same time as %S%?","%T% %S:ins% aynı zamanda mı başladı?"],
  ["Was %T% the only difference in that period?","%T% o dönemdeki tek fark mıydı?"],
  ["Does %P% see a different cause?","%P% farklı bir neden mi görüyor?"],
  ["Did %P% notice it before you did?","%P% bunu senden önce mi fark etti?"],
  ["Could %S% and %T% have the same cause?","%S% ve %T% aynı nedenden mi kaynaklanıyor olabilir?"],
  ["Does %S% happen only after bad news?","%S% sadece kötü haberlerden sonra mı oluyor?"],
  ["Is %S% connected to the season?","%S% mevsimle bağlantılı mı?"],
  ["Have you noticed %S% during %T%?","%T% sırasında %S:acc% fark ettin mi?"],
  ["Does %S% start with a specific thought?","%S% belirli bir düşünceyle mi başlıyor?"],
  ["Is %S% the same every time?","%S% her seferinde aynı mı?"],
  ["Did %S% change when your routine changed?","Rutinin değiştiğinde %S% değişti mi?"],
  ["Could %T% be a reaction to something else?","%T% başka bir şeye tepki olabilir mi?"],
  ["Does %T% happen with certain people only?","%T% sadece belirli kişilerle mi oluyor?"],
  ["Would it still happen without %T%?","%T% olmasa da olur muydu?"],
  ["Is there a physical reason for %S%?","%S:gen% fiziksel bir nedeni var mı?"],
  ["Is the timing of %S% and %T% the same?","%S% ile %T:gen% zamanlaması aynı mı?"],
  ["Does %S% start when you feel %F%?","Kendini %F% hissettiğinde %S% başlıyor mu?"],
  ["Is %T% worse when %P% is around?","%P% yanındayken %T% daha kötü mü?"],
  ["Did %S% begin %M%, or earlier?","%S% %M% mı başladı, daha önce mi?"],
  ["Could %T% be hiding another problem?","%T% başka bir sorunu gizliyor olabilir mi?"],
  ["Does %S% follow a change in %Tp%?","%S% %T:p2loc% bir değişimin ardından mı geliyor?"],
  ["Is %T% the reason, or only the last drop?","%T% asıl neden mi, yoksa sadece bardağı taşıran son damla mı?"],
 ]],
 c5 => ["Keşif", [
  ["What did you lose when %T% happened?","%T% olduğunda ne kaybettin?"],
  ["When did you first feel %F%?","Kendini ilk ne zaman %F% hissettin?"],
  ["What makes you feel %F% most often?","Seni en çok ne %F% hissettiriyor?"],
  ["What do you do when you feel %F%?","Kendini %F% hissettiğinde ne yapıyorsun?"],
  ["Who notices when you feel %F%?","Kendini %F% hissettiğini kim fark ediyor?"],
  ["What would help when you feel %F%?","Kendini %F% hissettiğinde ne işe yarardı?"],
  ["What did %T% teach you about yourself?","%T% sana kendinle ilgili ne öğretti?"],
  ["What do you miss most about the time before %T%?","%T:abl% önceki zamanda en çok neyi özlüyorsun?"],
  ["How does %Tp% show what matters to you?","%T:p2% senin için neyin önemli olduğunu nasıl gösteriyor?"],
  ["If %T% disappeared tomorrow, what would change?","%T% yarın yok olsa ne değişirdi?"],
  ["What is the story you tell yourself about %T%?","%T:ins% ilgili kendine anlattığın hikâye nedir?"],
  ["What are you most afraid of about %Tp%?","%T:p2ins% ilgili en çok neyden korkuyorsun?"],
  ["What do you hope for about %Tp%?","%T:p2ins% ilgili neyi umuyorsun?"],
  ["What part of %Tp% do you keep to yourself?","%T:p2gen% hangi kısmını kendine saklıyorsun?"],
  ["What would you keep from %Tp%, and what would you leave?","%T:p2abl% neyi saklarsın, neyi bırakırsın?"],
  ["What did you need most during %T%?","%T% sırasında en çok neye ihtiyacın vardı?"],
  ["Who did you want to call during %T%?","%T% sırasında kimi aramak istedin?"],
  ["What felt unfair about %T%?","%T:loc% sana adaletsiz gelen ne oldu?"],
  ["What did you have to give up because of %T%?","%T:abl% dolayı neyden vazgeçmek zorunda kaldın?"],
  ["What do you still carry from %T%?","%T:abl% hâlâ ne taşıyorsun?"],
  ["What surprised you about %Tp%?","%T:p2ins% ilgili seni ne şaşırttı?"],
  ["What do you want to remember about %Tp%?","%T:p2ins% ilgili neyi hatırlamak istiyorsun?"],
  ["What do you want to forget about %Tp%?","%T:p2ins% ilgili neyi unutmak istiyorsun?"],
  ["How do you feel when you talk about %T% now?","Şimdi %T:abl% bahsederken nasıl hissediyorsun?"],
  ["What would the you from ten years ago say about %T%?","On yıl önceki sen %T:ins% ilgili ne derdi?"],
  ["What could you not say to %P%?","%P:dat% neyi söyleyemedin?"],
  ["What would you say to %P% if you were not afraid?","Korkmasan %P:dat% ne söylerdin?"],
  ["What do you wish %P% understood?","%P:gen% neyi anlamasını isterdin?"],
  ["How did %P% shape the way you see this?","%P% bu konuya bakışını nasıl şekillendirdi?"],
  ["What did %P% mean to you back then?","O zamanlar %P% senin için ne ifade ediyordu?"],
  ["What did you say to yourself %M%?","%M% kendine ne söyledin?"],
  ["What did you hope would happen %M%?","%M% ne olmasını umuyordun?"],
  ["What did you notice about yourself %M%?","%M% kendinle ilgili neyi fark ettin?"],
  ["What made you feel %F% in that moment?","O anda seni %F% hissettiren ne oldu?"],
  ["What did %T% cost you that nobody sees?","%T% sana kimsenin görmediği neye mal oldu?"],
  ["When did you feel %F% about %Tp%?","%T:p2ins% ilgili kendini ne zaman %F% hissettin?"],
  ["What did you feel about %T% %M%?","%M% %T:ins% ilgili ne hissettin?"],
  ["What would %P% never understand about %Tp%?","%P% %T:p2ins% ilgili neyi asla anlamaz?"],
  ["Where do you feel %F% in your body?","Kendini %F% hissettiğinde bunu vücudunun neresinde duyuyorsun?"],
  ["What does %Tp% protect you from?","%T:p2% seni neyden koruyor?"],
 ]],
 c6 => ["Hikâye çözümleme", [
  ["Where does the story of %Tp% really begin?","%T:p2gen% hikâyesi asıl nerede başlıyor?"],
  ["Who are the main people in the story of %T%?","%T% hikâyesinde başlıca kişiler kim?"],
  ["What is missing from the story of %Tp%?","%T:p2gen% hikâyesinde eksik olan ne?"],
  ["What is the order of events in %Tp%?","%T:p2loc% olayların sırası nasıl?"],
  ["Which event changed the direction of %Tp%?","Hangi olay %T:p2gen% yönünü değiştirdi?"],
  ["If %T% were a film, where would it start?","%T% bir film olsa nerede başlardı?"],
  ["What is the title you would give to %Tp%?","%T:p2dat% ne isim verirdin?"],
  ["Which part of %Tp% do you tell first, and why?","%T:p2gen% hangi kısmını ilk anlatıyorsun, neden?"],
  ["What was the first scene of %Tp%?","%T:p2gen% ilk sahnesi neydi?"],
  ["What was the last scene of %Tp%?","%T:p2gen% son sahnesi neydi?"],
  ["Which detail do you always skip when you talk about %T%?","%T:abl% bahsederken hangi detayı hep atlıyorsun?"],
  ["What is the moment you cannot explain in %Tp%?","%T:p2loc% açıklayamadığın an hangisi?"],
  ["What happened right before the story of %T%?","%T% hikâyesinden hemen önce ne oldu?"],
  ["How does the story of %Tp% end for you?","%T:p2gen% hikâyesi senin için nasıl bitiyor?"],
  ["What part of %Tp% still has no ending?","%T:p2gen% hangi kısmının hâlâ bir sonu yok?"],
  ["Which two events do you always connect in %Tp%?","%T:p2loc% hangi iki olayı hep birbirine bağlıyorsun?"],
  ["What is the version of %T% you tell other people?","Başkalarına anlattığın %T% hikâyesi nasıl?"],
  ["What is the version you never tell about %T%?","%T:ins% ilgili hiç anlatmadığın versiyon nedir?"],
  ["Who does the story of %T% protect?","%T% hikâyesi kimi koruyor?"],
  ["What would a stranger notice in the story of %T%?","Bir yabancı %T% hikâyesinde neyi fark ederdi?"],
  ["What is the strongest image you remember from %T%?","%T:abl% hatırladığın en güçlü görüntü nedir?"],
  ["What sentence keeps repeating in the story of %Tp%?","%T:p2gen% hikâyesinde hangi cümle tekrar edip duruyor?"],
  ["What would the ending be if %T% had not happened?","%T% olmasaydı son nasıl olurdu?"],
  ["What is the smallest detail that matters most in %Tp%?","%T:p2loc% en çok fark yaratan en küçük detay nedir?"],
  ["How would %P% tell this story?","%P% bu hikâyeyi nasıl anlatırdı?"],
  ["What would %P% add to the story?","%P% hikâyeye ne eklerdi?"],
  ["What would %P% leave out?","%P% neyi anlatmazdı?"],
  ["What do you think %P% was feeling at that moment?","Sence o anda %P% ne hissediyordu?"],
  ["What did %P% not know at that time?","O zaman %P% neyi bilmiyordu?"],
  ["What would change if you told the story from %P%'s side?","Hikâyeyi %P:gen% tarafından anlatsan ne değişirdi?"],
  ["Who was the first to notice %S%?","%S:acc% ilk fark eden kim oldu?"],
  ["Who else is part of the story of %S%?","%S% hikâyesinin bir parçası başka kim?"],
  ["What was happening in your life %M%?","%M% hayatında neler oluyordu?"],
  ["What happened between %M% and now?","%M% ile şimdi arasında ne oldu?"],
  ["What did you do %M%, step by step?","%M% adım adım ne yaptın?"],
  ["Where do you and %P% tell the story differently?","Sen ve %P% hikâyeyi nerede farklı anlatıyorsunuz?"],
  ["How would %P% describe %Tp%?","%P% %T:p2acc% nasıl anlatırdı?"],
  ["What part of %Tp% starts %M%?","%T:p2gen% hangi kısmı %M% başlıyor?"],
  ["Which scene of %Tp% do you replay most often?","%T:p2gen% hangi sahnesini en sık zihninde tekrar oynatıyorsun?"],
  ["What would the story of %T% look like from the outside?","%T% hikâyesi dışarıdan nasıl görünürdü?"],
 ]],
 c7 => ["Kritik bilgi", [
  ["What is the one fact I must know about %Tp%?","%T:p2ins% ilgili bilmem gereken tek şey nedir?"],
  ["What information is still missing about %Tp%?","%T:p2ins% ilgili hâlâ hangi bilgi eksik?"],
  ["What would you check first about %Tp%?","%T:p2ins% ilgili ilk neyi kontrol ederdin?"],
  ["What is the exact date %T% started?","%T% tam olarak hangi tarihte başladı?"],
  ["Exactly how many times did %T% happen?","%T% tam olarak kaç kez oldu?"],
  ["Who is the best person to ask about %T%?","%T% hakkında sorulacak en doğru kişi kim?"],
  ["Which document would show what happened in %Tp%?","%T:p2loc% ne olduğunu hangi belge gösterir?"],
  ["What dose were you taking during %T%?","%T% sırasında hangi dozu kullanıyordun?"],
  ["What is the last thing you remember about %Tp%?","%T:p2ins% ilgili hatırladığın son şey nedir?"],
  ["What would prove that %T% happened?","%T% olduğunu ne kanıtlar?"],
  ["Which detail changes everything about %Tp%?","%T:p2ins% ilgili hangi detay her şeyi değiştirir?"],
  ["What number or amount matters most in %Tp%?","%T:p2loc% hangi sayı ya da miktar en önemli?"],
  ["Who has the information you do not have about %T%?","%T:ins% ilgili sende olmayan bilgi kimde?"],
  ["What has never been written down about %Tp%?","%T:p2ins% ilgili hiç yazıya geçmemiş olan ne?"],
  ["What is the first thing to verify about %Tp%?","%T:p2ins% ilgili doğrulanacak ilk şey nedir?"],
  ["What would you write in a report about %Tp%?","%T:p2ins% ilgili bir rapora ne yazardın?"],
  ["What is the strongest evidence about %T%?","%T:ins% ilgili en güçlü kanıt nedir?"],
  ["What is the weakest part of your account of %T%?","%T:ins% ilgili anlatımının en zayıf yeri nerede?"],
  ["What could someone easily misunderstand about %Tp%?","%T:p2ins% ilgili biri kolayca neyi yanlış anlayabilir?"],
  ["Which detail did you remember only later about %T%?","%T:ins% ilgili hangi detayı sonradan hatırladın?"],
  ["Which single question would answer everything about %T%?","%T:ins% ilgili her şeyi cevaplayacak tek soru hangisi?"],
  ["What is the difference between what you saw and what you were told about %T%?","%T:ins% ilgili gördüğünle sana anlatılan arasındaki fark nedir?"],
  ["What has changed in your account of %T% since then?","O zamandan beri %T:ins% ilgili anlatımında ne değişti?"],
  ["What is the smallest fact nobody asked about %T%?","%T:ins% ilgili kimsenin sormadığı en küçük gerçek nedir?"],
  ["What is the one thing nobody would guess about %Tp%?","%T:p2ins% ilgili kimsenin tahmin edemeyeceği şey nedir?"],
  ["What did the doctor say exactly about %S%?","Doktor %S% hakkında tam olarak ne dedi?"],
  ["What did you not ask the doctor about %S%?","Doktora %S% hakkında neyi sormadın?"],
  ["Who else should be asked about %S%?","%S% hakkında başka kime sorulmalı?"],
  ["What did %P% see that you did not?","%P% senin görmediğin neyi gördü?"],
  ["What did %P% know from the beginning?","%P% en başından beri neyi biliyordu?"],
  ["What question have you never asked %P%?","%P:dat% hiç sormadığın soru nedir?"],
  ["What would %P% need to confirm?","%P:gen% neyi doğrulaması gerekir?"],
  ["What is the exact wording %P% used?","%P% tam olarak hangi kelimeleri kullandı?"],
  ["What happened in the missing hours %M%?","%M% eksik saatlerde ne oldu?"],
  ["What was the exact order of events %M%?","%M% olayların sırası tam olarak nasıldı?"],
  ["What exact time did %S% start %M%?","%M% %S% tam olarak saat kaçta başladı?"],
  ["What do you know about %Tp% that %P% does not?","%T:p2ins% ilgili %P:gen% bilmediği neyi biliyorsun?"],
  ["What record exists about %S%?","%S% hakkında hangi kayıt var?"],
  ["What is the one number that explains %Tp%?","%T:p2acc% açıklayan tek sayı nedir?"],
  ["What did nobody write down %M%?","%M% kimse neyi yazmadı?"],
 ]],
);

# ---------------------------------------------------------------- üretim
my $seed = 20260725;
sub rnd { $seed = ($seed * 1103515245 + 12345) % 2147483648; return $seed / 2147483648; }

sub tcfirst {                       # Türkçeye uygun büyük harf
  my $s = shift;
  my %m = ('i'=>'İ','ı'=>'I','ş'=>'Ş','ç'=>'Ç','ö'=>'Ö','ü'=>'Ü','ğ'=>'Ğ');
  my $c = substr($s, 0, 1);
  return (defined $m{$c} ? $m{$c} : uc($c)) . substr($s, 1);
}

sub render {
  my ($en, $tr, $t, $s, $p, $f, $m) = @_;
  my ($tf, $sf, $pf);
  if ($t) {
    $tf = forms($t->{tr}, $t->{st}, $t->{p3});
    my $def = $t->{u} ? $t->{enb} : "the ".$t->{enb};
    $en =~ s/%Tb%/$t->{enb}/g; $en =~ s/%Tp%/"your ".$t->{enb}/ge; $en =~ s/%T%/$def/g;
  }
  if ($s) {
    $sf = forms($s->{tr}, $s->{st}, $s->{p3});
    $en =~ s/%S%/$s->{en}/g;
  }
  if ($p) { $pf = forms($p->{tr}, '', 0); $en =~ s/%P%/$p->{en}/g; }
  if ($f) { $en =~ s/%F%/$f->{en}/g; }
  if ($m) { $en =~ s/%M%/$m->{en}/g; }

  for my $spec (['T',$tf],['S',$sf],['P',$pf]) {
    my ($k, $h) = @$spec; next unless $h;
    while ($tr =~ /%$k(?::([a-z0-9]+))?%/) {
      my $c = defined $1 ? $1 : 'base';
      return undef unless defined $h->{$c};
      my $v = $h->{$c};
      $tr =~ s/%$k(?::[a-z0-9]+)?%/$v/;
    }
  }
  if ($f) { $tr =~ s/%F%/$f->{tr}/g; }
  if ($m) { $tr =~ s/%M%/$m->{tr}/g; }
  # soru eki (%mi%) kendinden önceki kelimeye göre uyumlanır: mı / mi / mu / mü
  while ($tr =~ /(\S+)\s+%mi%/) {
    my $w = $1; my $lv = '';
    for my $c (reverse split //, $w) { if ($c =~ /[aeıioöuü]/) { $lv = $c; last } }
    my $q = ($lv =~ /[ei]/) ? 'mi' : ($lv =~ /[öü]/) ? 'mü' : ($lv =~ /[ou]/) ? 'mu' : 'mı';
    $tr =~ s/%mi%/$q/;
  }
  return undef if $tr =~ /%/ || $en =~ /%/;
  return ($en, tcfirst($tr));
}

my %pool; my %seen;
for my $cid (sort keys %CAT) {
  my ($name, $tpls) = @{$CAT{$cid}};
  my @out;
  for my $tpl (@$tpls) {
    my ($en, $tr) = @$tpl;
    my $useT = ($en =~ /%T/) ? 1 : 0; my $useS = ($en =~ /%S%/) ? 1 : 0;
    my $useP = ($en =~ /%P%/) ? 1 : 0; my $useF = ($en =~ /%F%/) ? 1 : 0;
    my $useM = ($en =~ /%M%/) ? 1 : 0;
    # "sırasında / ne kadar sürdü / ne zaman oldu" gibi şablonlar yalnızca olay konularıyla
    my $evOnly = ($en =~ /during %T%|when %T% |How long did %T%|How often does %T%|has %T% happened|%T% happened|%T% started|%T% start |%T% end\?|%T% still going|%T% affect|be a coincidence|before or after %T%|exact date %T%|Was %T% the only|did %T% happen|%T% were a film|without %T%|right before %T%|right after %T%|before the story of %T%|prove that %T%|that %T% happened|caused %T%|prevented %T%/) ? 1 : 0;
    my @lt = $useT ? ($evOnly ? (grep { $_->{ev} } @T) : @T) : (undef);
    my @ls = $useS ? @S : (undef);
    my @lp = $useP ? @P : (undef); my @lf = $useF ? @F : (undef);
    my @lm = $useM ? @M : (undef);
    my @combos;
    for my $t (@lt) { for my $s (@ls) { for my $p (@lp) { for my $f (@lf) { for my $m (@lm) {
      push @combos, [$t,$s,$p,$f,$m];
    }}}}}
    # çok slotlu şablonlarda örnekleme
    my $cap = (scalar(grep { $_ } ($useT,$useS,$useP,$useF,$useM)) > 1) ? 260 : scalar(@combos);
    if (@combos > $cap) {
      for my $i (0 .. $#combos) {
        my $j = int(rnd() * ($i + 1));
        @combos[$i, $j] = @combos[$j, $i];
      }
      @combos = @combos[0 .. $cap - 1];
    }
    for my $c (@combos) {
      my @r = render($en, $tr, @$c);
      next unless @r == 2 && defined $r[0];
      next if $seen{$r[0]}++;
      push @out, [$r[0], $r[1]];
    }
  }
  for my $i (0 .. $#out) { my $j = int(rnd() * ($i + 1)); @out[$i,$j] = @out[$j,$i]; }
  $pool{$cid} = \@out;
  printf STDERR "%s (%s): %d aday\n", $cid, $name, scalar(@out);
}

# ---------------------------------------------------------------- zorluk puanı
# kolaydan zora sıralama için: uzunluk + dilbilgisi yükü
sub difficulty {
  my ($en) = @_;
  my $l = lc $en;
  my @w = split /\s+/, $en;
  my $s = scalar(@w) * 10 + int(length($en) / 4);
  $s += 14 if $l =~ /\bwould\b|\bcould\b|\bmight\b/;      # kip / koşul
  $s += 12 if $l =~ /\bif\b|\bwere\b|\bhad not\b|\bhadn't\b/;
  $s += 9  if $l =~ /\bhave you\b|\bhas \b|\bhad \b|\bbeen\b/;   # bitmiş zamanlar
  $s += 8  if $l =~ /\bthat\b|\bwhich\b|\bwhile\b|\bbecause\b|\bwhether\b/;  # yan cümle
  $s += 6  if $l =~ /\bwhen\b|\bbefore\b|\bafter\b|\bduring\b/;
  $s += 7  if $l =~ /,/;                                   # iki parçalı soru
  $s += 6  if $l =~ /\bnobody\b|\bnever\b|\bnot\b|\bwithout\b/;
  $s += 5  if $l =~ /\bexactly\b|\bstill\b|\banyone\b|\banything\b/;
  $s += 6  if $l =~ /\bof\b.*\bof\b|\babout\b.*\bthat\b/;  # üst üste tamlama
  return $s;
}

# eşit dağıtım -> 20000
my $TARGET = 20000;
my @cids = sort keys %pool;
my @final; my %idx;
OUTER: while (@final < $TARGET) {
  my $added = 0;
  for my $cid (@cids) {
    my $i = $idx{$cid} // 0;
    next if $i > $#{$pool{$cid}};
    my $r = $pool{$cid}[$i]; $idx{$cid} = $i + 1; $added++;
    push @final, [$r->[0], $r->[1], $cid, "", difficulty($r->[0])];
    last OUTER if @final >= $TARGET;
  }
  last unless $added;
}

# kolaydan zora sırala; eşit puanlılar arasında sıra rastgele (kategoriler karışsın)
@final = sort { $a->[4] <=> $b->[4] || rnd() <=> 0.5 } @final;

# seviye etiketi artık zorluk üçlüğü: A kolay / B orta / C zor
my $n = scalar(@final);
for my $k (0 .. $n - 1) {
  $final[$k][3] = $k < $n / 3 ? "A" : ($k < 2 * $n / 3 ? "B" : "C");
}

printf STDERR "TOPLAM: %d\n", $n;
my %cc; my %lc;
$cc{$_->[2]}++ for @final; $lc{$_->[3]}++ for @final;
printf STDERR "kategori: %s\n", join(", ", map { "$_=$cc{$_}" } sort keys %cc);
printf STDERR "seviye: %s\n", join(", ", map { "$_=$lc{$_}" } sort keys %lc);
printf STDERR "zorluk: en kolay=%d (%s)\n", $final[0][4], $final[0][0];
printf STDERR "zorluk: en zor=%d (%s)\n", $final[-1][4], $final[-1][0];

# data.js yaz
open(my $fh, '>', 'data.js') or die $!;
binmode($fh, ':encoding(UTF-8)');
print $fh "window.CATS={";
print $fh join(",", map { "$_:\"".$CAT{$_}[0]."\"" } sort keys %CAT);
print $fh "};\nwindow.DATA=[\n";
my @rows;
for my $r (@final) {
  my @e = map { my $x = $_; $x =~ s/\\/\\\\/g; $x =~ s/"/\\"/g; "\"$x\"" } @{$r}[0 .. 3];
  push @rows, "[".join(",", @e, $r->[4])."]";     # 5. alan: zorluk puanı (sayı)
}
print $fh join(",\n", @rows);
print $fh "\n];\n";
close($fh);
print STDERR "data.js yazildi\n";
