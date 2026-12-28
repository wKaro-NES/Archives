# TRANSFER – rekonstrukcja listingu Turbo Pascal 5.0

**Autor programu:** Wojciech Karolik, Olsztyn 1994 (ekran tytułowy).  
**Źródło:** Scan2026-10-10_Transfer_3_TurboPascal5_listing.pdf.  
**Weryfikacja:** 28 grudnia 2026 r.

## 1. Wyniki OCR i zakres weryfikacji

PDF ma 22 strony. Strony 1–21 zawierają cały wydruk programu, z zachodzącymi na siebie fragmentami. Strona 22 to odwrotna strona ostatniej kartki: prześwit wydruku i nieczytelne uwagi odręczne, nie dalszy kod. Zestawiono dwa przebiegi automatycznego OCR, następnie ręcznie odczytano kod ze wszystkich stron 1–21. Program zaczyna się od `program atari_ibm;` i kończy `end.`. Powtórzone wiersze z granic stron połączono.

Plik **TRANSFER.PAS** zawiera pełny odtworzony kod wykonywalny, 1199 wierszy, 44 deklaracje funkcji/procedur. Nazwy, konstrukcje i kolejność zachowano. Wcięcia i odstępy w niektórych napisach interfejsu ujednolicono; wyłączone fragmenty kodu mają zachowane komentarze, jeśli mogły mieć znaczenie dla działania. Nie odtworzono dosłownie wszystkich komentarzy opisowych i separatorów wydruku; dla celów archiwalnych w ZIP umieszczono surowe OCR obu przebiegów, z podziałem na strony. W szczególności liczba spacji w tekstach ekranu tytułowego i wypełnieniach interfejsu jest przybliżona. Odręczna uwaga na stronie 10 przy zapisie nazwy sugeruje dodatkowy warunek jjj>10; zachowano ją jako komentarz, bez zmieniania instrukcji. Odręczne uwagi na stronie 22 nie zostały wiarygodnie odczytane w całości.

Kod źródłowy zapisano jako ASCII z zakończeniami wierszy CRLF (MS-DOS). Nie ma dopisanych fikcyjnych procedur ani konwersji do Delphi/Free Pascal. Używa CRT, DOS, Registers, Intr, Mem i MemW oraz Seg/Ofs, właściwych dla Turbo Pascal i real mode DOS.

**Wynik:** własny parser podzbioru składni używanych konstrukcji pascalowych akceptuje cały program (9713 tokenów, 44 procedury i funkcje). Sprawdzono instrukcje, deklaracje, bloki i delimitery. Nie jest to pełny kompilator ani kontrola typów. Brak dostępnego Turbo Pascal 5.0 i testu z rzeczywistym kontrolerem dyskietek; nie zbudowano pliku EXE. Nie można zatem zagwarantować kompilowalności i poprawności wykonania.

## 2. Funkcjonalność

Program transferuje pliki między MS-DOS i Atari DOS dwukierunkowo, pokazuje katalogi, wolne miejsce, podgląd zawartości, umożliwia wybieranie wielu plików, kasowanie plików Atari, zmianę przypisania napędów oraz przygotowanie/testowanie dyskietki transferowej. Domyślnie A: to napęd dysku Atari (BIOS DL=0), B: to dysk MS-DOS (DOS drive nr 2).

| Procedura | Strona PDF | Rola |
|---|---:|---|
| init_disk, sector, sec_atr | 2–3 | BIOS, bufor DMA, odczyt/zapis sektorów |
| load_dir2, load_dir | 3–4 | identyfikacja formatu, VTOC i katalog |
| link_sec, unlink_sec | 4 | kolejka FIFO w pamięci |
| avail, free, busy | 5 | dostępność i rezerwacja sektorów |
| alarm, load_atr, load | 5–6 | odczyt Atari i zapis pliku MS-DOS |
| save_dir, erase | 7 | zapis VTOC/katalogu, kasowanie |
| load_ibm, dos_name | 7–8 | odczyt pliku PC, nazwy plików |
| save | 9–10 | zapis pliku Atari |
| wrt_bios, rd_bios, win_ini, put_logo, title, open_win | 10–12 | tekstowy interfejs BIOS/CRT |
| pc_free, atr_free, cursor, win_dir, view_atr, win_del | 12–14 | katalog Atari, podgląd i kasowanie |
| cat_buf, line, get_put, look_path, overwrite, xchdir, win_cat | 15–18 | katalog MS-DOS i selekcja |
| atr2pc, pc2atr | 18–19 | transfer |
| scan_disk, comm, menu | 19–21 | operacje specjalne i menu |

