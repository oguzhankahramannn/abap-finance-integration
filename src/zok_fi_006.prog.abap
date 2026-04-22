*&---------------------------------------------------------------------*
*& Include          ZOK_FI_006
*&---------------------------------------------------------------------*

CLASS lcl_alv_events DEFINITION.
  PUBLIC SECTION.
    METHODS: on_link_click FOR EVENT link_click OF cl_salv_events_table
             IMPORTING row column.
ENDCLASS.

 CLASS lcl_alv_events IMPLEMENTATION.

   METHOD on_link_click.
    DATA: lv_fm_name            TYPE rs38l_fnam,
          lv_numara             TYPE char10,
          ls_fxspot             TYPE zokfin_fxspot,
          ls_iceft              TYPE zok_iceft,
          ls_efth               TYPE zokfin_efth,
          ls_spell              TYPE spell,
          lv_tutar              TYPE p DECIMALS 2,
          lv_pb                 TYPE waers,
          lv_islem_adi          TYPE char20,
          lv_tutar_yazi         TYPE char255,
          ls_output_options     TYPE ssfcompop,
          ls_control_parameters TYPE ssfctrlop.

    IF column = 'PDF_G_ICON'.
      CASE gv_listbox.
        WHEN '1' OR '3'.
          READ TABLE gt_alv_eft INTO gs_alv_eft INDEX row.
          lv_numara = gs_alv_eft-numara.
          IF gv_listbox = '1'.
            SELECT SINGLE * FROM zok_iceft INTO ls_iceft WHERE recon_id = lv_numara.
            lv_tutar = ls_iceft-amount.
            lv_pb    = ls_iceft-snd_pb.
            lv_islem_adi = 'Int Comp EFT'.
          ELSE.
            SELECT SINGLE * FROM zokfin_efth INTO ls_efth WHERE recon_id = lv_numara.
            lv_tutar = ls_efth-amount.
            lv_pb    = ls_efth-snd_pb.
            lv_islem_adi = 'EFT'.
          ENDIF.

        WHEN '2' OR '4'.
          READ TABLE gt_alv_havale INTO gs_alv_havale INDEX row.
          lv_numara = gs_alv_havale-numara.
          IF gv_listbox = '2'.
            SELECT SINGLE * FROM zok_iceft INTO ls_iceft WHERE recon_id = lv_numara.
            lv_tutar = ls_iceft-amount.
            lv_pb    = ls_iceft-snd_pb.
            lv_islem_adi = 'Int Comp Havale'.
          ELSE.
            SELECT SINGLE * FROM zokfin_efth INTO ls_efth WHERE recon_id = lv_numara.
            lv_tutar = ls_efth-amount.
            lv_pb    = ls_efth-snd_pb.
            lv_islem_adi = 'Havale'.
          ENDIF.

        WHEN '5'.
          READ TABLE gt_alv_fx INTO gs_alv_fx INDEX row.
          lv_numara = gs_alv_fx-numara.
          SELECT SINGLE * FROM zokfin_fxspot INTO ls_fxspot WHERE talimatno = lv_numara.
          lv_tutar = ls_fxspot-uptutar.
          lv_pb    = ls_fxspot-rcv_waers.
          lv_islem_adi = 'FX Spot'.
      ENDCASE.

      CALL FUNCTION 'SPELL_AMOUNT'
        EXPORTING
          amount   = lv_tutar
          currency = lv_pb
          language = sy-langu
        IMPORTING
          in_words = ls_spell
        EXCEPTIONS
          OTHERS   = 1.

      lv_tutar_yazi = ls_spell-word.

      CLEAR ls_output_options.
      ls_output_options-tddest = 'LP01'.

      CLEAR ls_control_parameters.
      ls_control_parameters-no_dialog = 'X'.
      ls_control_parameters-preview   = 'X'. "önce önizleme

      IF gv_listbox = '5'.
        CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
          EXPORTING
            formname = 'ZOK_SF_FXSPOT'
          IMPORTING
            fm_name  = lv_fm_name
          EXCEPTIONS
            OTHERS   = 1.

        IF sy-subrc = 0.
          CALL FUNCTION lv_fm_name
            EXPORTING
              control_parameters = ls_control_parameters
              output_options     = ls_output_options
              user_settings      = ' '
              is_fxspot          = ls_fxspot
              iv_tutar_yazi      = lv_tutar_yazi
            EXCEPTIONS
              OTHERS             = 1.
        ENDIF.
      ELSE.
        CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
          EXPORTING
            formname = 'ZOK_SF_EFTHAVALE'
          IMPORTING
            fm_name  = lv_fm_name
          EXCEPTIONS
            OTHERS   = 1.

        IF sy-subrc = 0.
          CALL FUNCTION lv_fm_name
            EXPORTING
              control_parameters = ls_control_parameters
              output_options     = ls_output_options
              user_settings      = ' '
              is_iceft           = ls_iceft
              is_efth            = ls_efth
              iv_tutar_yazi      = lv_tutar_yazi
              iv_islem_adi       = lv_islem_adi
            EXCEPTIONS
              OTHERS             = 1.
        ENDIF.
      ENDIF.

    ELSEIF column = 'PDF_Y_ICON'.

      DATA: lo_gos_manager TYPE REF TO cl_gos_manager,
            ls_borident    TYPE borident,
            lv_talimat_no  TYPE char10.

      CONSTANTS: lc_objtype TYPE borident-objtype VALUE 'ZOK_FIN'.

      CASE gv_listbox.
        WHEN '1' OR '3'.
          READ TABLE gt_alv_eft INTO gs_alv_eft INDEX row.
          lv_talimat_no = gs_alv_eft-numara.

        WHEN '2' OR '4'.
          READ TABLE gt_alv_havale INTO gs_alv_havale INDEX row.
          lv_talimat_no = gs_alv_havale-numara.

        WHEN '5'.
          READ TABLE gt_alv_fx INTO gs_alv_fx INDEX row.
          lv_talimat_no = gs_alv_fx-numara.
      ENDCASE.

      CHECK lv_talimat_no IS NOT INITIAL.

      ls_borident-objtype = lc_objtype.
      ls_borident-objkey  = lv_talimat_no.

      CLEAR lo_gos_manager.
      CREATE OBJECT lo_gos_manager
        EXPORTING
          is_object    = ls_borident
          ip_no_commit = ''
        EXCEPTIONS
          OTHERS       = 1.

      IF sy-subrc = 0.
        CALL METHOD lo_gos_manager->start_service_direct
          EXPORTING
            ip_service       = 'VIEW_ATTA'
            is_object        = ls_borident
            ip_no_check      = 'X'
          EXCEPTIONS
            no_object        = 1
            object_invalid   = 2
            execution_failed = 3
            OTHERS           = 4.

        IF sy-subrc <> 0.
          MESSAGE text-009 TYPE 'S' DISPLAY LIKE 'E'.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_talimat_yonetimi DEFINITION.
  PUBLIC SECTION.
    METHODS: save_int_comp,
             save_efth,
             save_fxspot,
             show_alv,
             print_eft_havale IMPORTING iv_listbox TYPE char20,
             send_email IMPORTING iv_islem_turu TYPE string
                                  iv_talimat_no TYPE string,
             confirm_and_send IMPORTING iv_islem_turu TYPE string
                                        iv_talimat_no TYPE string.
