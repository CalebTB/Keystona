import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/presenters/contact_form_values.dart';
import 'package:keystona/features/emergency/presenters/contact_limits.dart';
import 'package:keystona/features/emergency/presenters/contact_list_view.dart';
import 'package:keystona/features/emergency/presenters/contact_presenter.dart';

import 'contacts_harness.dart';

void main() {
  group('naming (D10)', () {
    test('title is the company when there is one, else the name', () {
      expect(ContactPresenter.title(contact('a')), 'J&R Plumbing');
      expect(
        ContactPresenter.title(contact('b', name: 'Dana', company: null)),
        'Dana',
      );
    });

    test('person is the name only when a company is present', () {
      expect(ContactPresenter.person(contact('a')), 'Rob Jenkins');
      expect(
        ContactPresenter.person(contact('b', name: 'Dana', company: null)),
        isNull,
      );
      expect(
        ContactPresenter.person(contact('c', name: 'Acme', company: 'Acme')),
        isNull,
      );
    });

    test('initials', () {
      expect(ContactPresenter.initials('J&R Plumbing'), 'JR');
      expect(ContactPresenter.initials('Summit Heating & Air'), 'SH');
      expect(ContactPresenter.initials('Dana'), 'D');
    });

    test('meta line uses hours, then the person to ask for', () {
      expect(
        ContactPresenter.meta(contact('a')),
        'PLUMBER · ASK FOR ROB JENKINS',
      );
      expect(
        ContactPresenter.meta(contact('b', hours: 'Mon-Fri 7-5')),
        'PLUMBER · MON-FRI 7-5',
      );
    });
  });

  group('form values', () {
    test('a person makes NAME the company', () {
      const v = ContactFormValues(
        name: 'Ridgeline Electric',
        person: 'Ann',
        phone: '2565550100',
      );
      final data = v.toData();
      expect(data['company_name'], 'Ridgeline Electric');
      expect(data['name'], 'Ann');
    });

    test('no person keeps NAME in name and clears the company', () {
      const v = ContactFormValues(name: 'Dana', phone: '2565550100');
      final data = v.toData();
      expect(data['name'], 'Dana');
      expect(data['company_name'], isNull);
    });

    test('editing an old row round-trips', () {
      final c = contact('a');
      final back = ContactFormValues.from(c).toData();
      expect(back['name'], c.name);
      expect(back['company_name'], c.companyName);
    });

    test('phone validity', () {
      bool ok(String p) => ContactFormValues(name: 'x', phone: p).canSave;
      expect(ok('(256) 555-0100'), isTrue);
      expect(ok('256555017'), isFalse);
      expect(ok('1 256 555 0100'), isTrue);
      expect(ok('+44 20 7946 0958'), isTrue);
      expect(ok(''), isFalse);
    });

    test('categories outside the chips light up Other', () {
      expect(ContactCategoryChips.isSelected('other', 'roofer'), isTrue);
      expect(ContactCategoryChips.isSelected('plumber', 'roofer'), isFalse);
      expect(ContactCategoryChips.isSelected('plumber', 'plumber'), isTrue);
    });
  });

  group('list view', () {
    final all = sampleContacts();

    test('splits pinned and the rest', () {
      final v = ContactListView.build(all, filter: ContactFilter.all, query: '');
      expect(v.pinned.length, 2);
      expect(v.rest.length, 4);
    });

    test('filter and search', () {
      expect(
        ContactListView.build(all, filter: ContactFilter.hvac, query: '')
            .rest
            .single
            .id,
        'sh',
      );
      expect(
        ContactListView.build(all, filter: ContactFilter.all, query: 'ridge')
            .pinned
            .single
            .id,
        're',
      );
      expect(
        ContactListView.build(all, filter: ContactFilter.all, query: 'zzz')
            .isEmpty,
        isTrue,
      );
    });
  });

  test('free limits', () {
    expect(ContactLimits.canAdd(count: 9, premium: false), isTrue);
    expect(ContactLimits.canAdd(count: 10, premium: false), isFalse);
    expect(ContactLimits.canAdd(count: 99, premium: true), isTrue);
    expect(ContactLimits.canPin(pinned: 3, premium: false), isFalse);
    expect(ContactLimits.canPin(pinned: 3, premium: true), isTrue);
  });
}
