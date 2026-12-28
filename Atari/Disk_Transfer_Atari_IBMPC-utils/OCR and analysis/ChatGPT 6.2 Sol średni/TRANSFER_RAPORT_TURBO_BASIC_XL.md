# TRANSFER – rekonstrukcja programu TMPCHK.BAS (Turbo BASIC XL)

Autor wskazany w listingu: Wojciech Karolik, Olsztyn 1994.
Program: przygotowanie dysku transferowego dostępnego z Atari i PC XT/AT.

## 1. OCR i pliki

Cztery strony skanu, wszystkie 235 numerowanych linii od 9 do 2180.
Obrazy JPEG 2409 × 3437 (300 dpi) wyodrębniono z PDF bez ponownej
kompresji. Wynik automatycznego OCR Tesseract porównano znak po znaku
z obrazami, korygując zwłaszcza błędne cyfry, operatory i nazwy.
Zakładki pomiędzy stronami (m.in. 510–525, 1100–1140 i 1710–1730)
scalono bez dublowania. Zawinięte linie połączono; spacje, wcięcia,
długości ozdobnych kresek są częściowo znormalizowane.

- TMPCHK_OCR.txt – możliwie wierna transkrypcja wydruku na PC.
  Długie separatory tak jak w wydruku; znak <BELL> oznacza $FD (253).
- TMPCHK_TBXL.txt – czytelna wersja z minimalnymi zmianami importowymi:
  komenda -- i jawne domknięcie pięciu łańcuchów (nadal <BELL>).
  Znacznik <BELL> jest reprezentacją do czytania, nie literalnym tekstem
  do wpisania na Atari.
- TMPCHK.LST – ta sama wersja przeznaczona do ENTER, w ATASCII:
  235 końców linii $9B i 11 rzeczywistych bajtów $FD.
- verify_tbxl.py, WERYFIKACJA_TBXL.txt – skrypt kontroli statycznej,
  wyniki odrębnych modeli logiki i dodatkowa kontrola na podstawie
  wcześniejszej rekonstrukcji MAC/65. Sam skrypt nie emuluje BASIC.

Wszystkie trzy tekstowe wersje zachowują numerację i logikę programu.
Nie wprowadzono poprawek funkcjonalnych w źródłach.

### Odtworzone znaki i niejednoznaczności

Odręczny dopisek na stronie 1 objaśnia symbol podobny do małej „2”
jako brzęczyk, CHR$(253); potwierdza to tabela ATASCII. Kod $FD
odzyskano w liniach 330, 460, 920, 1020, 1410 (dwa razy), 1530, 1550,
1660, 2030, 2120. Nie jest to cyfra 2.

W liniach 485, 545, 1130, 1995 i 2099 po gwiazdce/gwiazdkach
przed końcowym średnikiem nie widać cudzysłowu. W wersji OCR
zachowano odczyt dosłowny; w wersji importowej przyjęto interpretację
zamierzonego PRINT bez końca linii, np. 1995 ? "***";.
Możliwe, że wydruk utracił dodatkowy znak sterujący kursorem albo
że oryginał stosował napis bez jawnego zamknięcia. Dopisanie
cudzysłowu jest hipotezą dotyczącą prezentacji, a nie odtworzeniem
pewnego znaku. Gwiazdki zachowano jako znak drukowany; ich ewentualne
funkcje sterujące nie zostały odtworzone bez oryginalnego pliku.
Separatory 30 kresek w wersji importowej zastąpiono poleceniem --,
które TBXL wyświetla właśnie jako taką linię.

## 2. Kontrola składni i struktury

Sprawdzono składnię charakterystyczną dla Turbo BASIC XL 1.5:
PROC/ENDPROC, EXEC, etykiety #, GO#, TRAP #, RESTORE #,
IF bez THEN w strukturach IF/ELSE/ENDIF, DO/LOOP, REPEAT/UNTIL,
WHILE/WEND, DIV/MOD, operatory bitowe & ! EXOR, DPEEK, DPOKE,
BLOAD, HEX$, INKEY$, literały $hex, komentarz --.

