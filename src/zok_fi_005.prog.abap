*&---------------------------------------------------------------------*
*& Include          ZOK_FI_005
*&---------------------------------------------------------------------*

MODULE user_command_0100 INPUT.
  IF zok_iceft-comp_code1 <> gv_old_comp1.
    zok_iceft-snd_cc = zok_iceft-comp_code1.
    zokfin_efth-comp_code1 = zok_iceft-comp_code1.
    zokfin_fxspot-bukrs    = zok_iceft-comp_code1.
    gv_old_comp1 = zok_iceft-comp_code1.
  ENDIF.

  CASE sy-ucomm.
    WHEN '&F03' OR '&BACK'.
      SET SCREEN 0.

    WHEN '&ISLEM'.
      IF gv_listbox <> gv_old_listbox.
        CLEAR: zok_iceft, zokfin_efth, zokfin_fxspot.
        gv_old_listbox = gv_listbox.
      ENDIF.

      CASE gv_listbox.
        WHEN '1'. gv_subscreenhold = '0102'.
        WHEN '2'. gv_subscreenhold = '0103'.
        WHEN '3'. gv_subscreenhold = '0104'.
        WHEN '4'. gv_subscreenhold = '0105'.
        WHEN '5'. gv_subscreenhold = '0106'.
      ENDCASE.

    WHEN '&KAYDET'.
      DATA: lo_talimat TYPE REF TO lcl_talimat_yonetimi.
      CREATE OBJECT lo_talimat.

      CASE gv_listbox.
        WHEN '1' OR '2'. lo_talimat->save_int_comp( ).
        WHEN '3' OR '4'. lo_talimat->save_efth( ).
        WHEN '5'.        lo_talimat->save_fxspot( ).
      ENDCASE.

    WHEN '&TALIMAT'.
      DATA: lo_rapor TYPE REF TO lcl_talimat_yonetimi.
      CREATE OBJECT lo_rapor.
      lo_rapor->show_alv( ).

    WHEN '&HIZLIGIR'.
      gv_pop_l_bukrs = zok_iceft-comp_code1.
      gv_pop_l_tarih = sy-datum.
      gv_pop_l_bankc = zok_iceft-snd_bank.

      CLEAR: gv_pop_r_bukrs, gv_pop_r_bankc, gv_pop_r_waers.
      gv_pop_r_tarih = sy-datum.

      DATA: lo_baslangic TYPE REF TO lcl_hizli_giris.
      CREATE OBJECT lo_baslangic.
      lo_baslangic->get_data( ).

      CALL SCREEN 0101 STARTING AT 5 5 ENDING AT 150 40.
  ENDCASE.
ENDMODULE.

MODULE user_command_0101 INPUT.
  DATA: lv_ucomm TYPE sy-ucomm.
  lv_ucomm = ok_code.
  CLEAR ok_code.

  CASE lv_ucomm.
    WHEN '&KAPAT' OR 'CANC' OR 'EXIT' OR 'BACK'.
      LEAVE TO SCREEN 0.

    WHEN '&LIST'.
      CREATE OBJECT lo_hizli.
      lo_hizli->get_data( ).
      lo_hizli->display_alv( ).

    WHEN '&AKTAR'.
      DATA: lo_aktar TYPE REF TO lcl_hizli_giris.
      CREATE OBJECT lo_aktar.
      lo_aktar->transfer_data( ).
  ENDCASE.
ENDMODULE.

MODULE user_command_0106 INPUT.
  ok_code = sy-ucomm.
  CASE ok_code.
    WHEN '&CHANGE_KUR'.
      CLEAR: zokfin_fxspot-kurdeger, zokfin_fxspot-uptutar, zokfin_fxspot-rcv_wrbtr.

      IF zokfin_fxspot-sndwaers IS NOT INITIAL AND zokfin_fxspot-rcv_waers IS NOT INITIAL AND zokfin_fxspot-kurtipi IS NOT INITIAL.
        IF zokfin_fxspot-sndwaers = zokfin_fxspot-rcv_waers.
          zokfin_fxspot-kurdeger = '1'.
        ELSE.
          DATA: lv_rate TYPE exchange_rate, lv_date TYPE sy-datum.
          IF zokfin_fxspot-gecertarih IS INITIAL. lv_date = sy-datum. ELSE. lv_date = zokfin_fxspot-gecertarih. ENDIF.

          CALL FUNCTION 'CONVERT_TO_LOCAL_CURRENCY'
            EXPORTING
              date             = lv_date
              foreign_amount   = 1
              foreign_currency = zokfin_fxspot-sndwaers
              local_currency   = zokfin_fxspot-rcv_waers
              type_of_rate     = zokfin_fxspot-kurtipi
            IMPORTING
              exchange_rate    = lv_rate
            EXCEPTIONS
              OTHERS           = 6.

          IF sy-subrc = 0.
            zokfin_fxspot-kurdeger = lv_rate.
          ENDIF.
        ENDIF.
      ENDIF.
  ENDCASE.
  CLEAR ok_code.
