; ==========================================================
; @file      main.s
; @author    Vo Tran Thien Tan - 24TDH1 - DUT
; @brief     Mach den giao thong PIC16F877A + 74HC595 (Assembly)
; @date      22/11/2026
; ==========================================================
PROCESSOR 16F877A
    #include <xc.inc>
    config FOSC = XT, WDTE = OFF, PWRTE = ON, BOREN = OFF, LVP = OFF

    psect udata_bank0,space=1
d1:                 ds 1
d2:                 ds 1
Trai_hang_chuc:     ds 1
Trai_hang_don_vi:   ds 1
Phai_hang_chuc:     ds 1
Phai_hang_don_vi:   ds 1
LedData1:           ds 1
LedData2:           ds 1
ShiftCounter:       ds 1
Count:              ds 1
RunFlag:            ds 1
Dem10ms:            ds 1
Co1s:               ds 1
BtnState:           ds 1
BtnDebounce:        ds 1
BtnPin:             ds 1

    psect udata_shr,space=1
W_Temp:             ds 1
STATUS_Temp:        ds 1

    psect code,delta=2,abs
    ORG 0x0000
    GOTO MAIN

; ==========================================================
; @brief Trinh phuc vu ngat ngoai RB4/RB5 va ngat trong Timer1
; ==========================================================
    ORG 0x0004
ISR:
    MOVWF W_Temp
    SWAPF STATUS, W
    BCF STATUS, 5
    BCF STATUS, 6
    MOVWF STATUS_Temp

Kiem_tra_RB:
    BTFSS INTCON, 0
    GOTO Kiem_tra_Timer1
    MOVF PORTB, W
    BCF INTCON, 0
    BCF INTCON, 3

    MOVF BtnState, W
    BTFSC STATUS, 2
    GOTO Bat_dau_chong_doi_nhan

    XORLW 2
    BTFSC STATUS, 2
    GOTO Bat_dau_chong_doi_tha

    GOTO Kiem_tra_Timer1

Bat_dau_chong_doi_nhan:
    MOVLW 1
    MOVWF BtnState
    MOVLW 2
    MOVWF BtnDebounce
    GOTO Kiem_tra_Timer1

Bat_dau_chong_doi_tha:
    MOVLW 3
    MOVWF BtnState
    MOVLW 2
    MOVWF BtnDebounce

Kiem_tra_Timer1:
    BTFSS PIR1, 0
    GOTO Thoat_ISR
    BCF PIR1, 0

    MOVLW 0xD8
    MOVWF TMR1H
    MOVLW 0xF0
    MOVWF TMR1L

    BTFSS RunFlag, 0
    GOTO Xu_ly_chong_doi_RB

    INCF Dem10ms, F
    MOVLW 100
    SUBWF Dem10ms, W
    BTFSS STATUS, 2
    GOTO Xu_ly_chong_doi_RB

    CLRF Dem10ms
    BSF Co1s, 0

Xu_ly_chong_doi_RB:
    MOVF BtnState, W
    BTFSC STATUS, 2
    GOTO Thoat_ISR

    XORLW 2
    BTFSC STATUS, 2
    GOTO Thoat_ISR

    DECFSZ BtnDebounce, F
    GOTO Thoat_ISR

    MOVF BtnState, W
    XORLW 1
    BTFSC STATUS, 2
    GOTO Chong_doi_nhan_xong

    MOVF BtnState, W
    XORLW 3
    BTFSC STATUS, 2
    GOTO Chong_doi_tha_xong

    GOTO Thoat_ISR

Chong_doi_nhan_xong:
    CLRF BtnPin
    BTFSS PORTB, 4
    BSF BtnPin, 4
    BTFSS PORTB, 5
    BSF BtnPin, 5

    MOVF BtnPin, W
    BTFSC STATUS, 2
    GOTO Huy_nhan_nhieu

    MOVLW 2
    MOVWF BtnState
    GOTO Bat_lai_RBIE

Huy_nhan_nhieu:
    CLRF BtnState
    GOTO Bat_lai_RBIE

Chong_doi_tha_xong:
    BTFSS PORTB, 4
    GOTO Bat_lai_RBIE
    BTFSS PORTB, 5
    GOTO Bat_lai_RBIE

    BTFSC BtnPin, 4
    GOTO Nhan_lenh_RB4
    BTFSC BtnPin, 5
    GOTO Nhan_lenh_RB5
    GOTO Ket_thuc_xu_ly_RB

