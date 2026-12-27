import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class PickedAttachment {
  const PickedAttachment({required this.fileName, required this.bytes});

  final String fileName;
  final List<int> bytes;
}

abstract interface class AttachmentFilePicker {
  Future<PickedAttachment?> pick();
}

class DeviceAttachmentFilePicker implements AttachmentFilePicker {
  const DeviceAttachmentFilePicker();

  @override
  Future<PickedAttachment?> pick() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Choose attachment');
    if (file == null) return null;
    return PickedAttachment(
      fileName: file.name,
      bytes: await file.readAsBytes(),
    );
  }
}

abstract interface class AttachmentUrlOpener {
  Future<bool> open(String url);
}

class ExternalAttachmentUrlOpener implements AttachmentUrlOpener {
  const ExternalAttachmentUrlOpener();

  @override
  Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

final attachmentFilePickerProvider = Provider<AttachmentFilePicker>(
  (ref) => const DeviceAttachmentFilePicker(),
);

final attachmentUrlOpenerProvider = Provider<AttachmentUrlOpener>(
  (ref) => const ExternalAttachmentUrlOpener(),
);
