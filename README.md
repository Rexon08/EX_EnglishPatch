# EX_EnglishPatch

Shows the **Exwind / EXBoss** World of Warcraft addons in English.

## What it does

- **Fills in the English EXBoss and Exwind don't have yet.** Where the
  addons already ship English text, their own wording is used. The
  patch fills gaps in alerts, trash mob names and settings windows.
  Countdown and center-screen alerts use EXBoss's English instructions
  when available.
- **Leaves your addons alone.** Timers, voice alerts, fonts and timer
  bars use EXBoss's own controls. Ability translations stay separate
  from the text EXBoss uses to save or bulk-edit custom alerts.
  If WoW has no localized spell name, a timer can show its original
  label.
- **Never switches the addons' language.** EXBoss and Exwind keep the
  language they pick for your game client (or the one you chose in
  their settings), and your voice pack stays as it is. On a Chinese
  game client this means most EXBoss and Exwind text stays Chinese;
  the patch shows English in the settings windows and on-screen alerts
  where it has a translation.
- **Not a copy of the addons.** Keep updating EXBoss and Exwind
  normally; this patch works on top of them.

## Settings

Options > AddOns > **EX English Patch** (or the addon compartment
button):

- **Enable English overlay** — turns the whole patch on or off. Takes
  effect after `/reload`; when off, the patch does nothing except keep
  this options page, so you can turn it back on.
- **Latin font in EX settings panels** — off by default. Shows the
  EXBoss / Exwind settings windows in a Latin font. Timers and alerts
  always keep their own fonts.

## Compatibility

- World of Warcraft: Midnight **12.1.x**.
- Made for the EXBoss, ExwindCore and ExwindTools versions released up
  to December 2026.
- Works with any of them installed; the ones you don't have are
  skipped. With none installed, the patch loads and does nothing.

## License

See [`CREDITS.md`](CREDITS.md): addon code MIT, translation overlay
attributed to EXWIND under CC BY-NC-ND 4.0.