Nhan_lenh_RB4:
    MOVLW 0x01
    XORWF RunFlag, F
    BTFSS RunFlag, 0
    CLRF Dem10ms
    GOTO Ket_thuc_xu_ly_RB

Nhan_lenh_RB5:
    BCF RunFlag, 0
    CLRF Dem10ms

Ket_thuc_xu_ly_RB:
    CLRF BtnState
    CLRF BtnPin

Bat_lai_RBIE:
    MOVF PORTB, W
    BCF INTCON, 0
    BSF INTCON, 3

Thoat_ISR:
    SWAPF STATUS_Temp, W
    MOVWF STATUS
    SWAPF W_Temp, F
    SWAPF W_Temp, W
    RETFIE

; ==========================================================
; @brief Bang ma LED 7 doan Anode chung (0 - 9)
; ==========================================================
    ORG 0x00A0
MALED:
    ADDWF PCL, F
    RETLW 0xC0
    RETLW 0xF9
    RETLW 0xA4
    RETLW 0xB0
    RETLW 0x99
    RETLW 0x92
    RETLW 0x82
    RETLW 0xF8
    RETLW 0x80
    RETLW 0x90

; ==========================================================
; @brief Khoi tao cac Port I/O, ngat ngoai PORTB va Timer1
; ==========================================================
MAIN:
    BCF STATUS, 6
    BSF STATUS, 5

    MOVLW 0x06
    MOVWF ADCON1
    BCF OPTION_REG, 7
    CLRF TRISA
    MOVLW 00110000B
    MOVWF TRISB
    CLRF TRISC
    MOVLW 0xFF
    MOVWF TRISD
    BSF PIE1, 0

    BCF STATUS, 6
    BCF STATUS, 5

    CLRF PORTA
    CLRF PORTB
    CLRF PORTC
    CLRF RunFlag
    CLRF Dem10ms
    CLRF Co1s
    CLRF BtnState
    CLRF BtnDebounce
    CLRF BtnPin

    BCF PIR1, 0
    MOVLW 0xD8
    MOVWF TMR1H
    MOVLW 0xF0
    MOVWF TMR1L
    MOVLW 0x01
    MOVWF T1CON

    MOVF PORTB, W
    BCF INTCON, 0
    BSF INTCON, 3
    BSF INTCON, 6
    BSF INTCON, 7

; ==========================================================
; @brief KHOI DONG: TRAI DO (12s) & PHAI XANH (10s)
; ==========================================================
Trang_thai_1:
    MOVLW 00100001B
    MOVWF PORTC
    MOVLW 1
    MOVWF Trai_hang_chuc
    MOVLW 2
    MOVWF Trai_hang_don_vi
    MOVLW 1
    MOVWF Phai_hang_chuc
    MOVLW 0
    MOVWF Phai_hang_don_vi
    MOVLW 10
    MOVWF Count
Vong_lap_1:
    CALL Delay_1s
    CALL Giam_Led_Trai
    CALL Giam_Led_Phai
    DECFSZ Count, F
    GOTO Vong_lap_1

; ==========================================================
; @brief TRAI DO (2s) - PHAI VANG (2s)
; ==========================================================
Trang_thai_2:
    MOVLW 00010001B
    MOVWF PORTC
    MOVLW 0
    MOVWF Phai_hang_chuc
    MOVLW 2
    MOVWF Phai_hang_don_vi
    MOVWF Count
Vong_lap_2:
    CALL Delay_1s
    CALL Giam_Led_Trai
    CALL Giam_Led_Phai
    DECFSZ Count, F
    GOTO Vong_lap_2

; ==========================================================
; @brief TRAI XANH (10s) - PHAI DO (12s)
; ==========================================================
Trang_thai_3:
    MOVLW 00001100B
    MOVWF PORTC
    MOVLW 1
    MOVWF Trai_hang_chuc
    MOVLW 0
    MOVWF Trai_hang_don_vi
    MOVLW 1
    MOVWF Phai_hang_chuc
    MOVLW 2
    MOVWF Phai_hang_don_vi
    MOVLW 10
    MOVWF Count
Vong_lap_3:
    CALL Delay_1s
    CALL Giam_Led_Trai
    CALL Giam_Led_Phai
    DECFSZ Count, F
    GOTO Vong_lap_3

; ==========================================================
; @brief TRAI VANG (2s) - PHAI DO (2s)
; ==========================================================
Trang_thai_4:
    MOVLW 00001010B
    MOVWF PORTC
    MOVLW 0
    MOVWF Trai_hang_chuc
    MOVLW 2
    MOVWF Trai_hang_don_vi
    MOVWF Count