## 3. Zgodność z częściami MAC65 i Turbo BASIC XL

| Cecha | Turbo Pascal | Atari (odtworzony wcześniejszy listing) |
|---|---|---|
| Geometria fizyczna | 40 ścieżek, 18 sektorów, 1 głowica, 256 B | PERCOM 40,0,0,18,0,4,1,0,255,0,0,0 |
| Numery sektorów | 1..720 ($2D0) | 1..720 |
| BOOT identyfikator | 0,1,0,7,6,7,76,113,228 | identyczny |
| Adres nowego VTOC | BOOT[126]+256*BOOT[127] | PL zapisany little-endian |
| Standardowy VTOC | $168=360 | $168 |
| Nowy katalog | 8 sektorów po VTOC | PL+1..PL+8 |
| Przykładowy nowy VTOC | odczyt z BOOT | MAC65 N.VTOC=$02C7, TBXL wybiera dynamicznie |
| Bitmapa | bajt 10+N DIV 8, maska $80 SHR (N AND 7) | identyczna |
| Wolne sektory | VTOC[3] + 256*VTOC[4] | identyczne pole |
| Test fizyczny | scan_disk zapisuje znacznik 1 do buf[0] | SCAN Atari sprawdza PEEK(XBUF)=1 |

Dane pliku w sektorze: offsety 0..252, czyli 253 B; offset 253 zawiera numer pliku w bitach 7..2 oraz dwa starsze bity numeru następnego sektora; offset 254 zawiera młodszy bajt numeru; offset 255 zawiera liczbę bajtów danych. Koniec łańcucha oznacza następny sektor 0. Katalog ma 64 wpisy po 16 B (osiem wpisów w pierwszych 128 B każdego sektora), zgodnie z konwencją Atari DOS 2 double density.

Fizyczne mapowanie w PC:
```pascal
r.ch:=(num-1) div track;
r.cl:=(num-1) mod track +1;
r.dh:=0;
```
Sektor 1 = C0/H0/S1; 360 = C19/H0/S18; 720 = C39/H0/S18. W BIOS INT 13h AH=2 oznacza odczyt, AH=3 zapis. Kod zmienia dwa pola tablicy parametrów wskazywanej przez wektor INT 1Eh: +3 na 1 (256 B), +4 na 18. Następnie przywraca wartości. XOR $FF wykonywany przed zapisem i po odczycie kompensuje odwróconą konwencję bajtów fizycznych między platformami; program nie wymaga standardowego systemu plików FAT na dysku transferowym. Zgodność faktycznej polaryzacji z danym kontrolerem wymaga testu fizycznego.

Bufor 521 B i wyliczanie offsetu chronią transfer DMA 256 B przed przejściem przez granicę 64 KiB. Model potwierdza to dla każdego możliwego offsetu 16-bitowego.

**Wniosek:** protokół danych obu stron jest spójny i bardzo charakterystyczny dla tego projektu. To nie jest transfer przez port szeregowy ani standardowa dyskietka MS-DOS: PC operuje bezpośrednio na sektorach Atari. Sam zgodny format nie eliminuje błędów instalatora Atari, które opisano w poprzednim raporcie.

## 4. Problemy oryginału, nie poprawki OCR

Numery wierszy odnoszą się do TRANSFER.PAS; numery stron – do PDF (od 1). W poniższych miejscach zapis odpowiada skanowi.

### Krytyczne

1. **Przepełnienie tablicy cat (str. 2, 15; wiersze 57, 811).** Zadeklarowano `cat:array[1..pcmax] of searchrec` (pcmax=11), lecz `cat_buf` zapisuje `cat[df+1]:=info` zanim sprawdzi limit. Już przy 11 rekordach następuje zapis poza tablicą (także gdy 12. rekord nie istnieje). Program przewiduje dodatkowy rekord do wykrywania dalszej strony. Minimalna naprawa: deklaracja `cat:array[1..pcmax+1] of searchrec;`; lepiej dodatkowo sprawdzać doserror przed zapisaniem rekordu.

