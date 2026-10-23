import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/services/insurance_form_controller.dart';

import '../support/insurance_fixtures.dart';

void main() {
  late InsuranceFormController form;

  setUp(() => form = InsuranceFormController());
  tearDown(() => form.dispose());

  test('save needs company, policy number and a real renewal date', () {
    expect(form.isReady, isFalse);
    form.carrier.text = 'Statewide Mutual';
    form.policyNumber.text = 'FL-0912-334';
    expect(form.isReady, isFalse);
    form.renews.text = '04 / 18 / 2027';
    expect(form.isReady, isTrue);
  });

  test('an impossible date is not ready', () {
    form
      ..carrier.text = 'A'
      ..policyNumber.text = '1'
      ..renews.text = '02 / 31 / 2027';
    expect(form.renewalDate, isNull);
    expect(form.renewsInvalid, isTrue);
    expect(form.isReady, isFalse);
  });

  test('a date typed without spaces still parses', () {
    expect(InsuranceFormController.parseDate('04/18/2027'), DateTime(2027, 4, 18));
    expect(InsuranceFormController.parseDate('04182027'), DateTime(2027, 4, 18));
    expect(InsuranceFormController.parseDate('04/18/27'), isNull);
  });

  test('amounts accept dollars and commas, reject words', () {
    expect(InsuranceFormController.parseAmount('\$250,000'), 250000);
    expect(InsuranceFormController.parseAmount(''), isNull);
    form
      ..carrier.text = 'A'
      ..policyNumber.text = '1'
      ..renews.text = '04 / 18 / 2027'
      ..coverage.text = 'lots';
    expect(form.isReady, isFalse);
  });

  test('columns carry frequency, reminder and null for empty fields', () {
    form
      ..carrier.text = ' Oakline '
      ..policyNumber.text = 'OHW-1'
      ..renews.text = '06 / 30 / 2027'
      ..premium.text = '54'
      ..setKind('home_warranty')
      ..setFrequency('monthly')
      ..setReminder(60);
    final c = form.toColumns();
    expect(c['carrier'], 'Oakline');
    expect(c['policy_type'], 'home_warranty');
    expect(c['premium_annual'], 54);
    expect(c['premium_frequency'], 'monthly');
    expect(c['renewal_reminder_days'], 60);
    expect(c['expiration_date'], '2027-06-30');
    expect(c['claims_phone'], isNull);
    expect(c['coverage_amount'], isNull);
  });

  test('a new policy defaults to homeowners, yearly, 30 days', () {
    expect(form.kind, 'homeowners');
    expect(form.frequency, 'yearly');
    expect(form.reminderDays, 30);
  });

  test('editing prefills every field', () {
    final edit = InsuranceFormController(
      existing: policy(frequency: 'monthly', premium: 54),
    );
    addTearDown(edit.dispose);
    expect(edit.carrier.text, 'Statewide Mutual');
    expect(edit.premium.text, '54');
    expect(edit.frequency, 'monthly');
    expect(edit.isReady, isTrue);
  });
}