Vong_lap_4:
    CALL Delay_1s
    CALL Giam_Led_Trai
    CALL Giam_Led_Phai
    DECFSZ Count, F
    GOTO Vong_lap_4

    GOTO Trang_thai_1

; ==========================================================
; @brief Ham cho 1 giay bang co ngat Timer1 va quet LED
; ==========================================================
Delay_1s:
    BCF Co1s, 0
Cho_1s:
    CALL Quet_Led_Va_Nut
    BTFSS RunFlag, 0
    GOTO Cho_1s
    BTFSS Co1s, 0
    GOTO Cho_1s
    BCF Co1s, 0
    RETURN

; ==========================================================
; @brief Kiem tra nut START/STOP va quet 4 LED 7 doan
; ==========================================================
Quet_Led_Va_Nut:
Kiem_tra_Start:
    BTFSC PORTD, 0
    GOTO Kiem_tra_Stop
    CALL Delay_10ms
    BTFSC PORTD, 0
    GOTO Kiem_tra_Stop
    BTFSS PORTD, 0
    GOTO $-1
    BSF RunFlag, 0

Kiem_tra_Stop:
    BTFSC PORTD, 1
    GOTO Quet_Led
    CALL Delay_10ms
    BTFSC PORTD, 1
    GOTO Quet_Led
    BTFSS PORTD, 1
    GOTO $-1
    BCF RunFlag, 0
    CLRF Dem10ms

Quet_Led:
    CLRF PORTA
    MOVF Trai_hang_chuc, W
    CALL MALED
    MOVWF LedData1
    MOVF Phai_hang_chuc, W
    CALL MALED
    MOVWF LedData2
    CALL Dich_Du_Lieu
    MOVLW 00000101B
    MOVWF PORTA
    CALL Delay_10ms

    CLRF PORTA
    MOVF Trai_hang_don_vi, W
    CALL MALED
    MOVWF LedData1
    MOVF Phai_hang_don_vi, W
    CALL MALED
    MOVWF LedData2
    CALL Dich_Du_Lieu
    MOVLW 00001010B
    MOVWF PORTA
    CALL Delay_10ms

    RETURN

; ==========================================================
; @brief Giam gia tri dem nguoc BCD cum LED ben Trai di 1 don vi
; ==========================================================
Giam_Led_Trai:
    MOVF Trai_hang_don_vi, W
    BTFSS STATUS, 2
    GOTO Giam_Don_Vi_Trai
    MOVLW 9
    MOVWF Trai_hang_don_vi
    DECF Trai_hang_chuc, F
    RETURN
Giam_Don_Vi_Trai:
    DECF Trai_hang_don_vi, F
    RETURN

; ==========================================================
; @brief Giam gia tri dem nguoc BCD cum LED ben Phai di 1 don vi
; ==========================================================
Giam_Led_Phai:
    MOVF Phai_hang_don_vi, W
    BTFSS STATUS, 2
    GOTO Giam_Don_Vi_Phai
    MOVLW 9
    MOVWF Phai_hang_don_vi
    DECF Phai_hang_chuc, F
    RETURN
Giam_Don_Vi_Phai:
    DECF Phai_hang_don_vi, F
    RETURN

; ==========================================================
; @brief Dich noi tiep 8 bit du lieu ra hai IC 74HC595
; ==========================================================
Dich_Du_Lieu:
    MOVLW 8
    MOVWF ShiftCounter
Vong_lap_dich:
    BCF PORTB, 1
    BTFSC LedData1, 7
    BSF PORTB, 1

    BCF PORTB, 3
    BTFSC LedData2, 7
    BSF PORTB, 3

    BSF PORTB, 0
    BCF PORTB, 0

    BCF STATUS, 0
    RLF LedData1, F
    BCF STATUS, 0
    RLF LedData2, F

    DECFSZ ShiftCounter, F
    GOTO Vong_lap_dich

    BSF PORTB, 2
    BCF PORTB, 2
    RETURN

; ==========================================================
; @brief Tao thoi gian tre khoang 10ms (thach anh 4MHz)
; ==========================================================
Delay_10ms:
    MOVLW 6
    MOVWF d2
    CLRF d1
Vong_lap_10ms:
    DECFSZ d1, F
    GOTO Vong_lap_10ms
    DECFSZ d2, F
    GOTO Vong_lap_10ms
    RETURN

    END