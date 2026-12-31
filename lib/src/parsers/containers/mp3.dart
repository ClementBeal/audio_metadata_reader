import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/src/metadata/base.dart';
import 'package:audio_metadata_reader/src/parsers/containers/ape.dart';
import 'package:audio_metadata_reader/src/parsers/tags/id3v1.dart';
import 'package:audio_metadata_reader/src/parsers/tags/id3v2.dart';
import 'package:audio_metadata_reader/src/parsers/tags/tag_parser.dart';
import 'package:audio_metadata_reader/src/utils/bit_manipulator.dart';
import 'package:audio_metadata_reader/src/utils/buffer.dart';

/// Container-level parser for MP3 files.
///
/// Protocol section: leading ID3v2 tags and the first MPEG audio frame.
///
/// Bytes: ID3v2 header 0..9
/// Layout:
/// ```text
/// 4944 33VV RRFF SSSS SSSS
/// ```
/// Meaning:
/// - `49 44 33`: the ASCII `ID3` tag marker.
/// - `VV`, `RR`: ID3v2 major and revision versions.
/// - `FF`: flags. In ID3v2.4, bit 4 declares a 10-byte footer.
/// - `SS SS SS SS`: 28-bit sync-safe tag size, big-endian; the high bit of
///   every byte is zero. This size excludes the 10-byte header and footer.
///
/// Bytes: MPEG audio frame header 0..3
/// Layout:
/// ```text
/// 11111111 111VVVLL BBBBSSPP CCCCCCCC
/// ```
/// Meaning:
/// - leading `1` bits: the 11-bit MPEG frame sync word;
/// - `VVV`, `LL`, `BBBB`, `SS`: MPEG version, layer, bitrate and sample-rate
///   indices used to derive audio properties.
///
/// Constraints:
/// - a leading ID3v2 tag is parsed for metadata; additional consecutive tags
///   are skipped because this parser has no metadata-merging policy for them;
/// - malformed additional tag sizes stop the skip and fall back to MPEG frame
///   resynchronisation, rather than seeking past the end of the file.
///
/// MP3 metadata is usually stored in ID3 tags, but finding those tags is a
/// responsibility of the MP3 container, not of the individual tag parsers:
/// - ID3v2, when present, starts at the beginning of the file.
/// - ID3v1, when present, occupies the last 128 bytes of the file.
///
/// The tag parsers receive the same [RandomAccessFile] positioned at the start
/// of the tag they must parse. This avoids loading the whole tag in memory,
/// which matters for large ID3v2 tags containing embedded pictures.
class MP3Parser extends TagParser<Mp3Metadata> {
  MP3Parser({super.fetchImage = false});

  @override
  Mp3Metadata parse(RandomAccessFile reader) {
    late final Mp3Metadata metadata;

    if (hasID3v2Tag(reader)) {
      final audioStartOffset = _getLeadingID3v2TotalSize(reader);
      reader.setPositionSync(0);
      metadata = ID3v2Parser(fetchImage: fetchImage).parse(reader);
      _parseAudioFrames(reader, metadata, audioStartOffset);
    } else if (hasID3v1Tag(reader)) {
      reader.setPositionSync(reader.lengthSync() - 128);
      metadata = ID3v1Parser(fetchImage: fetchImage).parse(reader);
      _parseAudioFrames(reader, metadata, 0);
    } else {
      // ID3 is optional. A valid MP3 may contain only MPEG audio frames, as do
      // files produced by some mobile recorders and media importers.
      metadata = Mp3Metadata();
      _parseAudioFrames(reader, metadata, 0);

      if (metadata.samplerate == null) {
        throw StateError("No MPEG audio frame found in this MP3 file");
      }
    }

    _mergeApeMetadata(reader, metadata);
    return metadata;
  }