| Parametr | Wynik |
|---|---:|
| Numerowane linie | 235 |
| Definicje procedur PROC | 11 |
| Wywołania EXEC | 16 |
| Etykiety # | 8 |
| Odwołania do etykiet (GO#, TRAP #, RESTORE #) | 10 |
| Numeryczne cele GOTO/THEN | 3 |
| Wywołania USR | 12 |
| Pętle FOR/NEXT | 16 |
| REPEAT/UNTIL | 3 |
| WHILE/WEND i DO/LOOP | po 1 |
| Strukturalne IF/ENDIF | 8 |
| Najdłuższa linia ATASCII z numerem | 112 bajtów |

Wszystkie numery linii są rosnące i unikatowe. Odwołania,
sparowanie bloków oraz liczba argumentów USR są poprawne
według ograniczonej kontroli leksykalno-strukturalnej.
Nie jest to pełny parser Turbo BASIC XL; nie przeprowadzono
tokenizacji oryginalnym interpreterem ani uruchomienia na Atari.

## 3. Architektura programu

| Procedura | Linia | Funkcja |
|---|---:|---|
| KEY | 600 | Oczekiwanie na potwierdzenie użytkownika |
| SCAN | 680 | Skan 40 ścieżek, 18 sektorów |
| MK_VTOC | 910 | Budowa mapy, wybór i rezerwacja nowego VTOC/katalogu |
| FREE | 1170 | Ustawia bit wolnego sektora |
| BUSY | 1230 | Kasuje bit zajętego sektora |
| AVAIL | 1290 | Sprawdza bit dostępności |
| FIND | 1340 | Szuka bloku dziewięciu wolnych sektorów od końca dysku |
| FORMAT | 1490 | Formatowanie DD; ścieżka QMEG? lub PERCOM/OS |
| INIT | 1720 | Inicjalizacja VTOC i wyłączenie wadliwych sektorów |
| WRTBOOT | 1920 | Zapis trzech kopii własnej mapy w sektorach 1–3 |
| RDBOOT | 2090 | Odczyt mapy i kontrola 9-bajtowego nagłówka |

Program rozdziela etap formatowania dysku, test na PC (zewnętrzny,
nieobecny w tym listingu), a potem końcowe przygotowanie w Atari.
SCAN uznaje sektor za wolny, jeżeli był dostępny według poprzedniej
mapy, odczyt się udał, a pierwszy bajt wynosi 1 (TST=PEEK(XBUF)-1).
Jest to prawdopodobnie marker procedury testującej z PC. Brak kodu
PC nie pozwala potwierdzić jego sposobu zapisu. Nie jest to samodzielny
czytnik standardowego FAT ani zwykłe formatowanie dyskietki DOS PC.

## 4. Powiązanie z odtworzonym wcześniej assemblerem TRANSFER

### DRV8.OBJ – interfejs dyskowy

Linia 280:
    BLOAD "D:DRV8.OBJ":XBUF=$0600:DRV=$8000

Wcześniejszy listing MAC/65 ma adres *= $8000 i konwencję:
    USR(ADR,dcmnd,dbufa,dbyt,daux1&2)

Wszystkich 12 wywołań w programie ma cztery parametry oprócz
adresu procedury. Potwierdzono zgodność kodów R ($52), W ($57),
# ($23), ! ($21), $4F (zapis PERCOM) oraz wyniku $D4/$D5.
Wymagany jest zgodny sterownik binarny; sam wydruk nie zawiera
jego rzeczywistego pliku .OBJ. Bufor $0600 zajmuje stronę 6 RAM.
Kod interfejsu $8000–$8068 musi być zarezerwowany w konfiguracji
BASIC/DOS – listing nie ustanawia jawnej ochrony tego zakresu.

### CFBDRV2.OBJ – instalator D2: jako D1:

Linie 230–270 wczytują plik binarny do CFB$(512), a 390–450
zapisują TRANSFER.COM, modyfikując dokładnie bajty 7 i 8 (1-based):

    420 IF OFS=7 THEN PUT #1,PL MOD $0100:PUT #1,PL DIV $0100:OFS=9

Wcześniejszy listing MAC/65 rozpoczynał się od:
    0170 *= $0100
    0190 N.VTOC .WORD $02C7
    ...
    0770 *= $02E0
    0780 .WORD ENTER

Dla typowego XEX z sygnaturą FF FF i pierwszym segmentem $0100–$0154:
offset 0–1 sygnatura, 2–3 początek, 4–5 koniec, 6–7 N.VTOC.
Cały oczekiwany plik 97 B z dodatkowym segmentem RUNAD.
Sprawdzono faktyczny układ kodu odtworzonego w poprzednim etapie
i zamodelowano pętlę BASIC: dla PL 711, 710 i 400 zmienia tylko
właściwe dwa bajty, zachowując pozostałą część XEX. Nie jest to
weryfikacja historycznego pliku CFBDRV2.OBJ, którego nie załączono.

Wniosek: wartość $02C7 (711) w assemblerze to domyślny/przykładowy
adres. Program BASIC wybiera rzeczywiste położenie dynamicznie.
Jeśli ostatnich 9 sektorów da się wykorzystać, PL=$02C7.
Jeśli np. 719 jest niedostępny, przy pozostałych dobrych sektorach
PL=$02C6 (710). Instalator jest dostosowany do konkretnego dysku.

Po wybraniu PL program rezerwuje 9 sektorów, czyści je, tworzy
tymczasowy VTOC w sektorze 360 i za pomocą normalnego DOS zapisuje
TRANSFER.COM w dotychczasowym katalogu (361–368).
Potem kopiuje aktualną mapę do PL, zapisuje kopie BOOT i próbuje
oznaczyć standardowy VTOC jako całkowicie zajęty. Nowy katalog PL+1..PL+8
jest pusty; instalator pozostaje widoczny przez standardowy katalog.
To sensowna interpretacja przepływu kodu, nie test z DOS.

## 5. Format i poprawność modelu VTOC

PERCOM: 12 bajtów + znacznik końca -1:
    40,0,0,18,0,4,1,0,255,0,0,0

Geometria: 40 ścieżek x 18 sektorów x 256 B; 1 strona, MFM,
720 sektorów. Zgodnie z kodem, sektory 1–3 transferowane jako
128 B, reszta 256 B. Teoretyczna suma danych logicznych 183936 B.

Bit VTOC = MASKA(N&7), bajt = N DIV 8 + $0A, pierwszy bit $80.
Bajty $0A..$63 pokrywają 720 bitów, pozycje 0..719.
Sektor 720 jest wyłączony, podobnie 1–3 i 360–368.
Dla wszystkich dobrych sektorów standardowych: 707 dostępnych,
po dodatkowej rezerwacji 9 sektorów: 698, przed zapisaniem instalatora.
Model potwierdza poprawność masek, inicjalizacji mapy, zliczania
i wyboru obszaru (w typowych przypadkach).
Pole VTOC(1..2) ustawiono na rzeczywistą dostępną pojemność, a
VTOC(3..4) na bieżącą liczbę wolnych sektorów.

Układ sektorów BOOT (każdy ma 128 bajtów):
- 0–8: nagłówek 0,1,0,7,6,7,76,113,228
  (ładuj jeden sektor od $0700; wejście init $0706,
  instrukcja JMP $E471 – SELF TEST na XL/XE, a nie DOS.SYS).
- 9 + 10 = 19 do 9 + 99 = 108: właściwa 90-bajtowa bitmapa.
- 126–127: nowy adres VTOC PL, little-endian.
Trzy kopie mapy zapisane na sektorach 1–3 zwiększają odporność
na błędy odczytu.

## 6. Wykryte problemy logiczne i ryzyka

### A. 530–570: utracony bufor oryginalnego VTOC (potwierdzony)

EXEC WRTBOOT nadpisuje XBUF nagłówkiem BOOT i mapą przesuniętą
o OFSPRG=9. Po powrocie 550 DPOKE XBUF+3,0 i 560 zerowanie
bitmapy działają na tym samym XBUF, już nie na standardowym VTOC.
Linia 570 zapisuje ten bufor do sektora 360. Np. bajt 0 wynosi 0,
pochodzące z BOOT, zamiast 2 (DOS 2.0). Bity wolnych sektorów
są zerowane, ale nagłówek/pozostałe pola nie są prawidłowe.
Dysk może wyglądać na całkowicie zajęty, lecz zgodność nagłówka
z DOS nie jest zagwarantowana.

Minimalna propozycja (nie wprowadzono do plików):
    535 FOR F=0 TO $FF:POKE XBUF+F,VTOC(F):NEXT F

Wczytuje z powrotem zachowany w liniach 510–520 VTOC przed 550.

### B. 1640–1670: INIT także po błędzie formatowania (potwierdzony)

ELSE w 1660 informuje o błędzie, po czym 1670 bezwarunkowo
wywołuje INIT, które zapisuje mapę do BOOT. Może to zmienić
zawartość źle sformatowanego/nośnika lub wcześniej istniejącego
dysku. Proponowane:
    1670 IF STAT=1 THEN EXEC INIT
Nie modyfikuje to wyników scenariusza udanego formatowania.

### C. 1400–1410: błąd graniczny FIND (potwierdzony)

Jeśli jedyny blok 9 wolnych sektorów obejmuje 4–12, w ostatnim
kroku N=4 i L=0, lecz 1410 odrzuca dysk. Model odtwarza przypadek.
Warunek należy oprzeć na L, nie na N:
    1410 IF L<>0 THEN ? "Ten dysk jest nieprzydatny !!":END
Komunikat w rzeczywistej poprawce powinien zachować 2 brzęczyki.

### D. 1960–1990 i 2140–2160: kopiowanie więcej niż mieści BOOT

WRTBOOT kopiuje 128 B od offsetu 9, czyli do offsetu 136,
choć zapisuje tylko 128 B. RDBOOT czyta ponownie aż 128 bajtów
od offsetu 9: ostatnie 9 bajtów nie zostało wczytanych z sektora,
a dwa wcześniejsze zawierają PL, nie oryginalny VTOC.
Bitmapa (offsety VTOC 10–99) pozostaje poprawna, ale nieużywane
pola VTOC mogą zostać zanieczyszczone. Bufor fizyczny ma 256 B,
więc bezpośrednio nie jest to przekroczenie całej strony XBUF.
Proponowane ograniczenie kopii do 117 B (F=0..$74, F<$75),
pozostałe pola VTOC wyzerować.

### E. 2020–2030: sumowanie statusów zamiast liczenia powodzeń

EQ jest sumą STATUS, a EQ>=384 ma wykryć niepowodzenie zapisu
we wszystkich 3 sektorach. Dla typowych błędów 128–150 próg
może działać, ale nie jest logicznie równoważny warunkowi
„żaden zapis nie zakończył się sukcesem” – np. błędy 250,250 i
sukces 1 przekraczają próg mimo istniejącej kopii. Należy zliczać
STAT=1, a przerwać po braku sukcesu.
RDBOOT kończy na pierwszym czytelnym sektorze, dopiero potem
sprawdza nagłówek; nie próbuje kolejnej kopii, jeśli sygnatura
jest niepoprawna. Nie sprawdza sumy kontrolnej ani zgodności kopii.

### F. Pozostałe ryzyka integracyjne

- TRAP #EOF (220–270) nie rozróżnia błędu EOF (136) od awarii
  dostępu/otwarcia; nie sprawdza, czy plik jest poprawnym XEX,
  czy zawiera minimum 8 B i czy zmieścił się w CFB$(512).
  TRAP #OK (390–460) wykrywa niepełną liczbę zapisanych bajtów,
  ale nie weryfikuje zawartości ani wszystkich błędów zapisu.
- 490–500, 570, 760, 1050 i 1140: błędy dysku są częściowo
  wyświetlane, lecz brak konsekwentnego przerwania i odzyskania
  stanu po nieudanym zapisie/odczycie. 760 i 1050 nie sprawdzają
  statusu przed kontynuacją.
- SCAN zeruje standardowy katalog i VTOC na dysku (740–760)
  jeszcze przed oceną jego dostępności w AVAIL. To celowa
  destrukcyjna operacja dla specjalnie przygotowanego nośnika,
  ale ryzykowna wobec zwykłego dysku lub powtórnego uruchomienia.
- INIT sprawdza DPEEK(BUF) przed granicą bufora; przy BUF=$0700
  może odczytać RAM poza buforem. Po postępie o 2 bajty kończy
  zgodnie z ograniczeniem. Warto sprawdzać granicę przed DPEEK.
- Bez części testującej PC nie można udowodnić, że wartość 1
  pierwszego bajtu sektora jest wiarygodnym markerem wolnego miejsca.
- Wymagania dotyczące QMEG, napędu z PERCOM, Atari DOS obsługującego
  DD, i mapy RAM wymagają odtworzenia rzeczywistej konfiguracji.

Testować wyłącznie na kopii roboczego ATR/obrazu dysku, nie na
oryginalnej dyskietce ani istniejącym systemowym dysku.

## 7. Jak importować

W Turbo BASIC XL, z odpowiedniego dysku lub w emulatorze:
    NEW
    ENTER "D:TMPCHK.LST"
    LIST
    SAVE "D:TMPCHK.BAS"

Plik LST jest tekstem ATASCII, nie tokenizowanym BAS. SAVE w interpreterze
tworzy tokenizowany plik. Przed RUN potrzebne są właściwe binaria
CFBDRV2.OBJ i DRV8.OBJ oraz roboczy nośnik TRANSFER.
Nie wolno uruchamiać programu na dyskietce z ważną zawartością.

## 8. Źródła techniczne i ograniczenia

- Turbo BASIC XL 1.5, oryginalny podręcznik/rozszerzenia:
  https://atariwiki.org/wiki/attach/Turbo-BASIC%20XL/TURBO-BASIC_XL_Manual.pdf
  https://atariwiki.org/wiki/attach/Turbo-BASIC%20XL/TURBO-BASIC_XL-Expanded_Documentation.pdf
  https://www.atarionline.pl/biblioteka/materialy_ksiazkowe/Turbo%20Basic%20XL%201.5.%20Nowe%20polecenia%20z%20przykladami.pdf
- ATASCII: buzzer $FD i format kodów:
  https://www.atarimania.com/8bit/files/Assembler_Editor_Atari.pdf
- Atari DOS 2: VTOC, sektory i bitmapa:
  https://atari.fox-1.nl/disk-formats-explained/
  https://www.atariarchives.org/cfn/12/02/0011.php
- Tablica skoków Atari OS:
  https://atariki.krap.pl/index.php/Tablica_skok%C3%B3w
- PERCOM, rozdział 3.2.6:
  https://www.atari800xl.eu/faq/atari-8bit-faq-a4-format.pdf
- Parser TBXL, alternatywa do dodatkowej kontroli:
  https://github.com/dmsc/tbxl-parser
  Nie był dostępny lokalnie; nie uzyskano pełnej tokenizacji.
- Własna rekonstrukcja dwóch listingów MAC/65 wykonana w poprzednim
  etapie projektu TRANSFER (adresy i interfejs USR porównane z kodem).

Nie przeprowadzono testu w oryginalnym Turbo BASIC XL ani emulatorze,
a wynik kontroli statycznej nie jest gwarancją bezbłędnego działania.
Zidentyfikowane poprawki logiczne pozostawiono jako propozycje, aby
nie utracić wartości archiwalnej wydruku.
