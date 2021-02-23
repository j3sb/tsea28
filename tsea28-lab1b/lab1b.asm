;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 
;; Mall för lab1 i TSEA28 Datorteknik Y
;;
;; 210105 KPa: Modified for distance version
;;

	;; Ange att koden är för thumb mode
	.thumb
	.text
	.align 2

	;; Ange att labbkoden startar här efter initiering
	.global	main
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Ange vem som skrivit koden
;;               student LiU-ID: Jonbo278
;; + ev samarbetspartner LiU-ID:____________
;;
;; Placera programmet här

; Definitioner för registeradresser (32-bitars konstanter)
GPIOHBCTL	.equ	0x400FE06C
RCGCUART	.equ	0x400FE618
RCGCGPIO	.equ	0x400fe608
UART0_UARTIBRD	.equ	0x4000c024
UART0_UARTFBRD	.equ	0x4000c028
UART0_UARTLCRH	.equ	0x4000c02c
UART0_UARTCTL	.equ	0x4000c030
UART0_UARTFR	.equ	0x4000c018
UART0_UARTDR	.equ	0x4000c000
GPIOA_GPIOAFSEL	.equ	0x40004420
GPIOA_GPIODEN	.equ	0x4000451c
GPIOE_GPIODATA	.equ	0x400240fc
GPIOE_GPIODIR	.equ	0x40024400
GPIOE_GPIOAFSEL	.equ	0x40024420
GPIOE_GPIOPUR	.equ	0x40024510
GPIOE_GPIODEN	.equ	0x4002451c
GPIOE_GPIOAMSEL	.equ	0x40024528
GPIOE_GPIOPCTL	.equ	0x4002452c
GPIOF_GPIODATA	.equ	0x4002507c
GPIOF_GPIODIR	.equ	0x40025400
GPIOF_GPIOAFSEL	.equ	0x40025420
GPIOF_GPIODEN	.equ	0x4002551c
GPIOF_GPIOLOCK	.equ	0x40025520
GPIOKEY		.equ	0x4c4f434b
GPIOF_GPIOPUR	.equ	0x40025510
GPIOF_GPIOCR	.equ	0x40025524
GPIOF_GPIOAMSEL	.equ	0x40025528
GPIOF_GPIOPCTL	.equ	0x4002552c

STRING		.equ	0x010000c0
PASSWORD	.equ	0x20001010
FAILCOUNT	.equ	0x2000102C

ASCIIFAILCOUNT1	.equ	0x20001042
ASCIIFAILCOUNT2	.equ	0x20001046

main:				; Start av programmet
	
	bl inituart ;; init
	bl initGPIOE
	bl initGPIOF
	bl initvalues
	bl activatealarm


endloop:
	bl getkey
	cmp r4, #0xA
	beq activate

	cmp r4, #0xF
	beq test

	cmp r4, #0xC
	beq testlong

	bl addkey

	b endloop

activate:
	bl activatealarm
	b endloop

test:
	bl checkcode
	cmp r4, #0x0
	beq failed

	bl deactivatealarm
	b endloop

failed:
	mov r4,  #(FELKOD & 0xffff)
	movt r4, #(FELKOD >> 16)
	mov r5, #14

	push {lr}
	bl printstring
	pop {lr}

	mov r0,  #(FAILCOUNT & 0xffff)
	movt r0, #(FAILCOUNT >> 16)

	ldr r4, [r0]

	bl converttoascii

	mov r4,  #(ASCIIFAILCOUNT1 & 0xffff)
	movt r4, #(ASCIIFAILCOUNT1 >> 16)

	str r5, [r4]

	mov r5, #4

	push {lr}
	bl printstring
	pop {lr}


	mov r4,  #(ASCIIFAILCOUNT2 & 0xffff)
	movt r4, #(ASCIIFAILCOUNT2 >> 16)

	str r6, [r4]

	mov r5, #4

	push {lr}
	bl printstring
	pop {lr}

	mov r0,  #(FAILCOUNT & 0xffff)
	movt r0, #(FAILCOUNT >> 16)

	ldr r4, [r0]

	add r4, #1

	str r4, [r0]

	b endloop

testlong:
	bl checkcode
	cmp r4, #0x0
	beq activate

	bl checkcodelong
	cmp r4, #0x0
	beq activate

	bl activatealarm

	bl getkey
	bl changepassword

	bl getkey
	bl changepassword

	bl getkey
	bl changepassword

	bl getkey
	bl changepassword

	b endloop



