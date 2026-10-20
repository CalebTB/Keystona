import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keystona/features/home_profile/forms/scan_reading.dart';
import 'package:keystona/features/home_profile/forms/system_form_controller.dart';
import 'package:keystona/features/home_profile/models/appliance_specs.dart';
import 'package:keystona/features/home_profile/models/scan_prefill.dart';
import 'package:keystona/services/label_scanner_service.dart';

/// The response shipped before the structured fields existed.
const Map<String, dynamic> oldShape = {
  'brand': 'Northline',
  'modelNumber': 'NF95-080B',
  'serialNumber': '2103A47719',
  'name': 'Furnace',
  'manufactureDate': '2021-03',
  'estimatedYear': 2021.0,
  'category': 'hvac',
  'estimatedLifespanYears': 20.0,
  'estimatedReplacementCostUsd': 4500,
  'notes': '80,000 BTU natural gas.',
};

/// The response of the structured function, for a system.
const Map<String, dynamic> newSystem = {
  ...oldShape,
  'labelFound': true,
  'confidence': {
    'brand': 'high',
    'modelNumber': 'medium',
    'serialNumber': 'low',
    'manufactureDate': null,
  },
  'fuelType': 'Natural gas',
  'outputLabel': '80,000 BTU',
  'filterSize': '16x25x1',
  'specifications': {'Voltage': '120V', 'Amperage': '9.8A'},
};

/// The response of the structured function, for an appliance.
const Map<String, dynamic> newAppliance = {
  'labelFound': true,
  'brand': 'Halden',
  'modelNumber': 'HW45-FL2',
  'serialNumber': 'HL3390218K',
  'name': 'Washer',
  'manufactureDate': '2019',
  'estimatedYear': 2019,
  'category': 'laundry',
  'estimatedLifespanYears': 11,
  'estimatedReplacementCostUsd': 800,
  'notes': 'Capacity: 4.5 cu ft',
  'confidence': {
    'brand': 'high',
    'modelNumber': 'high',
    'serialNumber': 'high',
    'manufactureDate': 'low',
  },
  'applianceType': 'Front-load',
  'capacity': '4.5 cu ft',
  'energyStar': true,
  'specifications': {'Spin speed': '1300 RPM', 'Hookup': 'Electric'},
};

ScanPrefill prefill(Map<String, dynamic> json, {ScanKind? kind}) => ScanPrefill(
  kind: kind ?? ScanKind.system,
  photo: XFile('label.jpg'),
  result: LabelScanResult.fromJson(json),
);

