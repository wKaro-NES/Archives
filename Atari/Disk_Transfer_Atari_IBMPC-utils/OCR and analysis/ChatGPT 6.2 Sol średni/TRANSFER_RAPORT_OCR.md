# TRANSFER – rekonstrukcja listingów MAC/65

Autor według odręcznej okładki: Wojciech Karolik, 1994.
Pierwszy listing nosi datę 13.04.1994. Drugi nie ma osobnej daty w skanie.

## 1. Metoda i zakres OCR

Czterostronicowy PDF zawiera okładkę i dwa niezależne programy. Strona 2
oraz górna część strony 3 zawierają filtr dyskowy. Dolna część strony 3
i strona 4 zawierają interfejs BASIC. OCR automatyczny (Tesseract) został
porównany z obrazami 300 dpi i poprawiony ręcznie. Przebijająca treść
odwrotu i powtórzone linie 0590–0610 oraz 0210–0230 nie zostały
wprowadzone ponownie. Oba listingi mają po 81 numerowanych linii.

Zachowano mnemoniki, etykiety, wartości, komentarze i numery linii
w oryginalnej konwencji MAC/65; ujednolicono spacje i scalono zawinięte
komentarze. W pierwszym listingu komentarz 0050 zawiera odczyt
„odebrany” i komentarz 0500 zawiera „az do wyzerowania CRETRY”;
ucięcie prawej krawędzi częściowo kompensuje przebicie na okładce.
Długości ciągów kresek w komentarzach są orientacyjne.
Nie ma nieodczytanych operandów instrukcji.

W pierwszym listingu cztery instrukcje w liniach 0220–0250 są
zakomentowane w druku i takie pozostały. Na stronie 3 znajdują się
odręczne dopiski:

- przy 0690 STA DAUX1: „STA CAUX1”
- przy 0720 STA DAUX2: „STA CAUX2”

Nie wiadomo, czy miały zastąpić, czy uzupełnić instrukcje z wydruku.
Nie wprowadzono ich do źródła, aby nie zmieniać oryginalnej logiki.

## 2. Kontrola składni i kodowania

Sprawdzono instrukcje NMOS 6502, dyrektywy .OPT NO LIST, *= oraz .WORD,
nazwy symboli (kropka w N.VTOC jest dozwolona w MAC/65), wartości
operandów, rozmiary instrukcji, rozwiązywanie etykiet oraz wszystkie
przesunięcia względne. Wykonano niezależny, ograniczony dwuprzebiegowy
enkoder 6502, obejmujący dokładnie instrukcje i konstrukcje użyte w
listingach. Skrypt verify_mac65.py i jego wynik WERYFIKACJA_6502.txt
są w archiwum. Nie zastępuje on pełnego MAC/65.

| Parametr | Filtr | Interfejs BASIC |
|---|---|---|
| Numerowane linie | 81 | 81 |
| Instrukcje 6502 | 38 | 50 |
| Skoki względne | 8 | 3 |
| Zasięg skoków | +3 do +61 | -4 do +38 |
| Kod/dane | $0100–$0154 (85 B) | $8000–$8068 (105 B) |
| Dodatkowy segment | $02E0–$02E1 (2 B) | brak |
| Wynik lokalnej kontroli | PASS | PASS |

Filtr: N.VTOC=$0100, ENTER=$0102, INT=$010F, NEWDRIVE=$012B,
NEWDISK=$012E, MAIN=$0152. Słowo RUNAD wynosi $0102.
Interfejs: TRSH=$8007, SETDRV=$8010, DSKINT=$805F, RET=$8062.

Nie przeprowadzono kompilacji oryginalnym MAC/65 ani uruchomienia
w Altirra lub na fizycznym Atari. Nie jest to potwierdzenie poprawności
działania całego systemu z oryginalnym dyskiem TRANSFER.

## 3. Filtr operacji dyskowych D2: (13.04.1994)

### Funkcja

Program instaluje przez RUNAD ($02E0) własną procedurę na wektorze
VSEROR ($020C), czyli IRQ gotowości nadajnika SIO. Sprawdza wskaźnik
BUFR ($32/$33) względem CCMND ($023B). W typowej procedurze OS
XL/XE pierwszy bajt CFB jest już wysłany, a BUFR zwiększa się
przy kolejnym wywołaniu procedury systemowej. Rozwiązanie polega
na zmianie DCB przed kolejną próbą SIO, zamiast przepisywania
wysłanego bajtu identyfikatora urządzenia.

Adres kolejnej procedury $EAAD (ISRODN) jest potwierdzony dla
udokumentowanego OS XL/XE. Nie należy jednak zakładać, że ten
adres jest prawidłowy dla każdego ROM-u Atari.

