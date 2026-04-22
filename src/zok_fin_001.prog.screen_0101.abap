PROCESS BEFORE OUTPUT.
  MODULE status_0101.

PROCESS AFTER INPUT.
  MODULE user_command_0101.

PROCESS ON VALUE-REQUEST.
  FIELD gv_pop_l_bankc MODULE f4_banka_sol.
  FIELD gv_pop_r_bankc MODULE f4_banka_sag.
  FIELD GV_POP_R_WAERS MODULE f4_waers_sag.