  /// Merge an optional trailing APEv2 tag into the MP3 metadata.
  ///
  /// MP3 files in the wild can carry ID3v2 at the beginning and APEv2 at the
  /// end. ID3v2 is treated as the primary source for overlapping fields; APEv2
  /// fills missing values and contributes fields such as ReplayGain/pictures.
  void _mergeApeMetadata(
    RandomAccessFile reader,
    Mp3Metadata metadata,
  ) {
    if (!ApeParser.canUserParser(reader)) {
      return;
    }

    final ape = ApeParser(fetchImage: fetchImage).parse(reader);

    metadata.album ??= ape.album;
    metadata.leadPerformer ??= ape.artist;
    metadata.songName ??= ape.title;
    metadata.lyric ??= ape.lyric;
    metadata.languages ??= ape.language.firstOrNull;
    metadata.trackNumber ??= ape.trackNumber;
    metadata.trackTotal ??= ape.trackTotal;
    metadata.discNumber ??= ape.discNumber;
    metadata.totalDics ??= ape.discTotal;
    metadata.year ??= ape.date?.year;
    metadata.bitrate ??= ape.bitrate;
    metadata.samplerate ??= ape.sampleRate;
    metadata.duration ??= ape.duration;

    for (final genre in ape.genres) {
      if (!metadata.genres.contains(genre)) {
        metadata.genres.add(genre);
      }
    }

    metadata.pictures.addAll(ape.pictures);

    for (final entry in ape.unknowns.entries) {
      metadata.customMetadata.putIfAbsent(entry.key, () => entry.value);
    }
  }

  /// Returns true when this file has an ID3 tag that this MP3 parser can use.
  static bool canUserParser(RandomAccessFile reader) {
    return hasID3v2Tag(reader) ||
        hasID3v1Tag(reader) ||
        hasMpegAudioFrame(reader);
  }

  /// Returns true when the file starts with a valid MPEG audio frame. This is
  /// intentionally independent from ID3 detection: metadata tags are optional
  /// in an MP3 container.
  ///
  /// Keep this probe constant-cost. [readMetadata] calls every format detector
  /// in sequence, so reading a large prefix here would slow down unrelated
  /// files. The full bounded scan remains in [_findFirstMp3Frame], once this
  /// cheap probe has selected the MP3 parser.
  static bool hasMpegAudioFrame(RandomAccessFile reader) {
    final fileLength = reader.lengthSync();
    if (fileLength < 4) {
      return false;
    }

    reader.setPositionSync(0);
    final bytes = reader.readSync(4);
    final word =
        (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3];

    return _isValidFrameHeader(word);
  }

  /// ID3v2 tags are identified by the "ID3" marker in the first 3 bytes.
  static bool hasID3v2Tag(RandomAccessFile reader) {
    if (reader.lengthSync() < 10) {
      return false;
    }

    reader.setPositionSync(0);
    final headerBytes = reader.readSync(3);
    final tagIdentity = String.fromCharCodes(headerBytes);

    return tagIdentity == "ID3";
  }

  /// ID3v1 tags are identified by the "TAG" marker 128 bytes before EOF.
  static bool hasID3v1Tag(RandomAccessFile reader) {
    if (reader.lengthSync() < 128) {
      return false;
    }

    reader.setPositionSync(reader.lengthSync() - 128);
    final headerBytes = reader.readSync(3);
    final tagIdentity = String.fromCharCodes(headerBytes);

    return tagIdentity == "TAG";
  }

  /// Returns the offset where MPEG audio begins after consecutive ID3v2 tags.
  ///
  /// Some tag editors prepend a replacement ID3v2 tag instead of replacing
  /// the old one. We parse the first tag as the metadata source, then jump
  /// across each following well-formed tag. This avoids treating an embedded
  /// image or text frame as a byte-by-byte MPEG resynchronisation region.
  int _getLeadingID3v2TotalSize(RandomAccessFile reader) {
    const id3v2HeaderSize = 10;
    const id3v2FooterSize = 10;
    final fileLength = reader.lengthSync();

    // [parse] reached this method only after checking the first three bytes
    // for `ID3`. Preserve the existing first-tag behavior even if the tag is
    // malformed; validation is only needed for optional following tags.
    reader.setPositionSync(0);
    final firstHeader = reader.readSync(id3v2HeaderSize);
    var offset = id3v2HeaderSize +
        _getID3v2TagSize(firstHeader) +
        (_hasID3v2Footer(firstHeader) ? id3v2FooterSize : 0);

    while (offset <= fileLength - id3v2HeaderSize) {
      reader.setPositionSync(offset);
      final header = reader.readSync(id3v2HeaderSize);

      if (!_isValidID3v2Header(header)) {
        break;
      }

      final tagSize = _getID3v2TagSize(header);
      final footerSize = _hasID3v2Footer(header) ? id3v2FooterSize : 0;
      final totalTagSize = id3v2HeaderSize + tagSize + footerSize;

      if (totalTagSize > fileLength - offset) {
        // Do not seek beyond EOF while looking for optional subsequent tags.
        break;
      }

      offset += totalTagSize;
    }

    return offset;
  }

