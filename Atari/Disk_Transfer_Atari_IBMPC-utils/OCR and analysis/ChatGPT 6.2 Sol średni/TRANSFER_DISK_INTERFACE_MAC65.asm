10     .OPT NO LIST
20 ;Disk Interface(BASIC)-drive 1
30 ;USR(ADR,dcmnd,dbufa,dbyt,daux1&2)
40 ; ...zwraca status operacji
50 ADR   = $8000
60 ;
70 JDSKINT = $E453
75 JSIOINT = $E459
80 USR    = $D4
85 DDEVIC = $0300
90 DUNIT  = $0301
0100 DCMND = $0302
0105 DSTATS = $0303
0110 DBUFA = $0304
0115 DTIMLO = $0306
0117 DBYT = $0308
0120 DAUX1 = $030A
0130 DSCTLN = $02D5
0140 ;
0150     *= ADR
0160     PLA          ;il.parametrow
0170     CMP #$04
0180     BEQ SETDRV
0190 ; zdejmij czesc param. ze stosu
0200     ASL A
0210     TAY
0220 TRSH PLA
0230     DEY
0240     BNE TRSH
0250     STY USR
0260     STY USR+1    ;usr=0 ->param.!
0270     RTS
0280 SETDRV
0290     LDA #$01     ;floppy 1
0300     STA DUNIT
0310 ; rozkaz
0320     PLA
0330     PLA
0340     STA DCMND
0350 ; adres bufora
0360     PLA
0370     STA DBUFA+1
0380     PLA
0390     STA DBUFA
0400 ; dlugosc bufora
0410     PLA
0420     STA DSCTLN+1
0430     PLA
0440     STA DSCTLN
0450 ;
0460     PLA
0470     STA DAUX1+1  ;...DAUX2
0480     PLA
0490     STA DAUX1
0495 ; Czy DiskInt poradzi sobie ?
0500     LDA DCMND
0510     CMP #$4F     ;...set density
0520     BNE DSKINT
0525 ;..NIE !
0530     LDA DSCTLN
0540     STA DBYT
0550     LDA DSCTLN+1
0560     STA DBYT+1
0561     LDA #$80
0562     STA DSTATS   ;send
0563     LDA #$07     ;timeout
0564     STA DTIMLO
0565     LDA #0
0566     STA DTIMLO+1
0567     LDA #$31     ;floppy
0568     STA DDEVIC
0569     JSR JSIOINT
0570     JMP RET
0572 DSKINT
0580     JSR JDSKINT
0590 ; zwroc status(rej Y) dla USR...
0595 RET
0600     LDA #$00
0610     STA USR+1    ;MSB "zwrotu"
0620     STY USR      ;LSB-status
0630     RTS
