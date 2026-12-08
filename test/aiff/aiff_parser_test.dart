import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:test/test.dart';

void main() {
  test('Parse AIFF metadata with readMetadata', () {
    final track = File('test/aiff/track.aiff');
    expect(track.existsSync(), isTrue);

    final result = readMetadata(track, getImage: false);

    expect(result.title, equals('Simple title'));
    expect(result.sampleRate, equals(44100));
    expect(result.bitrate, equals(1411200));
    expect(result.duration?.inSeconds, equals(1));
    expect(result.lyrics, isNull);
  });

  test('readAllMetadata returns a RIFF-like metadata object for AIFF', () {
    final track = File('test/aiff/track.aiff');
    expect(track.existsSync(), isTrue);

    final metadata = readAllMetadata(track, getImage: false);
    expect(metadata, isA<RiffMetadata>());

    final aiffMetadata = metadata as RiffMetadata;
    expect(aiffMetadata.title, equals('Simple title'));
    expect(aiffMetadata.comment, equals('Test note'));
    expect(aiffMetadata.copyright, equals('2026 Test'));
  });

  test('AiffParser accepts AIFF and AIFC form types', () {
    final aiffReader = File('test/aiff/minimal.aiff').openSync();
    final aifcReader = File('test/aiff/minimal.aifc').openSync();

    expect(AiffParser.canUserParser(aiffReader), isTrue);
    expect(AiffParser.canUserParser(aifcReader), isTrue);

    aiffReader.closeSync();
    aifcReader.closeSync();
  });

  test('Parse AIFF ID3 chunk with readMetadata', () {
    final track = File('test/aiff/track_id3.aiff');
    expect(track.existsSync(), isTrue);

    final result = readMetadata(track, getImage: false);

    expect(result.title, equals('ID3 Chunk Title'));
    expect(result.artist, equals('ID3 Chunk Artist'));
    expect(result.album, equals('ID3 Chunk Album'));
    expect(result.trackNumber, equals(7));
    expect(result.year, equals(DateTime(2014)));
    expect(result.genres, contains('Rock'));
    expect(result.sampleRate, equals(44100));
    expect(result.bitrate, equals(1411200));
  });

  for (final String path in <String>[
    'test/aiff/track_id3_cover.aiff',
    'test/aiff/track_id3_cover.aifc',
  ]) {
    test('returns embedded artwork of $path when getImage is true', () {
      final AudioMetadata metadata = readMetadata(File(path), getImage: true);

      expect(metadata.pictures, hasLength(1));
      final Picture picture = metadata.pictures.single;
      expect(
          picture.bytes, equals(File('test/data/cover.png').readAsBytesSync()));
      expect(picture.mimetype, equals('image/png'));
      expect(picture.pictureType, equals(PictureType.coverFront));
    });

    test('skips embedded artwork of $path when getImage is false', () {
      final AudioMetadata metadata = readMetadata(File(path), getImage: false);

      expect(metadata.pictures, isEmpty);
    });
  }

  test('readAllMetadata exposes AIFF ID3 values in RiffMetadata', () {
    final track = File('test/aiff/track_id3.aiff');
    expect(track.existsSync(), isTrue);

    final metadata = readAllMetadata(track, getImage: false);
    expect(metadata, isA<RiffMetadata>());

    final aiffMetadata = metadata as RiffMetadata;
    expect(aiffMetadata.title, equals('ID3 Chunk Title'));
    expect(aiffMetadata.artist, equals('ID3 Chunk Artist'));
    expect(aiffMetadata.album, equals('ID3 Chunk Album'));
    expect(aiffMetadata.trackNumber, equals(7));
    expect(aiffMetadata.year, equals(DateTime(2014)));
    expect(aiffMetadata.genre, equals('Rock'));
    expect(aiffMetadata.publisher, equals('ID3 Chunk Publisher'));
    expect(aiffMetadata.copyright, equals('ID3 Chunk Copyright'));
  });

  test('ID3 chunk wins when it appears before the AIFF text chunks', () {
    final track = File('test/aiff/track_id3_before_name.aiff');
    expect(track.existsSync(), isTrue);

    final result = readMetadata(track, getImage: false);

    // This fixture stores the ID3 chunk *before* the NAME/AUTH/ANNO text
    // chunks. Both blocks carry different values, so a failing assertion
    // tells us which source won.
    //
    // The parser must keep the ID3 values even though the AIFF text chunks
    // are walked after the ID3 chunk.
    expect(result.title, equals('ID3 first title'));
    expect(result.artist, equals('ID3 first artist'));
    expect(result.album, equals('ID3 first album'));

    // The ID3 tag of this fixture has no comment frame, so the ANNO value
    // must still be used for fields the ID3 tag does not define.
    // `comment` is only exposed on RiffMetadata, hence the cast.
    final RiffMetadata aiffMetadata =
        readAllMetadata(track, getImage: false) as RiffMetadata;
    expect(aiffMetadata.comment, equals('AIFF ANNO comment'));

    expect(result.sampleRate, equals(44100));
    expect(result.bitrate, equals(1411200));
  });
}