  static bool _isValidID3v2Header(Uint8List header) {
    return header[0] == 0x49 &&
        header[1] == 0x44 &&
        header[2] == 0x33 &&
        header[6] & 0x80 == 0 &&
        header[7] & 0x80 == 0 &&
        header[8] & 0x80 == 0 &&
        header[9] & 0x80 == 0;
  }

  static int _getID3v2TagSize(Uint8List header) {
    return (header[9] & 0x7F) |
        ((header[8] & 0x7F) << 7) |
        ((header[7] & 0x7F) << 14) |
        ((header[6] & 0x7F) << 21);
  }

  static bool _hasID3v2Footer(Uint8List header) {
    // The footer-present flag only exists in ID3v2.4. It contributes a second
    // ten-byte structure after the tag payload and is excluded from tag size.
    return header[3] == 4 && (header[5] & 0x10) != 0;
  }

  /// Extract MPEG audio properties from the first valid frame.
  ///
  /// ID3 tags describe metadata, but bitrate, sample rate, and duration belong
  /// to the MP3 audio stream. We therefore do this work here, after the tag
  /// parser has filled the ID3 fields.
  void _parseAudioFrames(
    RandomAccessFile reader,
    Mp3Metadata metadata,
    int audioStartOffset,
  ) {
    final audio = readAudioProperties(reader, audioStartOffset);

    if (audio == null) {
      return;
    }

    metadata.samplerate = audio.sampleRate;
    metadata.bitrate = audio.bitrate;

    // The `TLEN` tag (a length written by some encoder or tagger) is often
    // rounded, or left from another version of the file: it is kept only when
    // the audio gives no duration.
    metadata.duration = audio.duration ?? metadata.duration;
  }

  /// Read the bitrate, sample rate and duration of the MPEG audio stream that
  /// starts at [startOffset] or after it, or null without any MPEG frame.
  static ({int? bitrate, int? sampleRate, Duration? duration})?
      readAudioProperties(RandomAccessFile reader, int startOffset) {
    final frame = _findFirstMp3Frame(reader, startOffset);
    if (frame == null) {
      return null;
    }

    return (
      bitrate: frame.bitrate,
      sampleRate: frame.sampleRate,
      duration: _readDuration(reader, frame),
    );
  }

  /// The duration of the audio that starts with the frame [first]. It comes
  /// from the first of these that is available:
  /// 1. the number of frames written in a `Xing` or `Info` header, which an
  ///    encoder puts inside the first frame;
  /// 2. for a constant bitrate, the size of the audio divided by the bitrate;
  /// 3. for a variable bitrate, the sum of all the frames.
  static Duration? _readDuration(RandomAccessFile reader, _Mp3Frame first) {
    final sampleRate = first.sampleRate;
    final samplesPerFrame = first.samplesPerFrame;
    final bitrate = first.bitrate;
    if (sampleRate == null || samplesPerFrame == null || bitrate == null) {
      return null;
    }

    // The header commonly sits shortly after the start of the first frame.
    // We scan a bounded window to keep parsing cheap on large files.
    reader.setPositionSync(first.offset);
    final possibleXingHeader = reader.readSync(1500);
    final xingOffset = _findXingOffset(possibleXingHeader);

    if (xingOffset != null && possibleXingHeader[xingOffset + 7] & 0x1 == 1) {
      final numberOfFrames = getUint32(
          possibleXingHeader.sublist(xingOffset + 8, xingOffset + 12));
      if (numberOfFrames > 0) {
        return _durationOf(numberOfFrames * samplesPerFrame, sampleRate);
      }
    }

    final audioEnd = _audioEndOffset(reader);
    if (_hasVariableBitrate(reader, first, audioEnd)) {
      final numberOfFrames = _countFrames(reader, first, audioEnd);
      return _durationOf(numberOfFrames * samplesPerFrame, sampleRate);
    }

    final audioBits = 8 * (audioEnd - first.offset);
    return _durationOf(audioBits, bitrate);
  }