SIO buduje CDEVIC jako DDEVIC + DUNIT - 1. Przy DUNIT=2:
$31 + 2 - 1 = $32 (D2), po DEC DDEVIC: $30 + 2 - 1 = $31 (D1).
Wydruk wykorzystuje ponowienie transmisji CFB w przypadku niepowodzenia.

CAUX2=$01 (starszy bajt), CAUX1 w zakresie $68–$70 (włącznie):
sektory $0168–$0170 (360–368). Instrukcje SEC/SBC i CLC/ADC
liczą nowy numer sektora. Przeniesienie carry do starszego bajtu
jest kodowo prawidłowe.

| Rola | Sektor DOS (hex / dec) | Sektor TRANSFER (hex / dec) |
|---|---|---|
| VTOC | $0168 / 360 | $02C7 / 711 |
| Katalog – pierwszy | $0169 / 361 | $02C8 / 712 |
| Katalog – ostatni | $0170 / 368 | $02CF / 719 |

Sprawdzono wszystkie 9 wartości, a nie tylko końce przedziału.

### Uwagi funkcjonalne

1. DAUX1/DAUX2 ($030A/$030B) w DCB to inny obszar RAM niż
   CAUX1/CAUX2 ($023C/$023D) w CFB. Sam zapis do DAUX nie
   zmienia aktualnie nadawanego bloku CFB. OS ponownie kopiuje
   pola DCB do CFB przy ponowieniu. W przypadku obecnej fizycznej
   stacji D2, która przyjmie pierwszą ramkę, zmiana nie jest
   natychmiastowym przekierowaniem do D1. DCB mimo to jest
   modyfikowany. To zachowanie jest zgodne z uwagą w komentarzu
   o nieodebranym poprawnie CFB, lecz wymaga testu integracyjnego.

2. Dopisane STA CAUX1 i STA CAUX2 modyfikowałyby bieżącą ramkę
   przed wysłaniem bajtów AUX. Jeżeli dopisać je obok STA DAUX1/2,
   a nie zastąpić, oba bufory byłyby aktualizowane. Zastąpienie
   instrukcji oznaczałoby, że DCB zachowuje pierwotny numer sektora.
   W żadnym z przypadków nie zmieni to bajtu urządzenia, który już
   poszedł na magistralę. Nie da się na tej podstawie rozstrzygnąć
   zamierzonego wariantu.

3. Stałe JMP $EAAD omija ewentualny wcześniej zainstalowany patch
   SIO. Zakomentowane linie 0220–0250 wskazują alternatywę:
   zachowanie dotychczasowego wektora przez samomodyfikację JMP.
   Przy jej włączeniu trzeba zapobiec ponownemu łańcuchowaniu
   własnego wektora podczas powtórnej instalacji.

4. Kod $0100–$0154 leży w stronie sprzętowego stosu 6502
   ($0100–$01FF). Może działać, dopóki stos pozostaje w wysokiej
   części strony, ale nie jest bezwarunkowo bezpieczny.
   Przeniesienie do rzeczywiście zarezerwowanego RAM wymaga
   znajomości układu pamięci całego projektu.

5. Filtr nie rozpoznaje rodzaju polecenia DCMND i może objąć
   inne komendy z odpowiadającymi wartościami AUX. Przekierowanie
   sektorów 711–719 wymaga pewności, że są zarezerwowane przez
   format TRANSFER. Na zwykłym DOS 2 są to sektory danych.
   Filtr nie obejmuje dodatkowego VTOC DOS 2.5 (sektor 1024).

6. SEI/CLI podczas instalacji jest poprawne przy zakładanej
   konfiguracji; nie zachowuje jednak pierwotnego stanu flagi I.
   W bardziej uniwersalnym instalatorze można użyć PHP/SEI i PLP.

## 4. Disk Interface(BASIC)-drive 1

### Funkcja

Współpraca z Atari BASIC:
    STATUS=USR(32768,DCMND,DBUFA,DBYT,DAUX)

Pierwszy parametr USR wskazuje adres kodu ($8000), a licznik
argumentów na stosie ma wynosić 4. BASIC przekazuje pozostałe
wartości jako 16-bitowe (starszy bajt pobierany jako pierwszy).

Program ustawia DUNIT=1, DCMND, DBUFA, DSCTLN oraz DAUX1/2.
Zwykłe komendy trafiają do DSKINV (JDSKINT=$E453). Komenda
$4F (zapis bloku PERCOM, ustawienie parametrów napędu) omija
DSKINV i wywołuje SIOV (JSIOINT=$E459), z DSTATS=$80, czyli
transferem danych do urządzenia; typowa długość PERCOM to 12 B.
DTIMLO=$07. Wartość Y jest zwracana jako słowo $00YY
przez USR=$D4/$D5. Oryginalny Atari BASIC używa tego mechanizmu.

