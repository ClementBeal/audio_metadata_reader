import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:audio_metadata_reader/src/utils/bit_manipulator.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  group('audioMetadataFromTags', () {
    final fixtures = _audioFixtures();

    test('covers every tag format', () {
      final formats = {
        for (final file in fixtures)
          readAllMetadata(file, getImage: false).runtimeType,
      };

      expect(
        formats,
        containsAll(<Type>[
          ApeMetadata,
          Mp3Metadata,
          VorbisMetadata,
          Mp4Metadata,
          RiffMetadata,
        ]),
      );
    });

    for (final file in fixtures) {
      for (final getImage in [false, true]) {
        test(
            'matches readMetadata for ${file.path.split('/').last} '
            '(getImage: $getImage)', () {
          final expected = readMetadata(file, getImage: getImage);
          final actual = audioMetadataFromTags(
            file,
            readAllMetadata(file, getImage: getImage),
          );

          expect(_describe(actual), equals(_describe(expected)));
          if (getImage) expect(actual.pictures, isNotEmpty);
        }, skip: getImage && !_hasPicture(file));
      }
    }
  });

  test('readAllMetadata names the track when its parser fails', () {
    final file = createTemporaryFile(
      'truncated.flac',
      Uint8List.fromList([...ascii.encode('fLaC'), 0x00, 0x00]),
    );

    expect(
      () => readAllMetadata(file),
      throwsA(isA<MetadataParserException>()
          .having((e) => e.track.path, 'track', file.path)),
    );
    expect(
      () => readMetadata(file),
      throwsA(isA<MetadataParserException>()
          .having((e) => e.track.path, 'track', file.path)),
    );
  });

  test('readMetadata reports a file without a parser', () {
    final file = createTemporaryFile(
      'unknown.bin',
      Uint8List.fromList(List.filled(64, 0x42)),
    );

    expect(() => readMetadata(file), throwsA(isA<NoMetadataParserException>()));
    expect(
        () => readAllMetadata(file), throwsA(isA<MetadataParserException>()));
  });
}

const _extensions = {
  'mp3',
  'flac',
  'ogg',
  'opus',
  'webm',
  'mkv',
  'm4a',
  'mov',
  'wav',
  'aiff',
  'aifc',
};

List<File> _audioFixtures() {
  final files = Directory('test')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => _extensions.contains(file.path.split('.').last))
      .where((file) {
    // Only fixtures the reader parses; malformed ones have their own tests.
    try {
      readMetadata(file);
      return true;
    } on Object {
      return false;
    }
  }).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return [...files, _apeTaggedTrack()];
}

bool _hasPicture(File file) =>
    readMetadata(file, getImage: true).pictures.isNotEmpty;

/// Every field of [metadata], pictures included.
Map<String, Object?> _describe(AudioMetadata metadata) => {
      'file': metadata.file.path,
      'album': metadata.album,
      'albumArtist': metadata.albumArtist,
      'year': metadata.year,
      'language': metadata.language,
      'artist': metadata.artist,
      'performers': metadata.performers,
      'title': metadata.title,
      'trackNumber': metadata.trackNumber,
      'trackTotal': metadata.trackTotal,
      'duration': metadata.duration,
      'genres': metadata.genres,
      'discNumber': metadata.discNumber,
      'totalDisc': metadata.totalDisc,
      'lyrics': metadata.lyrics,
      'bitrate': metadata.bitrate,
      'sampleRate': metadata.sampleRate,
      'pictures': [
        for (final picture in metadata.pictures)
          [picture.mimetype, picture.pictureType, picture.bytes],
      ],
      'chapters': [
        for (final chapter in metadata.chapters) chapter.toString(),
      ],
    };

/// An MP3 payload without ID3 tags followed by an APEv2 tag, which the
/// reader parses as APE.
File _apeTaggedTrack() {
  final baseAudio = File('test/ape/base_no_tag.mp3').readAsBytesSync();
  final cover = File('test/data/cover.png').readAsBytesSync();
  final items = <List<int>>[
    for (final MapEntry(:key, :value) in {
      'Title': 'APE title',
      'Artist': 'APE artist',
      'Album': 'APE album',
      'Genre': 'APE genre',
      'Track': '3/9',
      'REPLAYGAIN_TRACK_GAIN': '-6.5 dB',
    }.entries)
      _apeItem(key, 0, utf8.encode(value)),
    _apeItem('Cover Art (Front)', 2, [
      ...ascii.encode('cover.png'),
      0x00,
      ...cover,
    ]),
  ];
  final body = [for (final item in items) ...item];
  final footer = [
    ...ascii.encode('APETAGEX'),
    ...intToUint32LE(2000),
    ...intToUint32LE(body.length + 32),
    ...intToUint32LE(items.length),
    ...intToUint32LE(0),
    ...List.filled(8, 0),
  ];
  return createTemporaryFile(
    'ape_tagged.mp3',
    Uint8List.fromList([...baseAudio, ...body, ...footer]),
  );
}

List<int> _apeItem(String key, int type, List<int> value) => [
      ...intToUint32LE(value.length),
      ...intToUint32LE(type),
      ...ascii.encode(key),
      0x00,
      ...value,
    ];
