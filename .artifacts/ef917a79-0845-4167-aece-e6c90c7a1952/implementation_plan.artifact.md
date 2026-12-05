# Audit & Redesign: Islamic & Premium Theme for App, Forms, and Popups

## Goal Description
Audit and elevate the entire application (`majelis_taklim_raudhatul_jannah`) to have a cohesive, high-end Islamic and premium design language. This includes upgrading global Material 3 themes (`RaudhatulJannahTheme`), form input decorations (`inputDecorationTheme`), popups/dialogs (`dialogTheme`, `bottomSheetTheme`), buttons, cards, and specialized Islamic UI components.

## User Review Required

> [!IMPORTANT]
> - **Global Theme Integration**: We will update `lib/theme/app_theme.dart` to define comprehensive global themes for forms (`inputDecorationTheme`), dialogs/popups (`dialogTheme`, `bottomSheetTheme`), buttons, and snackbars.
> - **Form & Popup Consistency**: All forms (Agenda, Donasi, Kas, Pengumuman, Galeri, Profil) and dialogs/modals will inherit this premium emerald (`#0F766E` / `#14B8A6`) and luxury gold (`#D4AF37`) Islamic aesthetic automatically via the global theme, with custom helper widgets where needed.

## Proposed Changes

### Theme & Design System
#### [MODIFY] [app_theme.dart](file:///G:/Android Files/majelis_taklim_raudhatul_jannah/lib/theme/app_theme.dart)
- Enhance `lightTheme` and `darkTheme` with:
  - `inputDecorationTheme`: Rounded borders (16px radius), emerald focused border, subtle gold/emerald fill, clear label styles with Poppins/Inter typography.
  - `dialogTheme`: Rounded 24px corners, custom background, surface elevation, and header typography.
  - `bottomSheetTheme`: Rounded top corners (28px radius), background color matching light/dark surface.
  - `elevatedButtonTheme` & `outlinedButtonTheme`: Emerald & Gold gradient styles or premium rounded buttons.

### Form & Popup Widgets / Pages Audit
#### [MODIFY] [agenda_form_page.dart](file:///G:/Android Files/majelis_taklim_raudhatul_jannah/lib/features/agenda/pages/agenda_form_page.dart)
- Ensure form fields and popup date/time pickers match the Islamic & premium theme.
#### [MODIFY] [donation_form_page.dart](file:///G:/Android Files/majelis_taklim_raudhatul_jannah/lib/features/donasi/pages/donation_form_page.dart)
- Audit donation form styling, buttons, and success/confirmation popups.
#### [MODIFY] [kas_form_page.dart](file:///G:/Android Files/majelis_taklim_raudhatul_jannah/lib/features/kas/pages/kas_form_page.dart)
- Audit financial cash transaction form inputs and dialogs.
#### [MODIFY] [semua_layanan_bottom_sheet.dart](file:///G:/Android Files/majelis_taklim_raudhatul_jannah/lib/widgets/semua_layanan_bottom_sheet.dart)
- Enhance bottom sheet with gold accents, Islamic header, and card layouts.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to check for compilation or lint errors.
- Run project build check.

### Manual Verification
- Inspect UI screens, forms, and popups on the device / emulator to verify the Islamic & premium aesthetic (emerald, gold, clean typography).
