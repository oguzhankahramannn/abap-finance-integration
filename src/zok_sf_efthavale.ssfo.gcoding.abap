IF is_iceft IS NOT INITIAL.
  gs_data = is_iceft.
ELSE.
  MOVE-CORRESPONDING is_efth TO gs_data.
ENDIF.























