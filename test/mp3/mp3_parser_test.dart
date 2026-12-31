import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/src/metadata/base.dart';
import 'package:audio_metadata_reader/src/parser.dart';
import 'package:test/test.dart';

import '../test_helpers.dart';

void main() {
  test("Parse MP3 file without the cover", () {
    final track = File('./test/mp3/track.mp3');
    final result = readMetadata(track, getImage: false);

    expect(result.album, equals("Album"));
    expect(result.artist, equals("Artist"));
    expect(result.discNumber, equals(1));
    expect(result.sampleRate, equals(48000));
    expect(result.title, equals("Title"));
    expect(result.trackNumber, equals(1));
    expect(result.duration!.inMilliseconds, closeTo(1104, 10));
    expect(result.totalDisc, equals(1));
    expect(result.lyrics, equals("Lyrics"));
    expect(result.trackTotal, equals(10));
    expect(result.genres.length, equals(1));
    expect(result.genres.first, equals("Rock"));
  });

  test("Parse MP3 file and the cover", () {
    final track = File('./test/mp3/track.mp3');
    final result = readMetadata(track, getImage: true);

    expect(result.pictures.length, 1);
    expect(result.pictures.first.mimetype, "image/png");
    expect(result.pictures.first.pictureType, PictureType.coverFront);
    expect(result.pictures.first.bytes,
        File("test/data/cover.png").readAsBytesSync());
  });

  test("Check if we skip correctly the images", () {
    final track = File("./test/mp3/caress-your-soul-cleaned.mp3");
    final result = readMetadata(track, getImage: false);

    expect(result.pictures.length, 0);
    expect(result.album, "Caress Your Soul");
    expect(result.title, "How to Fly");
    expect(result.artist, "Sticky Fingers");
    expect(result.year, DateTime(2013));
    expect(
        result.duration, Duration(minutes: 3, seconds: 22, milliseconds: 240));
    expect(result.sampleRate, 44100);
  });

  test("Parses from truncated mp3 file", () {
    // The caress-your-soul-truncated-cleaned.mp3 file is truncated
    // immediately before the Xing header. We should still be able
    // to read the ID3 tag data.
    final track = File("./test/mp3/caress-your-soul-cleaned-truncated.mp3");
    final result = readMetadata(track, getImage: false);
    expect(result.pictures.length, 0);
    expect(result.album, "Caress Your Soul");
    expect(result.title, "How to Fly");
    expect(result.artist, "Sticky Fingers");
    expect(result.year, DateTime(2013));
    expect(result.sampleRate, 44100);
  });

  test("Round duration to microseconds", () {
    final track = File("./test/mp3/generated_under_one_second.mp3");
    final result = readMetadata(track, getImage: false);
    expect(result.pictures.length, 0);
    expect(result.duration, isNotNull);
    expect(result.duration!.inMilliseconds, closeTo(574, 5));
  });

  test("Parse an MP3 without ID3 metadata", () {
    final track = File('./test/mp3/no_metadata.mp3');
    final result = readMetadata(track, getImage: false);

    expect(result.title, isNull);
    expect(result.artist, isNull);
    expect(result.sampleRate, equals(44100));
    expect(result.bitrate, equals(64000));
    expect(result.duration, isNotNull);
  });

  test("Parse MP3 sample rate from MPEG frame header", () {
    final track = File('./test/mp3/no_metadata_48k.mp3');
    final result = readMetadata(track, getImage: false);

    expect(result.sampleRate, equals(48000));
  });

  test("Ignores a non-numeric ID3 track value", () {
    // This fixture is generated once with ffmpeg and intentionally contains
    // `TRCK=Enero`, which models malformed metadata found in the wild. The
    // audio stream remains valid and must still be readable.
    final track = File('./test/mp3/malformed_numeric_track.mp3');
    final result = readMetadata(track, getImage: false);

    expect(result.title, equals('Malformed numeric track'));
    expect(result.trackNumber, isNull);
    expect(result.sampleRate, isNotNull);
    expect(result.duration, isNotNull);
  });

  test("Preserves an unsupported ID3 text frame", () {
    // FFmpeg generates this fixture with an ID3v2.4 `TSST` frame. `TSST` is a
    // valid text frame, but this parser does not expose a dedicated field for
    // it, so its value must remain available through customMetadata.
    final File track = File('./test/mp3/unknown_id3_frame.mp3');
    final Mp3Metadata result =
        readAllMetadata(track, getImage: false) as Mp3Metadata;

    expect(result.customMetadata['TSST'], equals('Custom subtitle'));
    expect(result.songName, equals('Unknown ID3 frame'));
  });

  test("Reads audio after consecutive ID3v2 tags", () {
    // The second tag starts with bytes that resemble a valid MPEG header. The
    // observable result must still describe the real MPEG stream after both
    // tags, rather than the tag payload.
    final bytes = BytesBuilder(copy: false)
      ..add(_id3v2Header(size: 0))
      ..add(_id3v2Header(size: 4))
      ..add([0xFF, 0xFB, 0xE4, 0x00])
      ..add(File('./test/mp3/generated_stacked_id3v2_audio.mp3')
          .readAsBytesSync());
    final track = createTemporaryFile('consecutive-id3v2.mp3', bytes.toBytes());

    final result = readMetadata(track, getImage: false);

    expect(result.sampleRate, equals(44100));
    expect(result.bitrate, equals(64000));
    expect(result.duration, isNotNull);
  });

  group("Duration comes from the audio", () {
    int durationOf(File track) =>
        readMetadata(track, getImage: false).duration!.inMilliseconds;

    test("even when an ID3 TLEN frame says otherwise", () {
      // Generated with ffmpeg: two seconds of audio tagged TLEN=90000 (ms).
      expect(durationOf(File('./test/mp3/generated_wrong_length_tag.mp3')),
          closeTo(2000, 100));
    });

    test("even when stray bytes before it look like a frame header", () {
      // FFFF E000 reads as an MPEG-1 Layer I header at 448 kbit/s, but no
      // second frame follows it: 448 kbit/s would give 0.08 s.
      final audio = File('./test/mp3/no_metadata.mp3');
      final track = createTemporaryFile(
          'stray-header.mp3',
          (BytesBuilder()
                ..add(_id3v2Header(size: 0))
                ..add([0xFF, 0xFF, 0xE0, 0x00])
                ..add(Uint8List(60))
                ..add(audio.readAsBytesSync()))
              .toBytes());

      expect(durationOf(track), closeTo(durationOf(audio), 1));
      expect(readMetadata(track).bitrate, 64000);
    });

    test("for a variable bitrate without a Xing header", () {
      // Generated with ffmpeg: one loud second, then seven quiet ones, with
      // `-write_xing 0`. The first frame's bitrate would give 1.3 s.
      expect(durationOf(File('./test/mp3/generated_vbr_without_xing.mp3')),
          closeTo(8000, 100));
    });

    test("without counting an APEv2 tag at the end of the file", () {
      final audio = File('./test/mp3/no_metadata.mp3');
      final track = createTemporaryFile(
          'trailing-ape.mp3',
          (BytesBuilder()
                ..add(_id3v2Header(size: 0))
                ..add(audio.readAsBytesSync())
                ..add(_apeTag(value: 'x' * 50000)))
              .toBytes());

      expect(durationOf(track), closeTo(durationOf(audio), 1));
    });

    test("for an MP3 whose only tag is an APEv2 one", () {
      final audio = File('./test/mp3/no_metadata.mp3');
      final track = createTemporaryFile(
          'ape-only.mp3',
          (BytesBuilder()
                ..add(audio.readAsBytesSync())
                ..add(_apeTag(value: 'gain')))
              .toBytes());

      final result = readMetadata(track);
      expect(durationOf(track), closeTo(durationOf(audio), 1));
      expect(result.bitrate, 64000);
      expect(result.sampleRate, 44100);
    });

    test("and from the TLEN frame when no audio frame can be read", () {
      final tagged =
          File('./test/mp3/generated_wrong_length_tag.mp3').readAsBytesSync();
      final track = createTemporaryFile(
          'tag-only.mp3', Uint8List.sublistView(tagged, 0, 61));

      expect(durationOf(track), 90000);
    });
  });
}

/// An APEv2 tag of one `Comment` item, without the optional tag header.
Uint8List _apeTag({required String value}) {
  Uint8List uint32LE(int number) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, number, Endian.little);
  final items = (BytesBuilder()
        ..add(uint32LE(value.length))
        ..add(uint32LE(0))
        ..add('Comment'.codeUnits)
        ..add([0])
        ..add(value.codeUnits))
      .toBytes();
  return (BytesBuilder()
        ..add(items)
        ..add('APETAGEX'.codeUnits)
        ..add(uint32LE(2000))
        ..add(uint32LE(items.length + 32))
        ..add(uint32LE(1))
        ..add(Uint8List(12)))
      .toBytes();
}

Uint8List _id3v2Header({required int size}) {
  return Uint8List.fromList([
    0x49, 0x44, 0x33, // "ID3"
    0x04, 0x00, 0x00, // ID3v2.4, revision 0, no flags
    (size >> 21) & 0x7F,
    (size >> 14) & 0x7F,
    (size >> 7) & 0x7F,
    size & 0x7F,
  ]);
}