initvalues:
	mov r0,  #(FAILCOUNT & 0xffff) ; set fail count to 0
	movt r0, #(FAILCOUNT >> 16)

	mov r1, #0
	str r1, [r0]

	mov r0,  #(FELKOD & 0xffff) ; set string to "Felaktig kod!"
	movt r0, #(FELKOD >> 16)

	mov r1,  #(0x616c6546 & 0xFFFF)
	movt r1, #(0x616c6546 >> 16)

	str r1, [r0]
	add r0, r0, #4

	mov r1,  #(0x6769746b & 0xFFFF)
	movt r1, #(0x6769746b >> 16)

	str r1, [r0]
	add r0, r0, #4

	mov r1,  #(0x646f6b20 & 0xFFFF)
	movt r1, #(0x646f6b20 >> 16)

	str r1, [r0]
	add r0, r0, #4

	mov r1,  #(0x00002021 & 0xFFFF)
	movt r1, #(0x00002021 >> 16)

	str r1, [r0]

	bx lr


;; converts r4 to a string in r5 and r6 in ascii
;; förstör r0, r1, r3, r4, r5, r6
converttoascii:
	mov r0, #2
afterconvertinit1:
	mov r1, #4
afterconvertinit2:
	mov r3, r4
	lsl r3, #0x1F
	cmp r3, #0x0
	beq push0

	lsl r5, #8
	orr r5, r5, #0x31 ; 1 in ascii

aftercompareascii:
	lsr r4, #1

	sub r1, #1
	cmp r1, #0x0
	bne afterconvertinit2

	push {r5}

	sub r0, #1
	cmp r0, #0x0
	bne afterconvertinit1

	pop {r5}
	pop {r6}

	bx lr



push0:
	lsl r5, #8
	orr r5, r5, #0x30 ; 0 in ascii

	b aftercompareascii



;; Utskrift av en sträng på serieport
;; r4 innehåller strängen att skriva ut (pekare)
;; r5 innehåller längden
;; returnerar först när alla tecken skickats
;; förstör r0, r1, r2, r4, r5
printstring:
	push {lr}
afterpush:
	ldrb r0, [r4]
	bl printchar

	sub r5, r5, #1
	add r4, r4, #1

	cmp R5, #0x0
	bne afterpush
	pop {lr}
	bx lr

;; Sätter led grön
;; förstör r0, r1
deactivatealarm:
	mov r0,  #(GPIOF_GPIODATA & 0xffff)
	movt r0, #(GPIOF_GPIODATA >> 16)

	mov r1, #0x8

	str r1, [r0]

	bx lr


FELKOD	.equ	0x20001016
;; Sätter led röd
;; förstör r0, r1, r2, r4, r5
activatealarm:
	mov r0,  #(GPIOF_GPIODATA & 0xffff)
	movt r0, #(GPIOF_GPIODATA >> 16)

	mov r1, #0x2

	str r1, [r0]

	bx lr


;; läser vilken key är tryckt
;; returnerar i r4 vilken som blev tryckt
;; förstör r2, r3, r4
getkey:
	; init
	push {lr}
	mov r3,  #(GPIOE_GPIODATA & 0xFFFF)
	movt r3, #(GPIOE_GPIODATA >> 16)
afterinitgetkey:
	ldr r4, [r3]
	and r2, r4,  #0x10 ;10000 get bit 4
	cmp r2, #0x10
	beq afterinitgetkey

waitforrelease:

	ldr r4, [r3]
	and r2, r4,  #0x10 ;10000 get bit 4
	cmp r2, #0x10
	bne waitforrelease

	and r4, r4, #0xF
	pop {lr}
	bx lr


CODE		.equ	0x20001000
CODELONG	.equ	0x20001004
;; Sätter till adressen CODE och pushar slutet till CODELONG
;; r4 innehåller värdet att byta
;; förstör r2, r3
addkey:
	mov r3,  #(CODE & 0xFFFF)
	movt r3, #(CODE >> 16)

	ldr r2, [r3]

	and r5, r2, #0xFF000000
	lsr r5, r5, #0x18

	lsl r2, r2, #0x8
	orr r2, r2, r4

	str r2, [r3]

	mov r3,  #(CODELONG & 0xFFFF)
	movt r3, #(CODELONG >> 16)

	ldr r2, [r3]

	lsl r2, r2, #0x8
	orr r2, r2, r5

	str r2, [r3]

	bx lr


;; Sätter till adressen PASSWORD
;; r4 innehåller värdet att byta
;; förstör r2, r3
changepassword:
	mov r3,  #(PASSWORD & 0xFFFF)
	movt r3, #(PASSWORD >> 16)

	ldr r2, [r3]

	lsl r2, r2, #0x8
	orr r2, r2, r4

	str r2, [r3]

	bx lr

