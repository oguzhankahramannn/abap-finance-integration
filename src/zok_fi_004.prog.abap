*&---------------------------------------------------------------------*
*& Include          ZOK_FI_004
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_0100 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
 SET PF-STATUS '0100'.
 SET TITLEBAR '0100'.
 if zok_iceft-doc_date is initial.
   WRITE sy-datum TO zok_iceft-doc_date.
  ENDIF.
  " Ana ekrandaki şirket kodunu alt ekran yapılarına aktar
  zokfin_efth-comp_code1 = zok_iceft-comp_code1.
  zokfin_fxspot-bukrs    = zok_iceft-comp_code1.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module FILL_DROPDOWN OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE fill_dropdown OUTPUT.

  refresh gt_list.

  "0102 ekrani icin
  gs_list-key  = '1'.
  gs_list-text = 'Int Comp EFT'.
  append gs_list to gt_list.

  "0103 ekrani icin
  gs_list-key  = '2'.
  gs_list-text = 'Int Comp Havale'.
  append gs_list to gt_list.

  "0104 ekrani icin
  gs_list-key  = '3'.
  gs_list-text = 'EFT'.
  append gs_list to gt_list.

  "0105 ekrani icin
  gs_list-key = '4'.
  gs_list-text = 'Havale'.
  append gs_list to gt_list.

  "0106 ekrani icin
  gs_list-key = '5'.
  gs_list-text = 'FX Spot'.
  append gs_list to gt_list.

  " hazirlamis oldugumuz yukaridaki listeyi dropdown a basacagiz.
  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'GV_LISTBOX'
      values = gt_list.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module HOLD_DROPDOWN OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE hold_dropdown OUTPUT.

  " İlgili değişkenler ve tablo tipleri
  DATA: "gt_listbox   TYPE vrm_values,
        ls_vrm_value LIKE LINE OF gt_listbox.

  TYPES: BEGIN OF ty_kur,
           kurst TYPE tcurr-kurst,
           curvw TYPE tcurw-curvw, " Açıklama alanı
         END OF ty_kur.

  DATA: lt_kur_tipleri TYPE TABLE OF ty_kur,
        ls_kur         TYPE ty_kur.

  REFRESH gt_listbox.

  " TCURR ve TCURW tablolarından dinamik olarak kur tiplerini ve açıklamalarını çekiyoruz
  SELECT DISTINCT t1~kurst t2~curvw
    INTO TABLE lt_kur_tipleri
    FROM tcurr AS t1
    LEFT OUTER JOIN tcurw AS t2 ON t1~kurst = t2~kurst
                               AND t2~spras = sy-langu.

  IF sy-subrc = 0.
    LOOP AT lt_kur_tipleri INTO ls_kur.
      ls_vrm_value-key = ls_kur-kurst.

      " Ekranda 'M - Ortalama Kur' şeklinde göstermek için birleştiriyoruz
      IF ls_kur-curvw IS NOT INITIAL.
        CONCATENATE ls_kur-kurst '-' ls_kur-curvw
               INTO ls_vrm_value-text
               SEPARATED BY space.
      ELSE.
        ls_vrm_value-text = ls_kur-kurst.
      ENDIF.

      APPEND ls_vrm_value TO gt_listbox.
      CLEAR ls_vrm_value.
    ENDLOOP.

    " Hazırlanan listeyi ekrandaki alana basıyoruz
    CALL FUNCTION 'VRM_SET_VALUES'
      EXPORTING
        id     = 'ZOKFIN_FXSPOT-KURTIPI'
        values = gt_listbox.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0102 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0102 OUTPUT.

* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.
* IF zok_iceft-comp_code IS INITIAL.
*    zok_iceft-comp_code = zok_iceft-comp_code1.
*  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0101 OUTPUT
*&---------------------------------------------------------------------*
MODULE status_0101 OUTPUT.
  SET PF-STATUS '0101'.
  SET TITLEBAR  '0101'.

  DATA: lo_hizli TYPE REF TO lcl_hizli_giris.
  CREATE OBJECT lo_hizli.
  lo_hizli->display_alv( ).
ENDMODULE.