void main() {
  group('LabelScanResult.fromJson', () {
    test('the old response shape still reads, with the new fields empty', () {
      final r = LabelScanResult.fromJson(oldShape);
      expect(r.brand, 'Northline');
      expect(r.estimatedYear, 2021);
      expect(r.estimatedLifespanYears, 20);
      expect(r.labelFound, isTrue);
      expect(r.confidence.brandLow, isFalse);
      expect(r.fuelType, isNull);
      expect(r.energyStar, isNull);
      expect(r.specifications, isEmpty);
      expect(r.isEmpty, isFalse);
      expect(r.fieldCount, 7);
    });

    test('the system response carries confidence, fuel, output, filter', () {
      final r = LabelScanResult.fromJson(newSystem);
      expect(r.fuelType, 'Natural gas');
      expect(r.outputLabel, '80,000 BTU');
      expect(r.filterSize, '16x25x1');
      expect(r.confidence.brand, ScanConfidenceLevel.high);
      expect(r.confidence.modelNumber, ScanConfidenceLevel.medium);
      expect(r.confidence.serialLow, isTrue);
      expect(r.confidence.manufactureDate, isNull);
      expect(r.specifications, {'Voltage': '120V', 'Amperage': '9.8A'});
      expect(r.fieldCount, 10);
    });

    test('the appliance response carries type, capacity, Energy Star', () {
      final r = LabelScanResult.fromJson(newAppliance);
      expect(r.applianceType, 'Front-load');
      expect(r.capacity, '4.5 cu ft');
      expect(r.energyStar, isTrue);
      expect(r.confidence.dateLow, isTrue);
      expect(r.fieldCount, 10);
    });

    test('labelFound false is empty even with other fields present', () {
      final r = LabelScanResult.fromJson({'labelFound': false, 'brand': 'X'});
      expect(r.labelFound, isFalse);
      expect(r.isEmpty, isTrue);
    });

    test('the function\'s "no label" answer (everything null) is empty', () {
      final r = LabelScanResult.fromJson({
        'labelFound': false,
        'brand': null,
        'confidence': null,
        'specifications': null,
        'fuelType': null,
      });
      expect(r.isEmpty, isTrue);
      expect(r.fieldCount, 0);
    });

    test('wrong types are ignored, not thrown', () {
      final r = LabelScanResult.fromJson({
        'brand': 7,
        'estimatedLifespanYears': '13',
        'energyStar': 'yes',
        'confidence': 'high',
        'specifications': ['a'],
        'fuelType': '  ',
      });
      expect(r.brand, isNull);
      expect(r.estimatedLifespanYears, isNull);
      expect(r.energyStar, isNull);
      expect(r.confidence.brand, isNull);
      expect(r.specifications, isEmpty);
      expect(r.fuelType, isNull);
    });

    test('specification values that are not text are dropped', () {
      final r = LabelScanResult.fromJson({
        'specifications': {'A': 'x', 'B': 3, 'C': ' ', 'D': null},
      });
      expect(r.specifications, {'A': 'x'});
    });
  });

  group('ScanFields', () {
    test('an old response gives no specs and nothing to check', () {
      final f = ScanFields.fromResult(LabelScanResult.fromJson(oldShape));
      expect(f.hasSpecs, isFalse);
      expect(f.check, isEmpty);
      expect(f.count, 5);
    });

    test('a structured response gives fuel, output, filter and low flags', () {
      final f = ScanFields.fromResult(LabelScanResult.fromJson(newSystem));
      expect(
        (f.fuel, f.output, f.filter),
        ('Natural gas', '80,000 BTU', '16x25x1'),
      );
      expect(f.check, {ScanCheck.serial});
      expect(f.count, 8);
    });
  });

  group('system form from a structured scan', () {
    test('fuel, output and filter fill in, wear the edge and save', () {
      final f = SystemFormController(prefill: prefill(newSystem));
      expect(f.fuel.text, 'Natural gas');
      expect(f.output.text, '80,000 BTU');
      expect(f.filter.text, '16x25x1');
      expect(f.showScanSpecs, isTrue);
      expect(f.fuelFromScan(), isTrue);
      expect(f.toRow()['specifications'], {
        SystemFormController.specFuel: 'Natural gas',
        SystemFormController.specOutput: '80,000 BTU',
        SystemFormController.specFilter: '16x25x1',
      });
      f.fuel.text = 'Propane';
      expect(f.fuelFromScan(), isFalse);
      f.dispose();
    });

    test(
      'a low-confidence field is filled but has no edge and asks to be checked',
      () {
        final f = SystemFormController(prefill: prefill(newSystem));
        expect(f.serial.text, '2103A47719');
        expect(f.serialFromScan(), isFalse);
        expect(f.serialNeedsCheck(), isTrue);
        expect(f.brandFromScan(), isTrue);
        expect(f.brandNeedsCheck(), isFalse);
        f.serial.text = 'fixed';
        expect(f.serialNeedsCheck(), isFalse);
        f.dispose();
      },
    );

    test('a low-confidence date marks month and year to check, no edge', () {
      final json = {
        ...newSystem,
        'confidence': {'manufactureDate': 'low'},
      };
      final f = SystemFormController(prefill: prefill(json));
      expect((f.month, f.year), (3, 2021));
      expect(f.monthFromScan(), isFalse);
      expect(f.yearFromScan(), isFalse);
      expect(f.dateNeedsCheck(), isTrue);
      f.setYear(2020);
      f.setMonth(5);
      expect(f.dateNeedsCheck(), isFalse);
      f.dispose();
    });

    test(
      'an old response saves no specifications and shows no spec fields',
      () {
        final f = SystemFormController(prefill: prefill(oldShape));
        expect(f.showScanSpecs, isFalse);
        expect(f.toRow().containsKey('specifications'), isFalse);
        f.dispose();
      },
    );

    test('typing by hand never shows the scan specs', () {
      final f = SystemFormController();
      expect(f.showScanSpecs, isFalse);
      f.dispose();
    });
  });

  group('ApplianceSpecs.fromScan', () {
    test('structured fields win over the notes lines', () {
      final s = ApplianceSpecs.fromScan(
        type: 'front-load',
        capacity: '4.8 cu ft',
        energyStar: false,
        notes: 'Capacity: 4.5 cu ft\nType: Top-load\nEnergy Star: Yes',
      );
      expect(s.type, 'Front-load');
      expect(s.capacity, '4.8 cu ft');
      expect(s.energyStar, isFalse);
    });

    test('with no structured fields it reads the notes, as before', () {
      final s = ApplianceSpecs.fromScan(
        notes: 'Capacity: 4.5 cu ft\nType: Front-load\nEnergy Star: Yes',
      );
      expect(
        (s.capacity, s.type, s.energyStar),
        ('4.5 cu ft', 'Front-load', true),
      );
    });

    test('other facts supply spin speed and hookup', () {
      final s = ApplianceSpecs.fromScan(
        specifications: {'Spin speed': '1300 RPM', 'Hookup': 'Electric'},
      );
      expect((s.spinSpeed, s.hookup), ('1300 RPM', 'Electric'));
    });

    test('a type that is not a washer type is kept as read', () {
      expect(ApplianceSpecs.fromScan(type: 'French door').type, 'French door');
    });
  });
}