ENDCLASS.

CLASS lcl_talimat_yonetimi IMPLEMENTATION.

  METHOD save_int_comp.
    " Sadece Int Comp EFT veya Int Comp Havale seçiliyse çalışsın
    CHECK gv_listbox = '1' OR gv_listbox = '2'.
    " veri kontrol
    IF zok_iceft-comp_code1 IS INITIAL.
      MESSAGE text-004 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    IF zok_iceft-amount <= 0.
      MESSAGE text-010 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    " eksik kısımları doldurma
    " İşlem Türünü tabloya metin olarak yazalım (alvde göstermej içşn)
    IF gv_listbox = '1'.
      zok_iceft-trans_type = 'Int Comp EFT'.
    ELSEIF gv_listbox = '2'.
      zok_iceft-trans_type = 'Int Comp Havale'.
    ENDIF.
    " Kayıt saati
    zok_iceft-time = sy-uzeit.
    " snro ile otomatik id
    DATA: lv_number TYPE char10. " Numaratörden dönecek değeri tutacak değişken

    CALL FUNCTION 'NUMBER_GET_NEXT'
      EXPORTING
        nr_range_nr             = '01'
        object                  = 'ZOKFIN_ALL' "
      IMPORTING
        number                  = lv_number
      EXCEPTIONS
        interval_not_found      = 1
        number_range_not_intern = 2
        object_not_found        = 3
        quantity_is_0           = 4
        quantity_is_not_1       = 5
        interval_overflow       = 6
        buffer_overflow         = 7
        OTHERS                  = 8.

    IF sy-subrc = 0.
     " snro başarılıysa, key alanına basıyoruz.
      zok_iceft-recon_id = lv_number.
    ELSE.
      " Eğer SNRO'da bir hata varsa sistem durur
      MESSAGE text-005 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    " tabloya kayıt
    INSERT zok_iceft FROM zok_iceft.

    IF sy-subrc = 0.
      MESSAGE TEXT-002 TYPE 'S'.

      DATA: lv_talimat_str TYPE string, lv_islem_adi TYPE string.
      lv_talimat_str = zok_iceft-recon_id.
      IF gv_listbox = '1'. lv_islem_adi = 'Int Comp EFT'.
      ELSE. lv_islem_adi = 'Int Comp Havale'. ENDIF.

      me->confirm_and_send( iv_islem_turu = lv_islem_adi iv_talimat_no = lv_talimat_str ).

      " Kayıttan sonra ekrandaki tutarı sıfırlayalım ki üst üste kaydetmesin
      CLEAR: zok_iceft-amount, zok_iceft-rcv_amount.
    ELSE.
      MESSAGE TEXT-001 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

  ENDMETHOD.