ENDMODULE.

*&---------------------------------------------------------------------*
*& ANA VERİ DOLDURMA
*&---------------------------------------------------------------------*
MODULE derive_screen_data INPUT.
  IF gv_listbox = '1' OR gv_listbox = '2'.
    IF zok_iceft-amount IS NOT INITIAL. zok_iceft-rcv_amount = zok_iceft-amount. ENDIF.
    IF zok_iceft-snd_cc IS NOT INITIAL.
      SELECT SINGLE sirketadi FROM zok_fint_001 INTO zok_iceft-snd_name1 WHERE sirketkodu = zok_iceft-snd_cc.
    ENDIF.
    IF zok_iceft-rcv_cc IS NOT INITIAL.
      SELECT SINGLE sirketadi FROM zok_fint_001 INTO zok_iceft-rcv_name1 WHERE sirketkodu = zok_iceft-rcv_cc.
    ENDIF.
  ENDIF.

  IF gv_listbox = '3' OR gv_listbox = '4'.
    IF zokfin_efth-amount IS NOT INITIAL. zokfin_efth-rcv_amount = zokfin_efth-amount. ENDIF.
    IF zokfin_efth-snd_pb IS NOT INITIAL. zokfin_efth-rcv_pb = zokfin_efth-snd_pb. ENDIF.
  ENDIF.

  IF gv_listbox = '2'.
    IF zok_iceft-snd_bank IS NOT INITIAL. zok_iceft-rcv_bank = zok_iceft-snd_bank. ENDIF.
  ENDIF.

  IF gv_listbox = '4'.
    IF zokfin_efth-snd_bank IS NOT INITIAL. zokfin_efth-rcv_bank = zokfin_efth-snd_bank. ENDIF.
  ENDIF.

*  IF gv_listbox = '5'.
*    DATA: lv_gercek_kur TYPE p DECIMALS 5.
*    IF zokfin_fxspot-sndwrbtr IS NOT INITIAL AND zokfin_fxspot-kurdeger IS NOT INITIAL.
*      IF zokfin_fxspot-kurdeger < 0.
*        lv_gercek_kur = zokfin_fxspot-kurdeger * -1.
*        zokfin_fxspot-uptutar = zokfin_fxspot-sndwrbtr / lv_gercek_kur.
*      ELSE.
*        zokfin_fxspot-uptutar = zokfin_fxspot-sndwrbtr * zokfin_fxspot-kurdeger.
*      ENDIF.
*      zokfin_fxspot-rcv_wrbtr = zokfin_fxspot-uptutar.
*    ELSE.
*      CLEAR: zokfin_fxspot-uptutar, zokfin_fxspot-rcv_wrbtr.
*    ENDIF.
*  ENDIF.

   IF gv_listbox = '5'.
        DATA: lv_gercek_kur TYPE p DECIMALS 5,
              lv_fxdate       TYPE sy-datum,
              lv_uptutar    TYPE p DECIMALS 2.
        IF zokfin_fxspot-sndwrbtr IS NOT INITIAL AND zokfin_fxspot-kurdeger IS NOT INITIAL.
          IF zokfin_fxspot-kurdeger < 0.
            lv_gercek_kur = zokfin_fxspot-kurdeger * -1.
            zokfin_fxspot-rcv_wrbtr = zokfin_fxspot-sndwrbtr / lv_gercek_kur.
          ELSE.
            zokfin_fxspot-rcv_wrbtr = zokfin_fxspot-sndwrbtr * zokfin_fxspot-kurdeger.
          ENDIF.
          IF zokfin_fxspot-gecertarih IS INITIAL.
            lv_fxdate = sy-datum.
          ELSE.
            lv_fxdate = zokfin_fxspot-gecertarih.
          ENDIF.
          CALL FUNCTION 'CONVERT_TO_LOCAL_CURRENCY'
            EXPORTING
              date             = lv_fxdate
              foreign_amount   = zokfin_fxspot-sndwrbtr
              foreign_currency = zokfin_fxspot-sndwaers
              local_currency   = 'TRY'
              type_of_rate     = zokfin_fxspot-kurtipi
            IMPORTING
              local_amount     = lv_uptutar
            EXCEPTIONS
              OTHERS           = 6.
          IF sy-subrc = 0.
            zokfin_fxspot-uptutar = lv_uptutar.
          ENDIF.
        ELSE.
          CLEAR: zokfin_fxspot-uptutar, zokfin_fxspot-rcv_wrbtr.
        ENDIF.
      ENDIF.
