PROCESS BEFORE OUTPUT.
  MODULE STATUS_0100.
  module fill_dropdown.
  call subscreen SUB_ALAN including sy-repid gv_subscreenhold.

PROCESS AFTER INPUT.
  call subscreen SUB_ALAN.

  MODULE USER_COMMAND_0100.