### Potwierdzony błąd logiczny: brak argumentów

Gdy BASIC wywoła USR(32768), licznik argumentów=0.
ASL A i TAY pozostawiają Y=0, lecz program wchodzi do TRSH.
Pierwsze PLA jest już błędne, bo usuwa bajt adresu powrotnego.
DEY daje $FF i pętla wykona 256 PLA, obejmując cały stos.
Nawet jeśli wskaźnik stosu po 256 operacjach wróci do
poprzedniej wartości, nie jest to poprawna obsługa parametrów:
niepotrzebnie odczytywana jest cała strona stosu, przerwania
mogą nadpisać ramki, a poprawny powrót nie jest zagwarantowany.

Najmniejsza proponowana poprawka MAC/65, poza wiernym odczytem:

    0210     TAY
    0215     BEQ BADPAR
    0220 TRSH PLA
    0230     DEY
    0240     BNE TRSH
    0250 BADPAR STY USR
    0260     STY USR+1
    0270     RTS

Oddzielny wariant TRANSFER_DISK_INTERFACE_FIX_MAC65.asm (i DISKFIX.LST)
zawiera wyłącznie powyższą zmianę i również przeszedł kontrolę kodowania.
Wariant ten omija pętlę dla zerowej liczby argumentów i zwraca 0,
tak jak przy innej nieprawidłowej liczbie argumentów. Dla prawidłowych
4 argumentów program nadal wykonuje skok SETDRV. W rzeczywistym BASIC
liczba argumentów jest ograniczona pojemnością stosu.

### Pozostałe uwagi

- DTIMLO jest jednobajtowym timeoutem. Zapis 0 do DTIMLO+1
  zeruje DUNUSE ($0307), czyli pole rezerwowe, nie starszy bajt
  timeoutu; zachowano oryginalny zapis.
- DSCTLN=$02D5 jest systemowym słowem długości sektora dla DSKINV,
  nie tym samym co DBYT=$0308. Przy $4F długość trafia do DBYT.
- Nie wszystkie napędy obsługują PERCOM, nie każda komenda SIO
  jest obsługiwana przez DSKINV; kod nie jest uniwersalnym SIO API.
- Kod pod $8000 musi zostać zabezpieczony przed użyciem przez BASIC,
  DOS, bufor lub inny program. Nie oznacza to automatycznie,
  że adres jest wolny w każdej konfiguracji.
- Przed testami należy użyć kopii obrazu dysku i zweryfikować
  przekierowanie sektorów w debuggerze emulatora.

## 5. Format i import

Pliki .asm są numerowanymi plikami tekstowymi ASCII z LF dla PC.
FILTER.LST i DISKINT.LST zawierają identyczny tekst z końcem linii
ATASCII $9B, w krótkich nazwach 8.3 dla Atari DOS.
Nie są to tokenizowane pliki z SAVE MAC/65.

Po skopiowaniu odpowiedniego pliku na Atari lub do obrazu dysku
można użyć w MAC/65:
    ENTER #D:FILTER.LST
lub:
    ENTER #D:DISKINT.LST

ENTER bez M zastępuje tekst w edytorze. Nie łączyć obu listingów:
mają niezależną numerację oraz inne adresy ładowania.

## 6. Źródła techniczne

- OSS, MAC/65 Reference Manual, rozdz. 2.8, 3.3–3.4, 4.16:
  https://www.atarimania.com/documents/MAC-65-Reference-Manual.pdf
- Atari BASIC Reference Guide, USR:
  https://www.atarimania.com/documents/Atari-Basic-Reference-Guide.pdf
- Wojciech Zientara, Mapa pamięci Atari XL/XE. Procedury wejścia/wyjścia,
  rozdz. 4–5 (SIO, DSKINT):
  https://atarionline.pl/biblioteka/materialy_ksiazkowe/Mapa_pamieci_Atari_XL_XE_Procedury_wejscia_wyjscia.pdf
- Wojciech Zientara, Podstawowe procedury systemu operacyjnego,
  tablica INIT200, ISRODN:
  https://atarionline.pl/biblioteka/materialy_ksiazkowe/Podstawowe_procedury_systemu_operacyjnego.pdf
- Atariki, blok DCB i format AtariDOS 2:
  https://atariki.krap.pl/index.php/DCB
  https://atariki.krap.pl/index.php/Format_AtariDOS_2
- Atari 8-bit FAQ, rozdz. 3.2.6, blok PERCOM:
  https://www.atari800xl.eu/faq/atari-8bit-faq-a4-format.pdf
