10 ;-------------------------------
20 ;Floppy D2: - stacja D1: z dyskiem      transferowym /IBM/
30 ;zmiana CDEVIC na $31 poprzez          DDEVIC:=$30 , DUNIT bez zmian
40 ; - filtracja odwolan do VTOC i katalogu...(poprzez DAUX1 i 2)
50 ; - odporny na istniejaca D2 (filtr dziala tylko gdy blok CFB nie jest odebrany poprawnie :UWAGA !)
60 ;------------------13.04.1994---
70     .OPT NO LIST
80 BUFR = $32
90 VSEROR = $020C
0100 DDEVIC = $0300
0110 CDEVIC = $023A
0120 CCMND = $023B
0130 CAUX1 = $023C
0140 CAUX2 = $023D
0150 DAUX1 = $030A
0160 DAUX2 = $030B
0165 ;
0170     *= $0100
0175 ;
0180 ;nowe polozenie mapy i katalogu
0190 N.VTOC .WORD $02C7
0200 ;przechwyc INT zapisu na szyne
0210 ENTER SEI
0220 ;   LDA VSEROR
0230 ;   STA MAIN+1
0240 ;   LDA VSEROR+1
0250 ;   STA MAIN+2
0260     LDA # <INT
0270     STA VSEROR
0280     LDA # >INT
0290     STA VSEROR+1
0300     CLI
0310     RTS
0320 INT
0330 ; czy nadawany jest CFB?
0340     LDA BUFR+1
0350     CMP # >CCMND ;CFB-rozkaz ?
0360     BNE MAIN     ; nie
0370     LDA BUFR
0380     CMP # <CCMND ;j.w
0390     BNE MAIN     ; nie
0400 ;Do jakiej stacji, D2: ?
0410     LDA #$32
0420     CMP CDEVIC
0430     BEQ NEWDRIVE ;TAK !
0440     LDA #$30     ;wirtualna D2 ?
0450     CMP DDEVIC
0460     BNE MAIN     ;rzecz. napedy
0470     BEQ NEWDISK
0480 NEWDRIVE
0490 ;Zmien D2 na D1, filtruj dysk...
0500 ; system po odwolaniu do nieistniejacej stacji ponownie nada blok CFB az do wyzerowania CRETRY...
0510     DEC DDEVIC   ;$31-1=$30
0520 NEWDISK
0530 ;Czyli stacja D2 po zmianie na 1
0540 ; sprawdz czy dot.obszaru mapy
0550 ; i katalogu...
0560     LDA CAUX2
0570     CMP #1
0580     BNE MAIN
0590     LDA CAUX1
0600     CMP #$68     ;VTOC
0610     BCC MAIN
0620     CMP #$71     ;nad VTOC i kat.
0630     BCS MAIN
0640 ; tak-skieruj w inne miejsce
0650     SEC
0660     SBC #$68     ;...indeks
0670     CLC
0680     ADC N.VTOC   ;...uwzglednij
0690     STA DAUX1
0700     LDA N.VTOC+1
0710     ADC #$00
0720     STA DAUX2
0730 MAIN
0740 ; dalszy ciag w systemowej proc.
0750     JMP $EAAD
0760 ;
0765 ; zainstaluj filtr...
0770     *= $02E0
0780     .WORD ENTER
