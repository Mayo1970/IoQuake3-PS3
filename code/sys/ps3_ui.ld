/* Partial-link (ld -r) script for the linked-in ui.
   Brackets its writable data so Sys_LoadGameDll can reset it on every reload. */
SECTIONS
{
  .data : {
    __ui_data_start = .;
    *(.data .data.*)
    __ui_data_end = .;
  }
  .bss : {
    __ui_bss_start = .;
    *(.bss .bss.*)
    __ui_bss_end = .;
  }
}