  /// The time [count] samples (or bits) last at [perSecond] of them a second.
  static Duration _durationOf(int count, int perSecond) => Duration(
      microseconds: count * Duration.microsecondsPerSecond ~/ perSecond);

  /// Where the audio stops: before the ID3v1 and APEv2 tags of the file's end.
  /// An APEv2 tag can hold a cover, worth several seconds of audio.
  static int _audioEndOffset(RandomAccessFile reader) =>
      ApeParser.tagStartOffset(reader) ??
      reader.lengthSync() - (hasID3v1Tag(reader) ? 128 : 0);

  /// Whether the bitrate changes along the file. Nothing in a frame says so:
  /// the first frame is compared with one at each quarter of the audio.
  static bool _hasVariableBitrate(
    RandomAccessFile reader,
    _Mp3Frame first,
    int audioEnd,
  ) {
    final audioLength = audioEnd - first.offset;
    for (int quarter = 1; quarter <= 3; quarter++) {
      final offset = first.offset + audioLength * quarter ~/ 4;
      reader.setPositionSync(offset);
      // Room for a whole frame (at most 1729 bytes in the layers this parser
      // expects) wherever the reading starts, and for the header after it.
      final bytes = reader.readSync(4096);
      for (int i = 0; i + 4 <= bytes.length; i++) {
        final frame = _Mp3Frame.tryParse(bytes, i, offset + i);
        final next = i + (frame?.length ?? 0);
        if (frame == null || next == i || next + 4 > bytes.length) continue;
        if (!first.isSameStream(frame)) continue;
        final following = _Mp3Frame.tryParse(bytes, next, offset + next);
        if (following == null || !first.isSameStream(following)) continue;
        if (frame.bitrate != first.bitrate) return true;
        break;
      }
    }
    return false;
  }

  /// Count the frames from [first] to [audioEnd], jumping from header to
  /// header. Stops at the first bytes that are not a frame of this stream.
  static int _countFrames(
    RandomAccessFile reader,
    _Mp3Frame first,
    int audioEnd,
  ) {
    final buffer = Buffer(randomAccessFile: reader)
      ..setPositionSync(first.offset);
    int count = 0;
    while (buffer.fileCursor + 4 <= audioEnd) {
      final offset = buffer.fileCursor;
      final frame = _Mp3Frame.tryParse(buffer.read(4), 0, offset);
      final length = frame?.length;
      if (frame == null || length == null || !first.isSameStream(frame)) break;
      count++;
      if (offset + length > audioEnd) break;
      buffer.skip(length - 4);
    }
    return count;
  }

  /// How far after a first possible frame header the search for a confirmed
  /// one goes on, in bytes.
  static const _confirmationWindow = 1 << 20;

  /// Search and return the first MPEG audio frame from [startOffset].
  ///
  /// A frame starts with an 11-bit sync word. Some files contain runs of 0x00
  /// or 0xFF, so the candidate is validated against MPEG version/layer,
  /// bitrate, sample rate, and emphasis flags. Other bytes can still look like
  /// a header by chance, with a wrong bitrate: a candidate is confirmed when
  /// another frame of the same stream starts right where it ends. Without any
  /// confirmed frame (a file of one frame, or cut short), the first candidate
  /// is returned.
  static _Mp3Frame? _findFirstMp3Frame(
    RandomAccessFile reader,
    int startOffset,
  ) {
    final fileLength = reader.lengthSync();
    final buffer = Buffer(randomAccessFile: reader)
      ..setPositionSync(startOffset);
    final frameHeader = buffer.readAtMost(4);
    _Mp3Frame? firstCandidate;

    while (frameHeader.length == 4) {
      final offset = buffer.fileCursor - 4;
      if (firstCandidate != null &&
          offset - firstCandidate.offset > _confirmationWindow) {
        break;
      }

      final frame = _Mp3Frame.tryParse(frameHeader, 0, offset);
      if (frame != null) {
        firstCandidate ??= frame;
        final length = frame.length;
        if (length != null && offset + length + 4 <= fileLength) {
          // The buffer reads the file from its current position: put it back.
          final position = reader.positionSync();
          reader.setPositionSync(offset + length);
          final next =
              _Mp3Frame.tryParse(reader.readSync(4), 0, offset + length);
          reader.setPositionSync(position);
          if (next != null && frame.isSameStream(next)) {
            return frame;
          }
        }
      }

      final nextByte = buffer.readByteOrNull();
      if (nextByte == null) {
        break;
      }

      frameHeader[0] = frameHeader[1];
      frameHeader[1] = frameHeader[2];
      frameHeader[2] = frameHeader[3];
      frameHeader[3] = nextByte;
    }

    return firstCandidate;
  }

