*&---------------------------------------------------------------------*
*& Include          ZOK_FI_001
*&---------------------------------------------------------------------*
"dropdown islemleri icin gerekli olan standart sap tipi vrm
type-pools: vrm.
TYPE-POOLS: icon.
" eft icin alv
TYPES: BEGIN OF ty_alv_eft,
         numara     TYPE zok_iceft-recon_id,
         comp_code1 TYPE zok_iceft-comp_code1,
         time       TYPE zok_iceft-time,
         doc_date   TYPE zok_iceft-doc_date,
         uname      TYPE sy-uname,
         trans_type TYPE zok_iceft-trans_type,
         snd_cc     TYPE zok_iceft-snd_cc,        " gönderen şirket
         snd_name1  TYPE zok_iceft-snd_name1,     " gönderen ünvan
         snd_bank   TYPE zok_iceft-snd_bank,      " gönderen banka
         hktid      TYPE char5,                   " gönderen acct id
         amount     TYPE zok_iceft-amount,        " tutar
         snd_iban   TYPE zok_iceft-snd_iban,      " gönderen IBAN
         snd_pb     TYPE zok_iceft-snd_pb,        " gönderen para birimi
         rcv_cc     TYPE zok_iceft-rcv_cc,        " alıcı şirket
         rcv_name1  TYPE zok_iceft-rcv_name1,     " alıcı ünvan
         rcv_bank   TYPE zok_iceft-rcv_bank,      " alıcı banka
         rcv_hktid  TYPE char5,                   " alıcı acc id
         rcv_amount TYPE zok_iceft-rcv_amount,
        " lc_balance TYPE p DECIMALS 4,            " lc balance
         rcv_iban   TYPE zok_iceft-rcv_iban,      " alıcı IBAN
         rcv_pb     TYPE zok_iceft-rcv_pb,        " alıcı para birimi
         pdf_g_icon TYPE icon_d,
         pdf_y_icon TYPE icon_d,
       END OF ty_alv_eft.

" havale icin alv structure
TYPES: BEGIN OF ty_alv_havale,
         numara     TYPE zok_iceft-recon_id,
         comp_code1 TYPE zok_iceft-comp_code1,
         time       TYPE zok_iceft-time,
         doc_date   TYPE zok_iceft-doc_date,
         uname      TYPE sy-uname,
         trans_type TYPE zok_iceft-trans_type,
         snd_cc     TYPE zok_iceft-snd_cc,
         snd_name1  TYPE zok_iceft-snd_name1,
         snd_bank   TYPE zok_iceft-snd_bank,
         hktid      TYPE char5,
         amount     TYPE zok_iceft-amount,
         snd_iban   TYPE zok_iceft-snd_iban,
         snd_pb     TYPE zok_iceft-snd_pb,
         rcv_cc     TYPE zok_iceft-rcv_cc,
         rcv_name1  TYPE zok_iceft-rcv_name1,
         rcv_bank   TYPE zok_iceft-rcv_bank,
         rcv_hktid  TYPE char5,
         rcv_amount TYPE zok_iceft-rcv_amount,
     "    lc_balance TYPE p DECIMALS 4,
         rcv_iban   TYPE zok_iceft-rcv_iban,
         rcv_pb     TYPE zok_iceft-rcv_pb,
         pdf_g_icon TYPE icon_d,
         pdf_y_icon TYPE icon_d,
       END OF ty_alv_havale.

" fx spot için alv structure

TYPES: BEGIN OF ty_alv_fx,
         numara     TYPE zokfin_fxspot-talimatno,
         bukrs      TYPE zokfin_fxspot-bukrs,
         uzeit      TYPE sy-uzeit,
         tlm_tarih  TYPE zokfin_fxspot-tlm_tarih,
         uname      TYPE sy-uname,
         islemtur   TYPE zokfin_fxspot-islemtur,
         banka      TYPE zokfin_fxspot-banka,
         sndiban    TYPE zokfin_fxspot-sndiban,
         sndaccno   TYPE zokfin_fxspot-sndaccno,
         sndwrbtr   TYPE zokfin_fxspot-sndwrbtr,
         uptutar    TYPE zokfin_fxspot-uptutar,
         sndwaers   TYPE zokfin_fxspot-sndwaers,
         rcv_waers  TYPE zokfin_fxspot-rcv_waers,
         gecertarih TYPE zokfin_fxspot-gecertarih,
         belgetarih TYPE zokfin_fxspot-belgetarih,
         kurtipi    TYPE zokfin_fxspot-kurtipi,
         kurdeger   TYPE zokfin_fxspot-kurdeger,
         rcv_wrbtr  TYPE zokfin_fxspot-rcv_wrbtr,
         pdf_g_icon TYPE icon_d,
         pdf_y_icon TYPE icon_d,
       END OF ty_alv_fx.