METHOD save_efth.
    " Sadece EFT veya Havale seçiliyse çalışsın
    CHECK gv_listbox = '3' OR gv_listbox = '4'.
    " veri kontrol
    IF zok_iceft-comp_code1 IS INITIAL.
      MESSAGE text-004 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.

    " eksik kısımları doldurma
    " İşlem Türünü tabloya metin olarak yazalım (alvde göstermej içşn)
    IF gv_listbox = '3'.
      zokfin_efth-trans_type = 'EFT'.
    ELSEIF gv_listbox = '4'.
      zokfin_efth-trans_type = 'Havale'.
    ENDIF.

    " Kayıt saati
    zokfin_efth-time = sy-uzeit.
    zokfin_efth-comp_code1 = zok_iceft-comp_code1.
    zokfin_efth-doc_date   = zok_iceft-doc_date.

    " sno ile otomatik id
    DATA: lv_number TYPE char10. " Numaratörden dönecek değeri tutacak değişken

    CALL FUNCTION 'NUMBER_GET_NEXT'
      EXPORTING
        nr_range_nr             = '01'         " snro aralık numarası
          object                  = 'ZOKFIN_ALL'
      IMPORTING
        number                  = lv_number
      EXCEPTIONS
        interval_not_found      = 1
        number_range_not_intern = 2
        object_not_found        = 3
        quantity_is_0           = 4
        quantity_is_not_1       = 5
        interval_overflow       = 6
        buffer_overflow         = 7
        OTHERS                  = 8.

    IF sy-subrc = 0.
      " snro başarılıysa, key alanına basıyoruz.
      zokfin_efth-recon_id = lv_number.
    ELSE.
      " snro da hata varsa sistema durur.
      MESSAGE text-005 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.

    " tabloya kayıt
    INSERT zokfin_efth FROM zokfin_efth.

    IF sy-subrc = 0.
      MESSAGE text-002 TYPE 'S'.

      DATA: lv_talimat_str TYPE string, lv_islem_adi TYPE string.
      lv_talimat_str = zokfin_efth-recon_id.
      IF gv_listbox = '3'. lv_islem_adi = 'EFT'. ELSE. lv_islem_adi = 'Havale'. ENDIF.

      me->confirm_and_send( iv_islem_turu = lv_islem_adi iv_talimat_no = lv_talimat_str ).

      " Kayıttan sonra ekrandaki tutarı sıfırlayalım ki üst üste kaydetmesin
      CLEAR: zokfin_efth-amount, zokfin_efth-rcv_amount.
    ELSE.
      MESSAGE text-005 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

  ENDMETHOD.

  METHOD save_fxspot.

    " sadece FX Spot seçiliyse çalışsın
     CHECK gv_listbox = '5'.

    "eksik ve ana ekran kısımlarını doldurma.
    " Ana ekrandaki şirket kodunu ve tarihi FX Spot tablomuza (BUKRS alanına) kopyalıyoruz
     zokfin_fxspot-bukrs     = zok_iceft-comp_code1.
  "  zokfin_fxspot-tlm_tarih = sy-datum. " 20260202 formatta getiriyordu burası
     zokfin_fxspot-tlm_tarih = zok_iceft-doc_date.
     zokfin_fxspot-islemtur  = 'FX Spot'.

    " veri kontrolu
     IF zokfin_fxspot-bukrs IS INITIAL.
       MESSAGE text-004 TYPE 'S' DISPLAY LIKE 'E'.
       EXIT.
     ENDIF.
     " Kur değeri ve tutar kontrolü (tablomuzdaki alan adlarına göer)
     IF zokfin_fxspot-sndwrbtr <= 0 OR zokfin_fxspot-kurdeger <= 0.
       MESSAGE text-006 TYPE 'S' DISPLAY LIKE 'E'.
       EXIT.
     ENDIF.

    " snro ile otomatik id uretimi.
     DATA: lv_number TYPE char10.

     CALL FUNCTION 'NUMBER_GET_NEXT'
       EXPORTING
         nr_range_nr             = '01'
         object                  = 'ZOKFIN_ALL'
       IMPORTING
         number                  = lv_number
       EXCEPTIONS
         OTHERS                  = 8.

     IF sy-subrc = 0.
      " FX Spot tablosunun primary key'i olan TALIMATNO alanına atıyoruz
      zokfin_fxspot-talimatno = lv_number.
    ELSE.
      MESSAGE text-005 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.

    " tabloya kaydetme.
    INSERT zokfin_fxspot FROM zokfin_fxspot.

    IF sy-subrc = 0.
      MESSAGE text-007 TYPE 'S'.

      DATA: lv_talimat_str TYPE string.
      lv_talimat_str = zokfin_fxspot-talimatno.

      me->confirm_and_send( iv_islem_turu = 'FX Spot' iv_talimat_no = lv_talimat_str ).

      " Kayıt sonrası ekrandaki tutarları temizle
      CLEAR: zokfin_fxspot-sndwrbtr, zokfin_fxspot-uptutar.
    ELSE.
      MESSAGE text-005 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

  ENDMETHOD.

  METHOD show_alv.
    DATA: lo_alv     TYPE REF TO cl_salv_table,
          lo_columns TYPE REF TO cl_salv_columns_table,
          lo_column  TYPE REF TO cl_salv_column_table.

    CLEAR: gt_alv_eft, gt_alv_havale, gt_alv_fx.

    FIELD-SYMBOLS: <ft_alv_table> TYPE ANY TABLE.

    CASE gv_listbox.
      WHEN '1'.
        SELECT recon_id AS numara, comp_code1, time,doc_date, trans_type,
               snd_cc, snd_name1, snd_bank, amount, snd_iban, snd_pb,
               rcv_cc, rcv_name1, rcv_bank,rcv_amount, rcv_iban, rcv_pb
          FROM zok_iceft
          INTO CORRESPONDING FIELDS OF TABLE @gt_alv_eft
          WHERE trans_type = 'Int Comp EFT'.
       "   and comp_code1 = @zok_iceft-comp_code1.
       "   AND doc_date   = @zok_iceft-doc_date.
        "  AND snd_bank   = @zok_iceft-snd_bank.

      WHEN '3'.
        SELECT recon_id AS numara, comp_code1, time,doc_date, trans_type,
               snd_bank, amount, snd_iban, snd_pb,
               rcv_bank,rcv_amount, rcv_iban, rcv_pb
          FROM zokfin_efth
          INTO CORRESPONDING FIELDS OF TABLE @gt_alv_eft
          WHERE trans_type = 'EFT'.
       "   AND comp_code1 = @zokfin_efth-comp_code1.
         " AND doc_date   = @zokfin_efth-doc_date.
         " AND snd_bank   = @zokfin_efth-snd_bank.

      WHEN '2'.
        SELECT recon_id AS numara, comp_code1, time,doc_date, trans_type,
               snd_cc, snd_name1, snd_bank, amount, snd_iban, snd_pb,
               rcv_cc, rcv_name1, rcv_bank,rcv_amount, rcv_iban, rcv_pb
          FROM zok_iceft
          INTO CORRESPONDING FIELDS OF TABLE @gt_alv_havale
          WHERE trans_type = 'Int Comp Havale'.
      "    AND comp_code1 = @zok_iceft-comp_code1.
     "     AND doc_date   = @zok_iceft-doc_date.
        "  AND snd_bank   = @zok_iceft-snd_bank.

      WHEN '4'.
        SELECT recon_id AS numara, comp_code1, time,doc_date, trans_type,
               snd_bank, amount, snd_iban, snd_pb,
               rcv_bank,rcv_amount, rcv_iban, rcv_pb
          FROM zokfin_efth
          INTO CORRESPONDING FIELDS OF TABLE @gt_alv_havale
         WHERE trans_type = 'Havale'." AND comp_code1 = @zokfin_efth-comp_code1.
      "    AND doc_date   = @zokfin_efth-doc_date.
         " AND snd_bank   = @zokfin_efth-snd_bank.

      WHEN '5'.
        SELECT talimatno AS numara, bukrs, tlm_tarih, islemtur, banka,
               sndiban, sndaccno, sndwrbtr, uptutar, sndwaers, rcv_waers,
               gecertarih, belgetarih,kurtipi, kurdeger, rcv_wrbtr
          FROM zokfin_fxspot
          INTO CORRESPONDING FIELDS OF TABLE @gt_alv_fx.
    "      WHERE bukrs = @zokfin_fxspot-bukrs
      "    AND tlm_tarih = @zokfin_fxspot-tlm_tarih
       "   AND banka     = @zokfin_fxspot-banka.
    ENDCASE.

    IF gv_listbox = '1' OR gv_listbox = '3'.
      LOOP AT gt_alv_eft INTO gs_alv_eft.
        gs_alv_eft-uname      = sy-uname.
        gs_alv_eft-pdf_g_icon = '@16@'.
        gs_alv_eft-pdf_y_icon = '@0Y@'.

        CASE gs_alv_eft-snd_pb.
          WHEN 'EUR'.
            gs_alv_eft-hktid      = 'EUR01'.
            gs_alv_eft-rcv_hktid  = 'EUR01'.
          WHEN 'TRY' OR 'TRL'.
            gs_alv_eft-hktid      = 'TRY01'.
            gs_alv_eft-rcv_hktid  = 'TRY01'.
          WHEN 'USD'.
            gs_alv_eft-hktid      = 'USD01'.
            gs_alv_eft-rcv_hktid  = 'USD01'.
          WHEN OTHERS.
            gs_alv_eft-hktid      = 'XXX01'.
            gs_alv_eft-rcv_hktid  = 'XXX01'.
        ENDCASE.
        MODIFY gt_alv_eft FROM gs_alv_eft INDEX sy-tabix.
      ENDLOOP.

      ASSIGN gt_alv_eft TO <ft_alv_table>.

    ELSEIF gv_listbox = '2' OR gv_listbox = '4'.
      LOOP AT gt_alv_havale INTO gs_alv_havale.
        gs_alv_havale-uname      = sy-uname.
        gs_alv_havale-pdf_g_icon = '@16@'.
        gs_alv_havale-pdf_y_icon = '@0Y@'.

        CASE gs_alv_havale-snd_pb.
          WHEN 'EUR'.
            gs_alv_havale-hktid      = 'EUR01'.
            gs_alv_havale-rcv_hktid  = 'EUR01'.
          WHEN 'TRY' OR 'TRL'.
            gs_alv_havale-hktid      = 'TRY01'.
            gs_alv_havale-rcv_hktid  = 'TRY01'.
          WHEN 'USD'.
            gs_alv_havale-hktid      = 'USD01'.
            gs_alv_havale-rcv_hktid  = 'USD01'.
          WHEN 'GBP'.
            gs_alv_havale-hktid      = 'GBP01'.
            gs_alv_havale-rcv_hktid  = 'GBP01'.
          WHEN OTHERS.
            gs_alv_havale-hktid      = 'XXX01'.
            gs_alv_havale-rcv_hktid  = 'XXX01'.
        ENDCASE.
        MODIFY gt_alv_havale FROM gs_alv_havale INDEX sy-tabix.
      ENDLOOP.
      ASSIGN gt_alv_havale TO <ft_alv_table>.

    ELSEIF gv_listbox = '5'.
      LOOP AT gt_alv_fx INTO gs_alv_fx.
        gs_alv_fx-uname      = sy-uname.
        gs_alv_fx-uzeit      = sy-uzeit.
        gs_alv_fx-pdf_g_icon = '@16@'.
        gs_alv_fx-pdf_y_icon = '@0Y@'.
        MODIFY gt_alv_fx FROM gs_alv_fx INDEX sy-tabix.
      ENDLOOP.
      ASSIGN gt_alv_fx TO <ft_alv_table>.
    ENDIF.

    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = lo_alv CHANGING t_table = <ft_alv_table> ).
      CATCH cx_salv_msg.
    ENDTRY.

    CHECK lo_alv IS BOUND.

    " Üst menü butonlarını ve kolon optimizasyonunu aç
    lo_alv->get_functions( )->set_all( abap_true ).
    lo_columns = lo_alv->get_columns( ).
    lo_columns->set_optimize( abap_true ).

    " PDF Görüntüleme İkonu (Tıklanabilir olması için zorunlu)
    TRY.
        lo_column ?= lo_columns->get_column( 'PDF_G_ICON' ).
        lo_column->set_icon( if_salv_c_bool_sap=>true ).
        lo_column->set_cell_type( if_salv_c_cell_type=>hotspot ).
        lo_column->set_short_text( 'PDF G.' ).
      CATCH cx_salv_not_found.
    ENDTRY.

    " PDF Yükleme İkonu (Tıklanabilir olması için zorunlu)
    TRY.
        lo_column ?= lo_columns->get_column( 'PDF_Y_ICON' ).
        lo_column->set_icon( if_salv_c_bool_sap=>true ).
        lo_column->set_cell_type( if_salv_c_cell_type=>hotspot ).
        lo_column->set_short_text( 'PDF Y.' ).
      CATCH cx_salv_not_found.
    ENDTRY.

    " Olayları (Event) Bağla
    DATA: lo_events        TYPE REF TO cl_salv_events_table,
          lo_event_handler TYPE REF TO lcl_alv_events.

    lo_events = lo_alv->get_event( ).
    CREATE OBJECT lo_event_handler.
    SET HANDLER lo_event_handler->on_link_click FOR lo_events.

    lo_alv->display( ).

  ENDMETHOD.
  METHOD print_eft_havale.
    DATA: lv_fm_name    TYPE rs38l_fnam,
          ls_spell      TYPE spell,
          lv_islem_adi  TYPE char20,
          lv_tutar      TYPE p DECIMALS 2,
          lv_pb         TYPE waers,
          lv_tutar_yazi TYPE char255,
          ls_output_options TYPE ssfcompop. "

    " 1. Hangi işlemdeyiz (1, 2, 3, 4)? Ona göre değişkenleri belirle
    CASE iv_listbox.
      WHEN '1'.
        lv_islem_adi = 'Int Comp EFT'.
        lv_tutar     = zok_iceft-amount.
        lv_pb        = zok_iceft-snd_pb.
      WHEN '2'.
        lv_islem_adi = 'Int Comp Havale'.
        lv_tutar     = zok_iceft-amount.
        lv_pb        = zok_iceft-snd_pb.
      WHEN '3'.
        lv_islem_adi = 'EFT'.
        lv_tutar     = zokfin_efth-amount.
        lv_pb        = zokfin_efth-snd_pb.
      WHEN '4'.
        lv_islem_adi = 'Havale'.
        lv_tutar     = zokfin_efth-amount.
        lv_pb        = zokfin_efth-snd_pb.
    ENDCASE.

    "  Tutarı yazıya çevir
    CALL FUNCTION 'SPELL_AMOUNT'
      EXPORTING
        amount   = lv_tutar
        currency = lv_pb
        language = sy-langu
      IMPORTING
        in_words = ls_spell
      EXCEPTIONS
        OTHERS   = 1.
    " tip donusumu
    lv_tutar_yazi = ls_spell-word.
    "  Smartform fonksiyon adını al
    CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
      EXPORTING
        formname           = 'ZOK_SF_EFTHAVALE' " Smartform adımız
      IMPORTING
        fm_name            = lv_fm_name
      EXCEPTIONS
        OTHERS             = 1.

    IF sy-subrc = 0.

      ls_output_options-tdprinter = 'PDF1'.
      ls_output_options-tddest    = 'LP01'.

      " Smartform'u çağır ve içini doldur
      CALL FUNCTION lv_fm_name
        EXPORTING
          output_options     = ls_output_options
          user_settings      = ' '
          is_iceft      = zok_iceft
          is_efth       = zokfin_efth
          iv_tutar_yazi = lv_tutar_yazi
          iv_islem_adi  = lv_islem_adi
        EXCEPTIONS
          OTHERS        = 1.
    ENDIF.
  ENDMETHOD.