  static bool _isValidFrameHeader(int word) {
    if ((word & 0xFFE00000) != 0xFFE00000) {
      return false;
    }

    return (word & 0x180000) != 0x080000 && // reserved version ID
        (word & 0x060000) != 0x000000 && // reserved layer
        (word & 0x00F000) != 0x000000 && // free bitrate
        (word & 0x00F000) != 0x00F000 && // bad bitrate
        (word & 0x000C00) != 0x000C00 && // reserved sampling rate
        (word & 0x000003) != 0x000002; // reserved emphasis
  }

  /// The offset of a `Xing` (variable bitrate) or `Info` (constant bitrate)
  /// marker, both followed by the same fields.
  static int? _findXingOffset(Uint8List bytes) {
    for (var i = 0; i < bytes.length - 11; i++) {
      if (bytes[i] != 0x58 && bytes[i] != 0x49) continue;
      final marker = String.fromCharCodes(bytes, i, i + 4);
      if (marker == 'Xing' || marker == 'Info') {
        return i;
      }
    }

    return null;
  }

  static int? _getSampleRate(int mpegVersion, int sampleRateIndex) {
    if (mpegVersion == 1) {
      return switch (sampleRateIndex) {
        0 => 44100,
        1 => 48000,
        2 => 32000,
        _ => null,
      };
    }

    if (mpegVersion == 2) {
      return switch (sampleRateIndex) {
        0 => 22050,
        1 => 24000,
        2 => 16000,
        _ => null,
      };
    }

    if (mpegVersion == 3) {
      return switch (sampleRateIndex) {
        0 => 11025,
        1 => 12000,
        2 => 8000,
        _ => null,
      };
    }

    return null;
  }

  static int? _getBitrate(int mpegVersion, int mpegLayer, int bitrateIndex) {
    if (mpegVersion == 1 && mpegLayer == 1) {
      return switch (bitrateIndex) {
        0 => null,
        1 => 32000,
        2 => 64000,
        3 => 96000,
        4 => 128000,
        5 => 160000,
        6 => 192000,
        7 => 224000,
        8 => 256000,
        9 => 288000,
        10 => 320000,
        11 => 352000,
        12 => 384000,
        13 => 416000,
        14 => 448000,
        _ => null,
      };
    }

    if (mpegVersion == 1 && mpegLayer == 2) {
      return switch (bitrateIndex) {
        0 => null,
        1 => 32000,
        2 => 48000,
        3 => 56000,
        4 => 64000,
        5 => 80000,
        6 => 96000,
        7 => 112000,
        8 => 128000,
        9 => 160000,
        10 => 192000,
        11 => 224000,
        12 => 256000,
        13 => 320000,
        14 => 384000,
        _ => null,
      };
    }

    if (mpegVersion == 1 && mpegLayer == 3) {
      return switch (bitrateIndex) {
        0 => null,
        1 => 32000,
        2 => 40000,
        3 => 48000,
        4 => 56000,
        5 => 64000,
        6 => 80000,
        7 => 96000,
        8 => 112000,
        9 => 128000,
        10 => 160000,
        11 => 192000,
        12 => 224000,
        13 => 256000,
        14 => 320000,
        _ => null,
      };
    }

    if (mpegVersion >= 2 && mpegLayer == 1) {
      return switch (bitrateIndex) {
        0 => null,
        1 => 32000,
        2 => 48000,
        3 => 56000,
        4 => 64000,
        5 => 80000,
        6 => 96000,
        7 => 112000,
        8 => 128000,
        9 => 144000,
        10 => 160000,
        11 => 176000,
        12 => 192000,
        13 => 224000,
        14 => 256000,
        _ => null,
      };
    }

    if (mpegVersion >= 2 && (mpegLayer == 2 || mpegLayer == 3)) {
      return switch (bitrateIndex) {
        0 => null,
        1 => 8000,
        2 => 16000,
        3 => 24000,
        4 => 32000,
        5 => 40000,
        6 => 48000,
        7 => 56000,
        8 => 64000,
        9 => 80000,
        10 => 96000,
        11 => 112000,
        12 => 128000,
        13 => 144000,
        14 => 160000,
        _ => null,
      };
    }

    return null;
  }