ENDMODULE.

*&---------------------------------------------------------------------*
*& ORTAK FORM: Banka Arama Yardımı (F4)
*&---------------------------------------------------------------------*
FORM fetch_bank_f4 USING iv_bukrs TYPE bukrs
                         iv_dynprofield TYPE help_info-dynprofld.
  CLEAR gt_bank_f4.
  IF iv_bukrs IS NOT INITIAL.
    SELECT DISTINCT t1~bankc, t1~bankt
      FROM zeho_t001 AS t1
      INNER JOIN zeho_t002 AS t2 ON t1~bankc = t2~bankc
      INTO TABLE @gt_bank_f4
      WHERE t2~bukrs = @iv_bukrs.
  ELSE.
    SELECT bankc, bankt FROM zeho_t001 INTO TABLE @gt_bank_f4.
  ENDIF.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING retfield    = 'BANKC'
              dynpprog    = sy-repid
              dynpnr      = sy-dynnr
              dynprofield = iv_dynprofield
              value_org   = 'S'
    TABLES    value_tab   = gt_bank_f4
    EXCEPTIONS OTHERS     = 1.
ENDFORM.

MODULE f4_banka_sol INPUT.
  PERFORM fetch_bank_f4 USING gv_pop_l_bukrs 'GV_POP_L_BANKC'.
ENDMODULE.

MODULE f4_banka_sag INPUT.
  PERFORM fetch_bank_f4 USING gv_pop_r_bukrs 'GV_POP_R_BANKC'.
ENDMODULE.

MODULE f4_waers_sag INPUT.
  CLEAR gt_waers_f4.
  DATA: lt_dynp TYPE TABLE OF dynpread, ls_dynp TYPE dynpread.

  ls_dynp-fieldname = 'GV_POP_R_BUKRS'. APPEND ls_dynp TO lt_dynp.
  ls_dynp-fieldname = 'GV_POP_R_BANKC'. APPEND ls_dynp TO lt_dynp.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING dyname = sy-repid dynumb = sy-dynnr
    TABLES dynpfields = lt_dynp EXCEPTIONS OTHERS = 1.

  READ TABLE lt_dynp INTO ls_dynp WITH KEY fieldname = 'GV_POP_R_BUKRS'.
  IF sy-subrc = 0. gv_pop_r_bukrs = ls_dynp-fieldvalue.
  ENDIF.

  READ TABLE lt_dynp INTO ls_dynp WITH KEY fieldname = 'GV_POP_R_BANKC'.
  IF sy-subrc = 0. gv_pop_r_bankc = ls_dynp-fieldvalue.
  ENDIF.

  TRANSLATE gv_pop_r_bukrs TO UPPER CASE.
  TRANSLATE gv_pop_r_bankc TO UPPER CASE.

  IF gv_pop_r_bukrs IS NOT INITIAL AND gv_pop_r_bankc IS NOT INITIAL.
    SELECT t1~bankc, t1~bankt, t2~waers
      FROM zeho_t002 AS t2
      INNER JOIN zeho_t001 AS t1 ON t1~bankc = t2~bankc
      INTO TABLE @gt_waers_f4 WHERE t2~bukrs = @gv_pop_r_bukrs AND t2~bankc = @gv_pop_r_bankc.
  ELSEIF gv_pop_r_bukrs IS NOT INITIAL.
    SELECT t1~bankc, t1~bankt, t2~waers FROM zeho_t002 AS t2
      INNER JOIN zeho_t001 AS t1 ON t1~bankc = t2~bankc
      INTO TABLE @gt_waers_f4
      WHERE t2~bukrs = @gv_pop_r_bukrs.
  ELSE.
    SELECT t1~bankc, t1~bankt, t2~waers FROM zeho_t002 AS t2
      INNER JOIN zeho_t001 AS t1 ON t1~bankc = t2~bankc
      INTO TABLE @gt_waers_f4.
  ENDIF.

  SORT gt_waers_f4 BY bankc waers.
  DELETE ADJACENT DUPLICATES FROM gt_waers_f4 COMPARING bankc waers. " bitişik kopyaları sil

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'

    EXPORTING retfield = 'WAERS' dynpprog = sy-repid dynpnr = sy-dynnr dynprofield = 'GV_POP_R_WAERS' value_org = 'S'
    TABLES value_tab = gt_waers_f4
    EXCEPTIONS OTHERS = 1.
ENDMODULE.