MAXINT	.equ	0xFFFFFFFF
;; Sätter till adressen CODE till 0xFFFFFFFF
;; förstör r2, r3
clearinput:
	mov r3,  #(CODE & 0xFFFF)
	movt r3, #(CODE >> 16)

	mov r2,  #(MAXINT & 0xFFFF)
	movt r2, #(MAXINT >> 16)

	str r2, [r3]

	bx lr


;; Kollar om coden i CODE är samma än i PASSWORD
;; returnerar 1 i r4 om coden är rätt annars 0
;; förstör r2, r3
checkcode:
	mov r3,  #(CODE & 0xFFFF)
	movt r3, #(CODE >> 16)

	mov r2,  #(PASSWORD & 0xFFFF)
	movt r2, #(PASSWORD >> 16)

	ldr r1, [r3]
	ldr r0, [r2]

	cmp r0, r1
	beq setr4to1
	mov r4, #0
	bx lr

;set r4 to #1
setr4to1:
	mov r4, #1
	bx lr


;; Kollar om coden i CODELONG är samma än i PASSWORD
;; returnerar 1 i r4 om coden är rätt annars 0
;; förstör r2, r3
checkcodelong:
	mov r3,  #(CODELONG & 0xFFFF)
	movt r3, #(CODELONG >> 16)

	mov r2,  #(PASSWORD & 0xFFFF)
	movt r2, #(PASSWORD >> 16)

	ldr r1, [r3]
	ldr r0, [r2]

	cmp r0, r1
	beq setr4to1
	mov r4, #0
	bx lr

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;,
;;;
;;; Allt här efter ska inte ändras
;;;
;;; Rutiner för initiering
;;; Se labmanual för vilka namn som ska användas
;;;
	
	.align 4

;; 	Initiering av seriekommunikation
;;	Förstör r0, r1 
	
inituart:
	mov r1,#(RCGCUART & 0xffff)		; Koppla in serieport
	movt r1,#(RCGCUART >> 16)
	mov r0,#0x01
	str r0,[r1]

	mov r1,#(RCGCGPIO & 0xffff)
	movt r1,#(RCGCGPIO >> 16)
	ldr r0,[r1]
	orr r0,r0,#0x01
	str r0,[r1]		; Koppla in GPIO port A

	nop			; vänta lite
	nop
	nop

	mov r1,#(GPIOA_GPIOAFSEL & 0xffff)
	movt r1,#(GPIOA_GPIOAFSEL >> 16)
	mov r0,#0x03
	str r0,[r1]		; pinnar PA0 och PA1 som serieport

	mov r1,#(GPIOA_GPIODEN & 0xffff)
	movt r1,#(GPIOA_GPIODEN >> 16)
	mov r0,#0x03
	str r0,[r1]		; Digital I/O på PA0 och PA1

	mov r1,#(UART0_UARTIBRD & 0xffff)
	movt r1,#(UART0_UARTIBRD >> 16)
	mov r0,#0x08
	str r0,[r1]		; Sätt hastighet till 115200 baud
	mov r1,#(UART0_UARTFBRD & 0xffff)
	movt r1,#(UART0_UARTFBRD >> 16)
	mov r0,#44
	str r0,[r1]		; Andra värdet för att få 115200 baud

	mov r1,#(UART0_UARTLCRH & 0xffff)
	movt r1,#(UART0_UARTLCRH >> 16)
	mov r0,#0x60
	str r0,[r1]		; 8 bit, 1 stop bit, ingen paritet, ingen FIFO
	
	mov r1,#(UART0_UARTCTL & 0xffff)
	movt r1,#(UART0_UARTCTL >> 16)
	mov r0,#0x0301
	str r0,[r1]		; Börja använda serieport

	bx  lr