METHOD send_email.
    DATA: lo_send_request TYPE REF TO cl_bcs,
          lo_document     TYPE REF TO cl_document_bcs,
          lo_sender       TYPE REF TO cl_cam_address_bcs,
          lo_recipient    TYPE REF TO cl_cam_address_bcs,
          lt_body         TYPE soli_tab,
          lv_body_str     TYPE string,
          lv_link         TYPE string,
          lv_subject      TYPE so_obj_des,
          lv_tarih        TYPE string.

    DATA: lt_lines TYPE TABLE OF tline,
          ls_line  TYPE tline.

   " lv_link  = |http://localhost:8080/test/flp.html?TalimatNo={ iv_talimat_no }#app-preview|.
    " gv_listbox değerini (1,2,3,4 veya 5) linke ekliyoruz
    lv_link = |http://localhost:8080/index.html?TalimatNo={ iv_talimat_no }&IslemTuru={ gv_listbox }|.
    lv_tarih = |{ sy-datum+6(2) }.{ sy-datum+4(2) }.{ sy-datum(4) }|.

    "  SO10 Metnini Oku (Yeni oluşturduğumuz ortak şablon)
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'ST'
        language                = 'T'
        name                    = 'ZOKFIN_MAIL_SABLON'
        object                  = 'TEXT'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        not_found               = 1
        OTHERS                  = 2.

    IF sy-subrc = 0.
      "  KIRILMAYI ÖNLEME Tüm 72 karakterlik satırları tek bir stringde birleştir
      LOOP AT lt_lines INTO ls_line.
        lv_body_str = |{ lv_body_str } { ls_line-tdline }|.
      ENDLOOP.

      " 4. Değişkenleri String Üzerinde Değiştir
      REPLACE ALL OCCURRENCES OF '&TARIH&'      IN lv_body_str WITH lv_tarih.
      REPLACE ALL OCCURRENCES OF '&ISLEM_TURU&' IN lv_body_str WITH iv_islem_turu.
      REPLACE ALL OCCURRENCES OF '&LINK&'       IN lv_body_str WITH lv_link.

      " Temel HTML yapısıyla sarmala
      lv_body_str = |<html><body style="font-family: Arial, sans-serif; font-size: 14px; color: #333;">{ lv_body_str }</body></html>|.

      " Uzun string'i mailin beklediği tablo formatına (SOLI) çevir
      TRY.
          lt_body = cl_bcs_convert=>string_to_soli( iv_string = lv_body_str ).
        CATCH cx_bcs.
          MESSAGE text-008 TYPE 'E'.
      ENDTRY.

    ELSE.
      " SO10 bulunamazsa gidecek varsayılan metin
      lv_body_str = |<html><body>SO10 şablonu bulunamadı.</body></html>|.
      TRY.
          lt_body = cl_bcs_convert=>string_to_soli( iv_string = lv_body_str ).
        CATCH cx_bcs.
      ENDTRY.
    ENDIF.

    " Mail Konusu ve Gönderim Adımları
    lv_subject = |{ iv_islem_turu } Talimat Çıktısı Bilgilendirmesi|.

    TRY.
        lo_send_request = cl_bcs=>create_persistent( ).

        lo_document = cl_document_bcs=>create_document(
                        i_type    = 'HTM'
                        i_text    = lt_body
                        i_subject = lv_subject ).

        lo_send_request->set_document( lo_document ).

        lo_sender = cl_cam_address_bcs=>create_internet_address( 'mdp@mail.com' ).
        lo_send_request->set_sender( lo_sender ).

        lo_recipient = cl_cam_address_bcs=>create_internet_address( 'test@mail.com' ).
        lo_send_request->add_recipient( lo_recipient ).

        lo_send_request->set_send_immediately( 'X' ).
        lo_send_request->send( ).

        COMMIT WORK.

      CATCH cx_bcs INTO DATA(lx_bcs).
        MESSAGE text-005 TYPE 'E'.
    ENDTRY.

  ENDMETHOD.
  METHOD confirm_and_send.
    DATA: lv_answer TYPE c.

    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = 'Onay'
        text_question         = 'Mail gönderimini onaylıyor musunuz?'
        text_button_1         = 'Evet'
        text_button_2         = 'Hayır'
        display_cancel_button = ' '
      IMPORTING
        answer                = lv_answer
      EXCEPTIONS
        OTHERS                = 1.

    IF lv_answer = '1'.
      me->send_email( iv_islem_turu = iv_islem_turu iv_talimat_no = iv_talimat_no ).
      MESSAGE text-003 TYPE 'S'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
