import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Whether [file] really is a sound: not an error page, not cut off at the start
/// and not empty. Knows MP3, Ogg and WebM.
Future<bool> isPlayableAudioFile(File file, {int minBytes = 20 * 1024}) async {
  if (await file.length() < minBytes) return false;
  final reader = await file.open();
  try {
    var bytes = await reader.read(min(await file.length(), 256 * 1024));
    if (_startsWith(bytes, const [0x1A, 0x45, 0xDF, 0xA3])) return true;
    if (_startsWith(bytes, const [0x4F, 0x67, 0x67, 0x53])) return true;
    // Cover pictures in front of the sound can be larger than what was read.
    final tag = _tagLength(bytes);
    if (tag > 0) {
      await reader.setPosition(tag);
      bytes = await reader.read(64 * 1024);
    }
    return hasMpegFrames(bytes);
  } finally {
    await reader.close();
  }
}

bool _startsWith(Uint8List bytes, List<int> prefix) =>
    bytes.length >= prefix.length &&
    [for (final (i, byte) in prefix.indexed) bytes[i] == byte]
        .every((ok) => ok);

/// Length of an ID3v2 tag, 0 without one.
int _tagLength(Uint8List bytes) {
  if (bytes.length < 10 || !_startsWith(bytes, const [0x49, 0x44, 0x33])) {
    return 0;
  }
  return 10 +
      ((bytes[6] & 0x7F) << 21 |
          (bytes[7] & 0x7F) << 14 |
          (bytes[8] & 0x7F) << 7 |
          (bytes[9] & 0x7F));
}

const _bitRates1 = [
  0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, //
];
const _bitRates2 = [
  0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, //
];
const _sampleRates = {
  3: [44100, 48000, 32000], // MPEG 1
  2: [22050, 24000, 16000], // MPEG 2
  0: [11025, 12000, 8000], // MPEG 2.5
};

/// Finds five MPEG layer III frames in a row, each exactly where the one before
/// says it ends. Random data does not have that.
bool hasMpegFrames(Uint8List bytes) {
  for (var start = 0; start < min(bytes.length, 8 * 1024); start++) {
    var offset = start;
    var frames = 0;
    while (frames < 5) {
      final length = _frameLength(bytes, offset);
      if (length == null) break;
      offset += length;
      frames++;
    }
    if (frames == 5) return true;
  }
  return false;
}

int? _frameLength(Uint8List bytes, int offset) {
  if (offset + 4 > bytes.length) return null;
  if (bytes[offset] != 0xFF || bytes[offset + 1] & 0xE0 != 0xE0) return null;
  final version = bytes[offset + 1] >> 3 & 3;
  final layer = bytes[offset + 1] >> 1 & 3;
  final bitRateIndex = bytes[offset + 2] >> 4;
  final sampleRateIndex = bytes[offset + 2] >> 2 & 3;
  final rates = _sampleRates[version];
  if (rates == null || layer != 1) return null;
  if (bitRateIndex == 0 || bitRateIndex == 15 || sampleRateIndex == 3) {
    return null;
  }
  final isVersion1 = version == 3;
  final kbps = (isVersion1 ? _bitRates1 : _bitRates2)[bitRateIndex];
  final padding = bytes[offset + 2] >> 1 & 1;
  return (isVersion1 ? 144000 : 72000) * kbps ~/ rates[sampleRateIndex] +
      padding;
}
