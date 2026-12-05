# UI / UX Guidelines — Debt Reminder

## 1. Core Design Principles
- **Arabic-First & RTL Native**: All layouts, navigation icons, drawers, lists, and form alignments MUST honor `TextDirection.rtl`. Bidirectional exceptions (phone numbers `+967...`, numeric amounts, dates) must use explicit `Directionality(textDirection: TextDirection.ltr)` or Unicode isolation so digits never scramble inside Arabic sentences.
- **Material Design 3**: Clean, high-contrast commercial aesthetic using `ThemeData(useMaterial3: true)` with a cohesive brand `ColorScheme`.
- **Clarity Over Complexity**: Users are busy business operators. Prioritize clear primary actions, readable numbers, and unmistakable confirmation steps before sending bulk messages.

---

## 2. Color & Typography Strategy (`T2.1` Implemented)
- **Color Palette (`lib/app/theme/app_color_scheme.dart`)**:
  - **Primary**: Deep Navy Blue (`#12325B` light / `#8AB4F8` dark)
  - **Secondary**: Teal (`#0F766E` light / `#5EEAD4` dark)
  - **Light Surfaces**: Soft cool neutral background (`#F5F7FA`), clean white cards/surfaces (`#FFFFFF`), subtle outline (`#CBD5E1` / `#E2E8F0`)
  - **Dark Surfaces**: Deep charcoal/navy background (`#0B1320`), elevated surfaces (`#080E18`, `#111C2E`, `#162338`), slate outline (`#334155`)
  - **Semantic Status Colors (`AppSemanticColors` `ThemeExtension`)**:
    - `Success` (`Delivered / Valid`): Green (`#15803D` light / `#4ADE80` dark, containers `#DCFCE7` / `#14532D`)
    - `Warning` (`Pending / Review`): Amber (`#B45309` light / `#FBBF24` dark, containers `#FEF3C7` / `#78350F`)
    - `Error` (`Failed / Suppressed`): Red (`#DC2626` light / `#F87171` dark via `ColorScheme.error` & `errorContainer`)
    - `Info` (`In Progress`): Blue (`#1D4ED8` light / `#60A5FA` dark, containers `#DBEAFE` / `#1E3A8A`)
    - `Neutral` (`Draft / Paused`): Slate (`#475569` light / `#94A3B8` dark, containers `#F1F5F9` / `#1E293B`)
- **Typography (`lib/app/theme/app_typography.dart`)**:
  - Material 3 `Typography.material2021()` hierarchy (`headlineSmall` 22px bold, `titleLarge` 18px, `titleMedium` 16px, `bodyLarge` 15px, `bodyMedium` 14px, `bodySmall` 12px) using platform Arabic/Latin font fallback (no external font files downloaded).
  - `AppTypography.tabular(...)` (`FontFeature.tabularFigures()`) for monetary amounts, phone numbers, and counters.
- **Component & Spacing Tokens (`app_spacing.dart`, `app_component_themes.dart`)**:
  - Flat `0`-elevation cards with `1px` `outlineVariant` borders (`12dp` radius), `10dp` button/input radius, `16dp` dialog radius, `48dp` minimum touch targets.
- **Shared RTL UI Kit (`lib/shared/widgets/`)**:
  - `AppPrimaryButton`, `AppSecondaryButton`, `AppTextField`, `AppCard`, `AppSectionHeader`, `AppStatusBadge`, `AppEmptyState`, `AppLoadingIndicator`, `AppErrorState`, `AppConfirmDialog`.

---

## 3. Mandatory UI States for Every Screen
Every feature screen must explicitly handle:
1. **Loading State**: Skeleton placeholders or centered progress indicator with Arabic label (`جاري التحميل...`).
2. **Empty State**: Helpful icon, clear explanation, and a direct CTA (e.g., `استيراد ملف إكسل`).
3. **Error State**: Plain-language Arabic error message + `إعادة المحاولة` button (no raw stack traces).
4. **Confirmation Gates**: Destructive or irreversible actions—especially **Confirm & Start Sending**—must show a modal summary (channel, recipient count, excluded count, sample message) requiring explicit confirmation.

---

## 4. Navigation & Responsive Android Layout
- **Top-Level Destinations** (NavigationBar for phones, NavigationRail for large Android tablets):
  1. `لوحة التحكم` (Dashboard)
  2. `استيراد إكسل` (Excel Import)
  3. `العملاء والديون` (Customers & Debts)
  4. `الحملات والتقارير` (Campaigns & Reports)
  5. `الإعدادات` (Settings)
- **Touch Targets & Accessibility**: Minimum `48x48 dp` tap targets, semantic labels on icon buttons, sufficient contrast ratios (WCAG AA >= 4.5:1 for normal text).
- **Phone & Amount Formatting**:
  - Display phone numbers LTR with spaces/prefix clarity, while keeping labels RTL.
  - Display amounts with clear thousand separators and currency label (e.g., `15,000 ر.ي`).
