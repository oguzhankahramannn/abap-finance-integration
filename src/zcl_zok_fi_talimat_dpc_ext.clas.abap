class ZCL_ZOK_FI_TALIMAT_DPC_EXT definition
  public
  inheriting from ZCL_ZOK_FI_TALIMAT_DPC
  create public .

public section.

  methods /IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_STREAM
    redefinition .
protected section.
private section.
ENDCLASS.



CLASS ZCL_ZOK_FI_TALIMAT_DPC_EXT IMPLEMENTATION.


METHOD /iwbep/if_mgw_appl_srv_runtime~get_stream.
    DATA: lv_talimat_no  TYPE char10,
          lv_pdf_xstring TYPE xstring,
          ls_lheader     TYPE ihttpnvp,
          ls_message     TYPE bapi_msg,
          ls_stream      TYPE ty_s_media_resource. " <-- Geri geldi!

    " 1. Fiori'den (URL'den) gelen Talimat Numarasını al
    READ TABLE it_key_tab INTO DATA(ls_key) WITH KEY name = 'TalimatNo'.
    IF sy-subrc = 0.
      lv_talimat_no = ls_key-value.
    ENDIF.

    " 2. Yazdığın RFC'yi çağır ve PDF'i (XSTRING) elde et
    CALL FUNCTION 'ZOK_FI_FM'
      EXPORTING
        iv_talimat_no  = lv_talimat_no
      IMPORTING
        ev_pdf_xstring = lv_pdf_xstring
        ev_message     = ls_message.

    " 3. XSTRING doluysa OData yanıtını (Stream) hazırla
    IF lv_pdf_xstring IS NOT INITIAL.
      " Önce kendi yerel yapımızı dolduruyoruz
      ls_stream-mime_type = 'application/pdf'.
      ls_stream-value     = lv_pdf_xstring.

      " Sonra bu veriyi referans tipindeki er_stream'e kopyalıyoruz
      copy_data_to_ref(
        EXPORTING
          is_data = ls_stream
        CHANGING
          cr_data = er_stream
      ).

      " Dosya adını ayarlama
      ls_lheader-name  = 'Content-Disposition'.
      ls_lheader-value = 'inline; filename="Talimat_' && lv_talimat_no && '.pdf"'.
      set_header( is_header = ls_lheader ).

    ELSE.
      " PDF dönmezse Fiori'ye RFC'den gelen mesajla birlikte hata fırlat
      RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
        EXPORTING
          textid  = /iwbep/cx_mgw_busi_exception=>business_error
          message = |PDF oluşturulamadı: { ls_message }|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