2. **Indeksy katalogu Atari (str. 9, 13–14).** W save i win_del warunek `dir[fnd].f_stat<>0` jest badany przed `fnd<64`; przy pełnym katalogu odczytuje się dir[64]. Win_dir może odwołać się do dir2[fle+hor] poza końcem, a także w pętli rysowania ostatniego okna. Filtr usuniętych plików w load_dir2 nie zwraca ich liczby i nie inicjalizuje pozostałych pozycji dir2. Należy pamiętać liczbę rzeczywiście osiągalnych wpisów, badać granice jako pierwsze i ograniczyć przesuwanie kursora.

3. **Niepełny zapis uznawany za udany (str. 6, 9–10).** W save po wyczerpaniu wolnych sektorów ustawia się fnd=0 i tworzy wpis pliku o skróconej długości; save może zwrócić TRUE. W load niepełny BlockWrite kończy pętlę, ale sukces zależy tylko od IOResult (BlockWrite z argumentem wyniku może zwrócić mniej rekordów bez błędu wykonania). W obu kierunkach należy osobno śledzić pełną liczbę bajtów, odmówić zapisu przy braku miejsca albo jawnie raportować plik częściowy, oraz zwolnić pozostałą kolejkę.

4. **Niezwalidowana długość danych i łańcuch (str. 6).** `fill:=buf[255]; move(buf,data,fill)` pozwala uszkodzonemu sektorowi nadpisać rekord (data ma tylko 253 B). Pętla kończy się, gdy head=0 LUB ln=0, nie sprawdza zgodności obu warunków. Brakuje detekcji powtórzonych sektorów, poprawnego zakresu fill, rezerwacji i liczby sektorów. Wymaga kontroli przed Move; sukces tylko jeśli zakończenie łańcucha zgadza się z deklarowaną długością.

5. **Kasowanie nieatomowe (str. 7, 14).** erase zwalnia każdy przeczytany sektor w VTOC znajdującym się w RAM przed zakończeniem operacji. Po ESC, błędzie sektora lub odczytu katalogu zmodyfikowana mapa pozostaje w pamięci. Przy następnym kasowaniu bez ponownego odczytu może zostać zapisana na dysk. save_dir zapisuje VTOC przed katalogiem, co chroni zapis nowego pliku, ale w przypadku usuwania i błędu zapisu katalogu stary wpis może wskazywać na zwolnione już sektory. Przy kasowaniu najpierw zwalidować cały łańcuch, przechować kopię mapy, a w razie błędu przywrócić lub ponownie wczytać VTOC. Rozróżnić kolejność zatwierdzania przy zapisie i kasowaniu.

6. **scan_disk jest destrukcyjny (str. 20).** Odczytuje sektory 1–3, a zapisuje sektory 4–720 (717 sektorów). Nie jest zwykłym testem odczytu! To część wieloetapowego przygotowania dyskietki transferowej z instalatorem na Atari. Nigdy nie uruchamiać na dyskietce zawierającej jedyną kopię danych.

### Istotne