" hızlı giriş
 CLASS lcl_hizli_giris DEFINITION.
  PUBLIC SECTION.
    METHODS:
      get_data,
      display_alv,
      transfer_data.
  PRIVATE SECTION.
    METHODS:
      build_fieldcat RETURNING VALUE(rt_fcat) TYPE lvc_t_fcat,
      set_balances CHANGING ct_alv TYPE ANY TABLE,
      fetch_bank_data IMPORTING iv_bukrs TYPE bukrs
                                iv_bankc TYPE zeho_t001-bankc OPTIONAL
                                iv_waers TYPE waers OPTIONAL
                      CHANGING  ct_alv   TYPE ANY TABLE.
ENDCLASS.

CLASS lcl_hizli_giris IMPLEMENTATION.

  METHOD fetch_bank_data.
    DATA: lv_cond TYPE string.

    IF iv_bukrs IS NOT INITIAL.
      SELECT t2~bukrs, t2~bankc, t1~bankt, t2~hktid, t2~bankn, t2~iban, t2~waers
        FROM zeho_t002 AS t2
        LEFT OUTER JOIN zeho_t001 AS t1 ON t1~bankc = t2~bankc
        INTO CORRESPONDING FIELDS OF TABLE @ct_alv
        WHERE t2~bukrs = @iv_bukrs.

      IF iv_bankc IS NOT INITIAL.
        lv_cond = |BANKC <> '{ iv_bankc }'|.
        DELETE ct_alv WHERE (lv_cond).
      ENDIF.

      IF iv_waers IS NOT INITIAL.
        lv_cond = |WAERS <> '{ iv_waers }'|.
        DELETE ct_alv WHERE (lv_cond).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD set_balances.
    FIELD-SYMBOLS: <fs_alv> TYPE ty_hizli_giris.
    LOOP AT ct_alv ASSIGNING <fs_alv>.
      CASE <fs_alv>-waers.
        WHEN 'EUR'. <fs_alv>-bakiye = 1000.
        WHEN 'TRY' OR 'TRL'. <fs_alv>-bakiye = 3000.
        WHEN 'USD'. <fs_alv>-bakiye = 4000.
        WHEN 'GBP'. <fs_alv>-bakiye = 2000.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_data.
    CLEAR: gt_left_alv, gt_right_alv.

    TRANSLATE gv_pop_l_bankc TO UPPER CASE.
    TRANSLATE gv_pop_r_bankc TO UPPER CASE.
    TRANSLATE gv_pop_r_waers TO UPPER CASE.

    " Sol ALV verilerini çek
    me->fetch_bank_data( EXPORTING iv_bukrs = gv_pop_l_bukrs
                                   iv_bankc = gv_pop_l_bankc
                         CHANGING  ct_alv   = gt_left_alv ).

    " Sağ ALV verilerini çek
    me->fetch_bank_data( EXPORTING iv_bukrs = gv_pop_r_bukrs
                                   iv_bankc = gv_pop_r_bankc
                                   iv_waers = gv_pop_r_waers
                         CHANGING  ct_alv   = gt_right_alv ).

    " Bakiyeleri hesapla ve ata
    me->set_balances( CHANGING ct_alv = gt_left_alv ).
    me->set_balances( CHANGING ct_alv = gt_right_alv ).
  ENDMETHOD.

  METHOD build_fieldcat.
    DATA: ls_fcat TYPE lvc_s_fcat.

    CLEAR ls_fcat. ls_fcat-fieldname = 'BANKC'. ls_fcat-scrtext_s = 'Banka'. APPEND ls_fcat TO rt_fcat.
    CLEAR ls_fcat. ls_fcat-fieldname = 'HKTID'. ls_fcat-scrtext_s = 'Hesap'. APPEND ls_fcat TO rt_fcat.
    CLEAR ls_fcat. ls_fcat-fieldname = 'BAKIYE'. ls_fcat-scrtext_s = 'Bakiye (UP)'. APPEND ls_fcat TO rt_fcat.
    CLEAR ls_fcat. ls_fcat-fieldname = 'WAERS'. ls_fcat-scrtext_s = 'PB'. APPEND ls_fcat TO rt_fcat.
  ENDMETHOD.

  METHOD display_alv.
    DATA: lt_fcat TYPE lvc_t_fcat,
          ls_layo TYPE lvc_s_layo.

    lt_fcat = me->build_fieldcat( ).
    ls_layo-cwidth_opt = 'X'.
    ls_layo-sel_mode   = 'D'. " Satırın tamamını seçme modu (Sarı renk yapar)

    " Sol ALV Yaratımı (CC_LEFT içine)
    IF go_cc_left IS INITIAL.
      CREATE OBJECT go_cc_left EXPORTING container_name = 'CC_LEFT'.
      CREATE OBJECT go_grid_left EXPORTING i_parent = go_cc_left.
      go_grid_left->set_table_for_first_display(
        EXPORTING is_layout = ls_layo
        CHANGING  it_outtab = gt_left_alv
                  it_fieldcatalog = lt_fcat ).
    ELSE.
      go_grid_left->refresh_table_display( ).
    ENDIF.

    " Sağ ALV Yaratımı (CC_RIGHT içine)
    IF go_cc_right IS INITIAL.
      CREATE OBJECT go_cc_right EXPORTING container_name = 'CC_RIGHT'.
      CREATE OBJECT go_grid_right EXPORTING i_parent = go_cc_right.
      go_grid_right->set_table_for_first_display(
        EXPORTING is_layout = ls_layo
        CHANGING  it_outtab = gt_right_alv
                  it_fieldcatalog = lt_fcat ).
    ELSE.
      go_grid_right->refresh_table_display( ).
    ENDIF.
  ENDMETHOD.

  METHOD transfer_data.
    DATA: ls_left  TYPE ty_hizli_giris,
          ls_right TYPE ty_hizli_giris.

    DATA: lt_rows_l TYPE lvc_t_row,
          ls_row_l  TYPE lvc_s_row,
          lt_rows_r TYPE lvc_t_row,
          ls_row_r  TYPE lvc_s_row.

    "  Seçili Satırları Al
    IF go_grid_left IS BOUND.
      go_grid_left->get_selected_rows( IMPORTING et_index_rows = lt_rows_l ).
    ENDIF.
    IF go_grid_right IS BOUND.
      go_grid_right->get_selected_rows( IMPORTING et_index_rows = lt_rows_r ).
    ENDIF.

    "  Sol Kontrol
    READ TABLE lt_rows_l INTO ls_row_l INDEX 1.
    IF sy-subrc = 0.
      READ TABLE gt_left_alv INTO ls_left INDEX ls_row_l-index.
    ELSE.
      MESSAGE text-014 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.

    " Sağ Kontrol
    READ TABLE lt_rows_r INTO ls_row_r INDEX 1.
    IF sy-subrc = 0.
      READ TABLE gt_right_alv INTO ls_right INDEX ls_row_r-index.
    ELSE.
      MESSAGE text-015 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.

    "Int Comp EFT / Havale Subscreeni İçin
    zok_iceft-snd_cc    = ls_left-bukrs.
    zok_iceft-snd_bank  = ls_left-bankc.
    zok_iceft-snd_accno = ls_left-bankn.
    zok_iceft-snd_iban  = ls_left-iban.
    zok_iceft-snd_pb    = ls_left-waers.

    zok_iceft-rcv_cc    = ls_right-bukrs.
    zok_iceft-rcv_bank  = ls_right-bankc.
    zok_iceft-rcv_accno = ls_right-bankn.
    zok_iceft-rcv_iban  = ls_right-iban.
    zok_iceft-rcv_pb    = ls_right-waers.

    "Normal EFT / Havale Subscreeni İçin
    zokfin_efth-snd_bank  = ls_left-bankc.
    zokfin_efth-snd_accno = ls_left-bankn.
    zokfin_efth-snd_iban  = ls_left-iban.
    zokfin_efth-snd_pb    = ls_left-waers.

    zokfin_efth-rcv_bank  = ls_right-bankc.
    zokfin_efth-rcv_accno = ls_right-bankn.
    zokfin_efth-rcv_iban  = ls_right-iban.
    zokfin_efth-rcv_pb    = ls_right-waers.

    "  FX Spot Subscreeni İçin
    zokfin_fxspot-bukrs     = ls_left-bukrs.
    zokfin_fxspot-banka     = ls_left-bankc.
    zokfin_fxspot-sndaccno  = ls_left-bankn.
    zokfin_fxspot-sndiban   = ls_left-iban.
    zokfin_fxspot-sndwaers  = ls_left-waers.

    zokfin_fxspot-rcviban   = ls_right-iban.
    zokfin_fxspot-rcv_waers = ls_right-waers.

    " İşlemi bitir ve ekrana dön
    MESSAGE text-016 TYPE 'S'.
    LEAVE TO SCREEN 0.
  ENDMETHOD.

ENDCLASS.