;; Initiering av port F
;; Förstör r0, r1, r2
initGPIOF:
	mov r1,#(RCGCGPIO & 0xffff)
	movt r1,#(RCGCGPIO >> 16)
	ldr r0,[r1]
	orr r0,r0,#0x20		; Koppla in GPIO port F
	str r0,[r1]
	nop 			; Vänta lite
	nop
	nop

	mov r1,#(GPIOHBCTL & 0xffff)	; Använd apb för GPIO
	movt r1,#(GPIOHBCTL >> 16)
	ldr r0,[r1]
	mvn r2,#0x2f		; bit 5-0 = 0, övriga = 1
	and r0,r0,r2
	str r0,[r1]

	mov r1,#(GPIOF_GPIOLOCK & 0xffff)
	movt r1,#(GPIOF_GPIOLOCK >> 16)
	mov r0,#(GPIOKEY & 0xffff)
	movt r0,#(GPIOKEY >> 16)
	str r0,[r1]		; Lås upp port F konfigurationsregister

	mov r1,#(GPIOF_GPIOCR & 0xffff)
	movt r1,#(GPIOF_GPIOCR >> 16)
	mov r0,#0x1f		; tillåt konfigurering av alla bitar i porten
	str r0,[r1]

	mov r1,#(GPIOF_GPIOAMSEL & 0xffff)
	movt r1,#(GPIOF_GPIOAMSEL >> 16)
	mov r0,#0x00		; Koppla bort analog funktion
	str r0,[r1]

	mov r1,#(GPIOF_GPIOPCTL & 0xffff)
	movt r1,#(GPIOF_GPIOPCTL >> 16)
	mov r0,#0x00		; använd port F som GPIO
	str r0,[r1]

	mov r1,#(GPIOF_GPIODIR & 0xffff)
	movt r1,#(GPIOF_GPIODIR >> 16)
	mov r0,#0x0e		; styr LED (3 bits), andra bitar är ingångar
	str r0,[r1]

	mov r1,#(GPIOF_GPIOAFSEL & 0xffff)
	movt r1,#(GPIOF_GPIOAFSEL >> 16)
	mov r0,#0		; alla portens bitar är GPIO
	str r0,[r1]

	mov r1,#(GPIOF_GPIOPUR & 0xffff)
	movt r1,#(GPIOF_GPIOPUR >> 16)
	mov r0,#0x11		; svag pull-up för tryckknapparna
	str r0,[r1]

	mov r1,#(GPIOF_GPIODEN & 0xffff)
	movt r1,#(GPIOF_GPIODEN >> 16)
	mov r0,#0xff		; alla pinnar som digital I/O
	str r0,[r1]

	bx lr


;; Initiering av port E
;; Förstör r0, r1
initGPIOE:
	mov r1,#(RCGCGPIO & 0xffff)    ; Clock gating port (slå på I/O-enheter)
	movt r1,#(RCGCGPIO >> 16)
	ldr r0,[r1]
	orr r0,r0,#0x10		; koppla in GPIO port B
	str r0,[r1]
	nop			; vänta lite
	nop
	nop

	mov r1,#(GPIOE_GPIODIR & 0xffff)
	movt r1,#(GPIOE_GPIODIR >> 16)
	mov r0,#0x0		; alla bitar är ingångar
	str r0,[r1]

	mov r1,#(GPIOE_GPIOAFSEL & 0xffff)
	movt r1,#(GPIOE_GPIOAFSEL >> 16)
	mov r0,#0		; alla portens bitar är GPIO
	str r0,[r1]

	mov r1,#(GPIOE_GPIOAMSEL & 0xffff)
	movt r1,#(GPIOE_GPIOAMSEL >> 16)
	mov r0,#0x00		; använd inte analoga funktioner
	str r0,[r1]

	mov r1,#(GPIOE_GPIOPCTL & 0xffff)
	movt r1,#(GPIOE_GPIOPCTL >> 16)
	mov r0,#0x00		; använd inga specialfunktioner på port B	
	str r0,[r1]

	mov r1,#(GPIOE_GPIOPUR & 0xffff)
	movt r1,#(GPIOE_GPIOPUR >> 16)
	mov r0,#0x00		; ingen pullup på port B
	str r0,[r1]

	mov r1,#(GPIOE_GPIODEN & 0xffff)
	movt r1,#(GPIOE_GPIODEN >> 16)
	mov r0,#0xff		; alla pinnar är digital I/O
	str r0,[r1]

	bx lr


;; Utskrift av ett tecken på serieport
;; r0 innehåller tecken att skriva ut (1 byte)
;; returnerar först när tecken skickats
;; förstör r0, r1 och r2 
printchar:
	mov r1,#(UART0_UARTFR & 0xffff)	; peka på serieportens statusregister
	movt r1,#(UART0_UARTFR >> 16)
loop1:
	ldr r2,[r1]			; hämta statusflaggor
	ands r2,r2,#0x20		; kan ytterligare tecken skickas?
	bne loop1			; nej, försök igen
	mov r1,#(UART0_UARTDR & 0xffff)	; ja, peka på serieportens dataregister
	movt r1,#(UART0_UARTDR >> 16)
	str r0,[r1]			; skicka tecken
	bx lr