7. **Blokada pliku przy nadpisywaniu (str. 9, 14).** win_del respektuje bit $20, ale save wywołuje erase bez sprawdzenia blokady. Należy przenieść kontrolę do erase lub dodać ją w save.
8. **Wyciek pamięci (str. 6, 9–10).** Po rozpoczęciu transferu save ma wiele wcześniejszych EXIT, również przy pełnym katalogu czy błędzie dysku. Wiele ścieżek nie opróżnia FIFO. load przy częściowym zapisie również może pozostawić kolejkę. Wprowadzić wspólną procedurę sprzątania i wywoływać na wszystkich wyjściach.
9. **Plik o rozmiarze będącym wielokrotnością 253 B (str. 8).** load_ibm dołącza kolejny pusty rekord po osiągnięciu EOF. Przy pliku 253 B powstaną dwa sektory, drugi z fill=0; przy 506 B – trzy. Jest to zbędna alokacja i przypadek brzegowy podglądu (granica pętli fill-1 dla byte). Należy świadomie obsłużyć plik pusty i nie dołączać pustego sektora do niepustego pliku.
10. **Nazewnictwo (str. 8–10).** W dos_name warunek kkk<9 odrzuca poprawną nazwę z ośmioma znakami przed kropką, np. ABCDEFGH.TXT. Pozycja 9 powinna być dopuszczona dla pierwszej kropki. Program może też obcinać albo nadpisywać pole 8+3 po nietypowych nazwach; odręczna uwaga przy zapisie sugeruje ograniczenie jjj>10. Dobrze rozdzielić nazwę i rozszerzenie i zwalidować ich długości przed zapisem.
11. **Błędy FindFirst/FindNext (str. 15).** cat_buf uznaje wyłącznie DOS error 18 za zakończenie; inny błąd nie daje poprawnych danych. W win_cat przy df=0 wyświetla line(true,1) mimo braku plików. Powinna istnieć obsługa pustego katalogu i wszystkich kodów błędów.
12. **Nieudany transfer i numeryczne nazwy (str. 19).** Po zapisie pc2atr używa Val(select[nfle],mvd,ackn); nieudana operacja może pozostawić oryginalną nazwę liczbową. Np. plik o nazwie 123 bez rozszerzenia spowoduje dir[123]. Trzeba odróżniać wynik zapisu od nazwy i sprawdzić mvd w 0..63.
13. **BIOS i tablica parametrów (str. 3).** Kod modyfikuje pamięć wskazywaną przez INT 1Eh wprost. Na niektórych BIOS-ach może to być ROM, a nie modyfikowalna kopia w RAM. Zamiast tego należy zainstalować własną kopię DPT w RAM, zachować i przywrócić wektor oraz sprawdzić wymagania resetu FDC. Program nie jest przeznaczony do współczesnego USB/FAT lub trybu chronionego.
14. **Weryfikacja dysku (str. 4).** Brak rozpoznania BOOT nie uniemożliwia próby odczytu VTOC z sektora 360. load_dir2 nie sprawdza typu VTOC i spójności mapy, więc przypadkowe dane odczytane bez błędu BIOS mogą zostać uznane za dysk Atari.
15. **Drobny błąd ekranu tytułowego (str. 11).** Przy przekroczeniu 59 sekund odejmowane jest 59 zamiast 60; w efekcie przy przejściu przez minutę zwykle czeka sekundę dłużej.

## 5. Zalecana weryfikacja kompilatorem

- Uruchomić legalnie posiadany Turbo Pascal 5.0 w MS-DOS; wczytać TRANSFER.PAS i wykonać Compile (Alt+F9) lub TPC TRANSFER.PAS.
- Do diagnostyki na kopii kodu: {$R+} (sprawdzanie zakresu), {$B-} (short-circuit), {$S+} (stos). Oryginał może ujawnić błędy zakresów już w czasie przeglądania katalogu. Nie dodano tych dyrektyw do OCR, aby nie zmieniać działania.
- Z wykorzystaniem bezpiecznych kopii obrazów lub rzeczywistej wymiennej dyskietki testowej: przetestować katalog 0, 1, 11, 12, 63, 64 plików; rozmiary 0, 1, 252, 253, 254, 506 bajtów; rozproszony łańcuch, uszkodzony sektor, brak wolnego miejsca, blokadę zapisu, ESC podczas odczytu/kasowania i transfer obu kierunków z porównaniem binarnym.
- Emulator musi rzeczywiście obsługiwać niestandardowe rozmiary sektorów i zapis przez emulowany FDC; proste montowanie ATR jako dysku FAT nie jest właściwą metodą.

## 6. Źródła techniczne i pliki

- Borland, Turbo Pascal 5.0 Reference Guide (1989): https://bitsavers.org/pdf/borland/turbo_pascal/Turbo_Pascal_Version_5.0_Reference_Guide_1989.pdf
- Borland, Turbo Pascal 5.0 User's Guide (1989): https://bitsavers.org/pdf/borland/turbo_pascal/Turbo_Pascal_Version_5.0_Users_Guide_1989.pdf
- Atari DOS 2.0d – geometria, VTOC i układ danych: https://github.com/jhallen/atari-tools/blob/master/readme.md
- Ralf Brown Interrupt List – INT 1Eh / diskette parameter table: https://thelp.zdrojak.dev/?file=Norton+Guides%2Frbint.json.gz&topic=1974828
- Poprzednie lokalne rekonstrukcje: TRANSFER_DISK_INTERFACE_MAC65.asm, TMPCHK_TBXL.txt i raport Turbo BASIC XL.

W ZIP: TRANSFER.PAS, raport, verify_tp.py, WERYFIKACJA_TP.txt, OCR surowe w dwóch wariantach. Verifier jest samodzielny (Python 3), nie wykonuje operacji dyskowych. Nie instalowano poprawek w kodzie historycznym. Wynik testów modelowych nie dowodzi poprawności całego programu.
