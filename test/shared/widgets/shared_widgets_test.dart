import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/app/app.dart';
import 'package:debt_reminder/app/router/app_router.dart';
import 'package:debt_reminder/app/router/app_routes.dart';
import 'package:debt_reminder/app/theme/app_color_scheme.dart';
import 'package:debt_reminder/app/theme/app_theme.dart';
import 'package:debt_reminder/l10n/app_localizations.dart';
import 'package:debt_reminder/shared/widgets/app_card.dart';
import 'package:debt_reminder/shared/widgets/app_confirm_dialog.dart';
import 'package:debt_reminder/shared/widgets/app_empty_state.dart';
import 'package:debt_reminder/shared/widgets/app_error_state.dart';
import 'package:debt_reminder/shared/widgets/app_loading_indicator.dart';
import 'package:debt_reminder/shared/widgets/app_primary_button.dart';
import 'package:debt_reminder/shared/widgets/app_secondary_button.dart';
import 'package:debt_reminder/shared/widgets/app_section_header.dart';
import 'package:debt_reminder/shared/widgets/app_status_badge.dart';
import 'package:debt_reminder/shared/widgets/app_text_field.dart';

Widget _wrapWithLocalizedApp(
  Widget child, {
  Locale locale = const Locale('ar'),
  ThemeData? theme,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: theme ?? AppTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('Shared RTL UI Kit', () {
    testWidgets(
      'AppPrimaryButton handles active, disabled, and loading states',
      (tester) async {
        var taps = 0;

        await tester.pumpWidget(
          _wrapWithLocalizedApp(
            Column(
              children: [
                AppPrimaryButton(label: 'حفظ', onPressed: () => taps++),
                const AppPrimaryButton(label: 'معطل'),
                AppPrimaryButton(
                  label: 'تحميل',
                  isLoading: true,
                  onPressed: () => taps++,
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getSize(find.widgetWithText(FilledButton, 'حفظ')).height,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(find.text('حفظ'));
        await tester.tap(find.text('معطل'));
        await tester.tap(find.text('تحميل'));
        await tester.pump();

        expect(taps, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'AppSecondaryButton handles active, loading, and destructive states',
      (tester) async {
        var taps = 0;

        await tester.pumpWidget(
          _wrapWithLocalizedApp(
            Column(
              children: [
                AppSecondaryButton(label: 'إلغاء', onPressed: () => taps++),
                AppSecondaryButton(
                  label: 'حذف',
                  isDestructive: true,
                  isLoading: true,
                  onPressed: () => taps++,
                ),
              ],
            ),
          ),
        );

        await tester.tap(find.text('إلغاء'));
        await tester.tap(find.text('حذف'));
        await tester.pump();

        expect(taps, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets('AppTextField preserves RTL layout and LTR phone direction', (
      tester,
    ) async {
      String? captured;

      await tester.pumpWidget(
        _wrapWithLocalizedApp(
          AppTextField(
            labelText: 'رقم الهاتف',
            hintText: '+967771234567',
            textDirection: TextDirection.ltr,
            onChanged: (value) => captured = value,
          ),
        ),
      );

      expect(
        Directionality.of(tester.element(find.byType(AppTextField))),
        TextDirection.rtl,
      );
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.textDirection, TextDirection.ltr);

      await tester.enterText(find.byType(AppTextField), '+967771234567');
      expect(captured, '+967771234567');
    });

    testWidgets('AppCard and AppSectionHeader render in RTL and handle tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithLocalizedApp(
          Column(
            children: [
              AppSectionHeader(
                title: 'ملخص',
                subtitle: 'وصف فرعي',
                action: TextButton(
                  onPressed: () {},
                  child: const Text('عرض الكل'),
                ),
              ),
              AppCard(
                onTap: () => tapped = true,
                child: const Text('محتوى البطاقة'),
              ),
            ],
          ),
        ),
      );

      expect(find.text('ملخص'), findsOneWidget);
      expect(find.text('وصف فرعي'), findsOneWidget);
      expect(find.text('عرض الكل'), findsOneWidget);

      await tester.tap(find.text('محتوى البطاقة'));
      expect(tapped, isTrue);
    });

    testWidgets('AppStatusBadge maps semantic tones from theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithLocalizedApp(
          const Wrap(
            children: [
              AppStatusBadge(label: 'تم التسليم', tone: AppStatusTone.success),
              AppStatusBadge(label: 'معلق', tone: AppStatusTone.warning),
              AppStatusBadge(label: 'فشل', tone: AppStatusTone.error),
              AppStatusBadge(label: 'جارٍ', tone: AppStatusTone.info),
              AppStatusBadge(label: 'مسودة', tone: AppStatusTone.neutral),
            ],
          ),
        ),
      );

      final successContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('تم التسليم'),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = successContainer.decoration as BoxDecoration;
      expect(decoration.color, AppSemanticColors.light.successContainer);
    });

    testWidgets('State widgets use localized defaults in Arabic and English', (
      tester,
    ) async {
      var retried = false;
      var emptyAction = false;

      await tester.pumpWidget(
        _wrapWithLocalizedApp(
          Column(
            children: [
              const AppLoadingIndicator(),
              AppEmptyState(
                actionLabel: 'استيراد',
                onAction: () => emptyAction = true,
              ),
              AppErrorState(onRetry: () => retried = true),
            ],
          ),
        ),
      );

      expect(find.text('جاري التحميل...'), findsOneWidget);
      expect(find.text('لا توجد بيانات حالياً'), findsOneWidget);
      expect(
        find.text('حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.'),
        findsOneWidget,
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('استيراد'));
      await tester.tap(find.text('إعادة المحاولة'));
      expect(emptyAction, isTrue);
      expect(retried, isTrue);

      await tester.pumpWidget(
        _wrapWithLocalizedApp(
          const AppLoadingIndicator(),
          locale: const Locale('en'),
        ),
      );
      expect(find.text('Loading...'), findsOneWidget);
    });

    testWidgets(
      'AppConfirmDialog returns true on confirm and false on cancel',
      (tester) async {
        bool? result;

        await tester.pumpWidget(
          _wrapWithLocalizedApp(
            Builder(
              builder: (context) => FilledButton(
                onPressed: () async {
                  result = await AppConfirmDialog.show(
                    context,
                    title: 'تأكيد',
                    message: 'هل أنت متأكد؟',
                  );
                },
                child: const Text('فتح'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('فتح'));
        await tester.pumpAndSettle();
        expect(find.text('تأكيد'), findsNWidgets(2));
        await tester.tap(find.text('إلغاء'));
        await tester.pumpAndSettle();
        expect(result, isFalse);

        await tester.tap(find.text('فتح'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'تأكيد'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      },
    );

    testWidgets('DesignSystemPreviewScreen showcases themes, RTL, and dialog', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      container
          .read(appRouterProvider)
          .goNamed(AppRoutes.designSystemPreviewName);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('معاينة نظام التصميم'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('داكن'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(appThemeModeProvider), ThemeMode.dark);

      final showDialogFinder = find.text('عرض نافذة التأكيد');
      await tester.scrollUntilVisible(
        showDialogFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(showDialogFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('تأكيد إرسال الحملة'), findsOneWidget);
      await tester.tap(find.text('بدء الإرسال'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('تم تأكيد الإجراء'), findsOneWidget);
    });
  });
}
