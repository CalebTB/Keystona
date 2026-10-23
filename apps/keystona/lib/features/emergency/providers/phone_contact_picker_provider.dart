import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/phone_contact_picker.dart';

part 'phone_contact_picker_provider.g.dart';

/// The phone address-book reader; tests override it with a fake.
@riverpod
PhoneContactPicker phoneContactPicker(Ref ref) =>
    const FlutterPhoneContactPicker();