DATA: gt_alv_eft    TYPE TABLE OF ty_alv_eft,
      gs_alv_eft    TYPE ty_alv_eft,
      gt_alv_havale TYPE TABLE OF ty_alv_havale,
      gs_alv_havale TYPE ty_alv_havale,
      gt_alv_fx     TYPE TABLE OF ty_alv_fx,
      gs_alv_fx     TYPE ty_alv_fx.


tables: zok_iceft,
        ZOK_FINT_001,
        zokfin_efth,
        zokfin_fxspot,
        zeho_t001, zeho_t002.

data: gt_list type vrm_values,      " listboxdaki secenekleri icine atacagimiz internal table.
      gs_list like line of gt_list.

data: gt_listbox type vrm_values,       "fx spot lisbox
      gs_listbox like line of gt_list.

data: gv_old_listbox type char20.

data ok_code type sy-ucomm.

DATA: gv_old_comp1 TYPE char4. " Üstteki şirket kodunun eski halini tutacak

*DATA: ZOK_ICEFTCOMP_CODE TYPE char4.
"ekrandaki dropdown alanindan sececek oldugumuz degiskeni tutacak degisken, bunu fonksyionda id ye verecegiz.
data: gv_listbox type char20.

"data: gv_dropdown type char20. "fx spot kısmındaki listbox icin.

"ekrana hangi subscreen gelecek onu tutan degisken, varsayılanı 0102 yapacagiz (int comp eft)
data: gv_subscreenhold type sy-dynnr value '0102'. "dinmaik ekran yonetimi icin. sy-dynnr ekran numarasini tutar.



" hızlı giriş ekranı için değişkneler ve alv yapıları
DATA: gv_pop_l_tarih TYPE sy-datum,
      gv_pop_l_bukrs TYPE bukrs,
      gv_pop_l_bankc TYPE zeho_t001-bankc,

      gv_pop_r_tarih TYPE sy-datum,
      gv_pop_r_bukrs TYPE bukrs,
      gv_pop_r_bankc TYPE zeho_t001-bankc,
      gv_pop_r_waers TYPE waers.

" ALV Container ve Grid Referansları (0101 ekranı için)
DATA: go_cc_left    TYPE REF TO cl_gui_custom_container,
      go_cc_right   TYPE REF TO cl_gui_custom_container,
      go_grid_left  TYPE REF TO cl_gui_alv_grid,
      go_grid_right TYPE REF TO cl_gui_alv_grid.

 "Hızlı Giriş ALV Satır Yapısı
TYPES: BEGIN OF ty_hizli_giris,
         selkz  TYPE char1,             " Seçim kutucuğu (Checkbox) için
         bukrs  TYPE zeho_t002-bukrs,
         bankc  TYPE zeho_t002-bankc,
         bankt  TYPE zeho_t001-bankt,   " Banka Adı
         hktid  TYPE zeho_t002-hktid,
         bankn  TYPE zeho_t002-bankn,   " Hesap Numarası
         iban   TYPE zeho_t002-iban,
         waers  TYPE zeho_t002-waers,
         bakiye TYPE p DECIMALS 2,      " Bakiye alanı
       END OF ty_hizli_giris.

" Hızlı Giriş ALV İç Tabloları
DATA: gt_left_alv   TYPE TABLE OF ty_hizli_giris,
      gt_right_alv  TYPE TABLE OF ty_hizli_giris.


" Hızlı Giriş Ekranı - F4 Arama Yardımı Ortak Veri Tanımları
TYPES: BEGIN OF ty_bank_f4,
         bankc TYPE zeho_t001-bankc,
         bankt TYPE zeho_t001-bankt,
       END OF ty_bank_f4.

DATA: gt_bank_f4 TYPE TABLE OF ty_bank_f4.

TYPES: BEGIN OF ty_waers_f4,
         bankc TYPE zeho_t001-bankc,
         bankt TYPE zeho_t001-bankt,
         waers TYPE zeho_t002-waers,
       END OF ty_waers_f4.

DATA: gt_waers_f4 TYPE TABLE OF ty_waers_f4.
