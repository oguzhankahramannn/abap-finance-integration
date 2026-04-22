*****           Implementation of object type ZOK_FIN              *****
INCLUDE <OBJECT>.
BEGIN_DATA OBJECT. " Do not change.. DATA is generated
* only private members may be inserted into structure private
DATA:
" begin of private,
"   to declare private attributes remove comments and
"   insert private attributes here ...
" end of private,
  BEGIN OF KEY,
      RECON_ID LIKE ZOK_ICEFT-RECON_ID,
  END OF KEY.
END_DATA OBJECT. " Do not change.. DATA is generated

BEGIN_METHOD GOSADDOBJECTS CHANGING CONTAINER.
DATA:
    service(255),
    busidentifs  LIKE borident OCCURS 0,
    ls_borident  TYPE borident.

  CLEAR ls_borident.
  ls_borident-logsys = space.
  ls_borident-objtype = 'ZOK_FIN'.
  ls_borident-objkey = object-key.
  APPEND ls_borident TO busidentifs.

  swc_get_element container 'Service' service.
  swc_set_table container 'BusIdentifs' busidentifs.
END_METHOD.
