; ==========================================================
; @file      main.s
; @author    Vo Tran Thien Tan - 24TDH1 - DUT 
; @brief     Mach den giao thong PIC16F877A + 74HC595 (Ngat Timer0)
; @date      09/12/2026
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
Loop1Sec:           ds 1
Count:              ds 1
RunFlag:            ds 1  
; Bit 0: Run/Stop | Bit 1: Nhay Vang Trai | Bit 2: Nhay Vang Phai

    psect udata_shr,space=1
W_Temp:             ds 1
STATUS_Temp:        ds 1

    psect code,delta=2,abs
    ORG 0x0000
    GOTO MAIN

; ==========================================================
; @brief NGAT TRONG TIMER0 (10ms)
; @brief Dem chuan 1.00s (100 nhip) va nhay den Vang 2Hz (25 nhip)
; ==========================================================
    ORG 0x0004
ISR:
    MOVWF W_Temp          
    MOVF STATUS, W         
    BCF STATUS, 5         
    BCF STATUS, 6
    MOVWF STATUS_Temp      

Kiem_tra_Timer0:
    BTFSS INTCON, 2        
    GOTO Thoat_ISR

    BCF INTCON, 2           
    MOVLW 100
    MOVWF TMR0            

    BTFSS RunFlag, 0     
    GOTO Thoat_ISR

    MOVF Loop1Sec, W      
    BTFSC STATUS, 2
    GOTO Thoat_ISR

    DECF Loop1Sec, F      

  
    MOVLW 75
    SUBWF Loop1Sec, W
    BTFSC STATUS, 2
    GOTO Dao_Den_Vang

    MOVLW 50
    SUBWF Loop1Sec, W
    BTFSC STATUS, 2
    GOTO Dao_Den_Vang

    MOVLW 25
    SUBWF Loop1Sec, W
    BTFSC STATUS, 2
    GOTO Dao_Den_Vang	

    MOVF Loop1Sec, W
    BTFSS STATUS, 2
    GOTO Thoat_ISR

Dao_Den_Vang:
    BTFSC RunFlag, 1        
    GOTO Nhay_Vang_Trai
    BTFSC RunFlag, 2     

    GOTO Nhay_Vang_Phai
    GOTO Thoat_ISR

Nhay_Vang_Trai:
    BTFSC PORTC, 1          
    GOTO Tat_Vang_Trai
    BSF PORTC, 1           
    GOTO Thoat_ISR
Tat_Vang_Trai:
    BCF PORTC, 1
    GOTO Thoat_ISR

Nhay_Vang_Phai:
    BTFSC PORTC, 4        
    GOTO Tat_Vang_Phai
    BSF PORTC, 4           
    GOTO Thoat_ISR
Tat_Vang_Phai:
    BCF PORTC, 4

Thoat_ISR:
    MOVF STATUS_Temp, W     ; Khoi phuc thanh ghi STATUS
    MOVWF STATUS
    MOVF W_Temp, W          ; Khoi phuc thanh ghi W
    BCF STATUS, 2           ; Giu nguyen bit Z ban dau
    BTFSC STATUS_Temp, 2
    BSF STATUS, 2
    RETFIE

; ==========================================================
; @brief Bang ma LED 7 doan Anode chung (0 - 9)
; ==========================================================
    ORG 0x0060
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

MAIN:
    BCF STATUS, 6
    BSF STATUS, 5

    MOVLW 0x06
MOVWF ADCON1           
    MOVLW 00000101B      
    MOVWF OPTION_REG

    CLRF TRISA             
    CLRF TRISB              
    CLRF TRISC            
    MOVWF TRISD            
   
    BCF STATUS, 6
    BCF STATUS, 5

    CLRF PORTA
    CLRF PORTB
    CLRF PORTC
    CLRF RunFlag           

    MOVLW 100
    MOVWF TMR0            
    MOVLW 10100000B         
    MOVWF INTCON
    
; ==========================================
; @brief PHA 1: TRAI DO (12s) & PHAI XANH (10s)
; ==========================================
Trang_thai_1:
    BCF RunFlag, 1
    BCF RunFlag, 2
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

; ==========================================
; @brief PHA 2: TRAI DO (2s) - PHAI VANG NHAY (2s)
; ==========================================
Trang_thai_2:
    BCF RunFlag, 1
    BSF RunFlag, 2         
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

; ==========================================
; @brief PHA 3: TRAI XANH (10s) - PHAI DO (12s)
; ==========================================
Trang_thai_3:
    BCF RunFlag, 1
    BCF RunFlag, 2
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

; ==========================================
; @brief PHA 4: TRAI VANG NHAY (2s) - PHAI DO (2s)
; ==========================================
Trang_thai_4:
    BSF RunFlag, 1          ; Bat co nhay Vang Trai (RC1)
    BCF RunFlag, 2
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

; ==========================================
; @brief HAM CHO 1 GIAY (CHO ISR TRU LOOP1SEC VE 0)
; ==========================================
Delay_1s:
    MOVLW 100               ; Nap 100 nhip x 10ms = 1.00s cho ISR dem lui
    MOVWF Loop1Sec
Cho_1s:
    CALL Quet_Led_Va_Nut    ; Quet LED + kiem tra nut bang CALL Delay_10ms
    MOVF Loop1Sec, W        ; Kiem tra Loop1Sec da ve 0 chua
    BTFSS STATUS, 2
    GOTO Cho_1s
    RETURN

; ==========================================================
; @brief Chong doi nut nhan START/STOP va quet 4 LED 7 doan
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

; ===============================================================
; @brief Giam gia tri dem nguoc BCD cum LED ben Trai di 1 don vi
; ===============================================================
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

; ==============================================================
; @brief Giam gia tri dem nguoc BCD cum LED ben Phai di 1 don vi
; ==============================================================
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

; ==============================================================
; @brief Dich noi tiep 8 bit du lieu ra hai IC 74HC595
; ==============================================================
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

; ====================================================
; @brief Tao thoi gian tre khoang 10ms (thach anh 4MHz)
; ====================================================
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
