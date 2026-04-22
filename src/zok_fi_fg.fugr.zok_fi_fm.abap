FUNCTION ZOK_FI_FM.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_TALIMAT_NO) TYPE  CHAR10
*"  EXPORTING
*"     VALUE(EV_PDF_XSTRING) TYPE  XSTRING
*"     VALUE(EV_MESSAGE) TYPE  BAPI_MSG
*"----------------------------------------------------------------------

DATA:   ls_iceft  TYPE zok_iceft,
        ls_efth   TYPE zokfin_efth,
        ls_fxspot TYPE zokfin_fxspot.

  DATA: lv_fm_name        TYPE rs38l_fnam,
        ls_control_param  TYPE ssfctrlop,
        ls_output_options TYPE ssfcompop,
        ls_job_info       TYPE ssfcrescl,
        lt_otf            TYPE tsfotf.

  DATA: ls_spell      TYPE spell,
        lv_tutar      TYPE p DECIMALS 2,
        lv_pb         TYPE waers,
        lv_islem_adi  TYPE char20,
        lv_tutar_yazi TYPE char255.

  " 1. Fiori'den gelen numara hangi tabloda? Onu bulalım.
  CLEAR: ls_iceft, ls_efth, ls_fxspot.

  " Önce Int Comp EFT / Havale tablosuna bakalım
  SELECT SINGLE * FROM zok_iceft
    INTO ls_iceft
    WHERE recon_id = iv_talimat_no.

  IF sy-subrc <> 0.
    " Orada yoksa Normal EFT / Havale tablosuna bakalım
    SELECT SINGLE * FROM zokfin_efth
      INTO ls_efth
      WHERE recon_id = iv_talimat_no.

    IF sy-subrc <> 0.
      " Orada da yoksa FX Spot tablosuna bakalım
      SELECT SINGLE * FROM zokfin_fxspot
        INTO ls_fxspot
        WHERE talimatno = iv_talimat_no.
    ENDIF.
  ENDIF.

  " Hiçbir tabloda bulamadıysak Fiori'ye hata dönüp işlemi bitiriyoruz
  IF ls_iceft IS INITIAL AND ls_efth IS INITIAL AND ls_fxspot IS INITIAL.
    ev_message = 'Talimat numarası veritabanında bulunamadı'.
    EXIT.
  ENDIF.

  " 2. Smartform'u Arka Planda Çalıştırma Ayarları
  ls_control_param-no_dialog = 'X'.    " Ekrana yazdırma popup'ı ÇIKARMA
  ls_control_param-getotf    = 'X'.    " Çıktıyı ekrana basma, OTF formatında al
  ls_output_options-tddest   = 'LP01'. " Varsayılan sanal yazıcı
  ls_output_options-tdprinter     = 'SWINCF'.

  " 3. İşlem Türüne Göre Verileri Hazırlama ve Smartform'u Çağırma
  IF ls_iceft IS NOT INITIAL OR ls_efth IS NOT INITIAL.
    " --- EFT / HAVALE İŞLEMLERİ İÇİN ---
    IF ls_iceft IS NOT INITIAL.
      lv_tutar     = ls_iceft-amount.
      lv_pb        = ls_iceft-snd_pb.
      lv_islem_adi = ls_iceft-trans_type.
    ELSE.
      lv_tutar     = ls_efth-amount.
      lv_pb        = ls_efth-snd_pb.
      lv_islem_adi = ls_efth-trans_type.
    ENDIF.

    " Tutarı yazıya çevir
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

    " Smartform fonksiyon adını al
    CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
      EXPORTING
        formname = 'ZOK_SF_EFTHAVALE'
      IMPORTING
        fm_name  = lv_fm_name
      EXCEPTIONS
        OTHERS   = 1.

    " Smartform'u çağır
    CALL FUNCTION lv_fm_name
      EXPORTING
        control_parameters = ls_control_param
        output_options     = ls_output_options
        user_settings      = space
        is_iceft           = ls_iceft
        is_efth            = ls_efth
        iv_tutar_yazi      = lv_tutar_yazi
        iv_islem_adi       = lv_islem_adi
      IMPORTING
        job_output_info    = ls_job_info " PDF'e dönüşecek veri buraya dolar
      EXCEPTIONS
        OTHERS             = 1.

  ELSEIF ls_fxspot IS NOT INITIAL.
    " --- FX SPOT İŞLEMLERİ İÇİN ---
    CALL FUNCTION 'SPELL_AMOUNT'
      EXPORTING
        amount   = ls_fxspot-uptutar
        currency = ls_fxspot-rcv_waers
        language = sy-langu
      IMPORTING
        in_words = ls_spell
      EXCEPTIONS
        OTHERS   = 1.

    lv_tutar_yazi = ls_spell-word.

    CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
      EXPORTING
        formname = 'ZOK_SF_FXSPOT'
      IMPORTING
        fm_name  = lv_fm_name
      EXCEPTIONS
        OTHERS   = 1.

    CALL FUNCTION lv_fm_name
      EXPORTING
        control_parameters = ls_control_param
        output_options     = ls_output_options
        user_settings      = space
        is_fxspot          = ls_fxspot
        iv_tutar_yazi      = lv_tutar_yazi
      IMPORTING
        job_output_info    = ls_job_info
      EXCEPTIONS
        OTHERS             = 1.
  ENDIF.

  " Elde edilen OTF verisini PDF (XSTRING) formatına çevirme
  lt_otf = ls_job_info-otfdata.

  IF lt_otf IS NOT INITIAL.
    DATA: lt_lines TYPE TABLE OF tline,
          lv_size  TYPE i.

    CALL FUNCTION 'CONVERT_OTF'
      EXPORTING
        format                = 'PDF'
      IMPORTING
        bin_filesize          = lv_size
        bin_file              = ev_pdf_xstring " Fiori'ye gidecek PDF
      TABLES
        otf                   = lt_otf
        lines                 = lt_lines
      EXCEPTIONS
        err_max_linewidth     = 1
        err_format            = 2
        err_conv_not_possible = 3
        err_bad_otf           = 4
        OTHERS                = 5.

    IF sy-subrc = 0.
      ev_message = 'PDF başarıyla oluşturuldu.'.
    ELSE.
      ev_message = 'PDF dönüştürme sırasında hata oluştu!'.
    ENDIF.
  ELSE.
    ev_message = 'Smartform verisi alınamadı!'.
  ENDIF.

ENDFUNCTION.