  static int? _getSamplePerFrame(int mpegAudioVersion, int mpegLayer) {
    if (mpegAudioVersion == 1) {
      return switch (mpegLayer) {
        1 => 384,
        2 => 1152,
        3 => 1152,
        _ => null,
      };
    } else if (mpegAudioVersion >= 2) {
      return switch (mpegLayer) {
        1 => 384,
        2 => 1152,
        3 => 576,
        _ => null,
      };
    }

    return null;
  }
}

/// One MPEG audio frame, described by its 4-byte header.
class _Mp3Frame {
  /// The header, as a big-endian number.
  final int word;

  /// Where the header starts in the file.
  final int offset;

  _Mp3Frame._(this.word, this.offset);

  /// The frame whose header is at [index] of [bytes] and at [offset] in the
  /// file, or null when these bytes cannot be a frame header.
  static _Mp3Frame? tryParse(Uint8List bytes, int index, int offset) {
    if (index + 4 > bytes.length || bytes[index] != 0xFF) return null;
    final word = (bytes[index] << 24) |
        (bytes[index + 1] << 16) |
        (bytes[index + 2] << 8) |
        bytes[index + 3];
    return MP3Parser._isValidFrameHeader(word)
        ? _Mp3Frame._(word, offset)
        : null;
  }

  /// 1, 2, or 3 for the unofficial MPEG 2.5 (8 to 12 kHz), which uses the
  /// bitrates and frame sizes of MPEG 2.
  int get _mpegVersion => switch ((word >> 19) & 0x3) {
        0x00 => 3,
        0x02 => 2,
        0x03 => 1,
        _ => -1,
      };

  int get _mpegLayer => switch ((word >> 17) & 0x3) {
        1 => 3,
        2 => 2,
        3 => 1,
        _ => -1,
      };

  int? get bitrate =>
      MP3Parser._getBitrate(_mpegVersion, _mpegLayer, (word >> 12) & 0xF);

  int? get sampleRate =>
      MP3Parser._getSampleRate(_mpegVersion, (word >> 10) & 0x3);

  int? get samplesPerFrame =>
      MP3Parser._getSamplePerFrame(_mpegVersion, _mpegLayer);

  /// The size of the frame in bytes, header included. A frame is made of
  /// slots (4 bytes in Layer I, 1 byte in the others) and the padding bit
  /// (bit 9) adds one of them.
  int? get length {
    final bitrate = this.bitrate;
    final sampleRate = this.sampleRate;
    final samples = samplesPerFrame;
    if (bitrate == null || sampleRate == null || samples == null) return null;
    final slotSize = _mpegLayer == 1 ? 4 : 1;
    final slots = samples * bitrate ~/ (8 * slotSize * sampleRate);
    return (slots + ((word >> 9) & 0x1)) * slotSize;
  }

  /// Whether [other] can belong to the same audio: the sync word, the MPEG
  /// version, the layer and the sample rate never change inside a stream; the
  /// bitrate may.
  bool isSameStream(_Mp3Frame other) =>
      (word & 0xFFFE0C00) == (other.word & 0xFFFE0C00);
}
