## [1.7.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.6.0...v1.7.0) (2026-07-27)


### Features

* add APEv2 metadata writer ([556bb81](https://github.com/ClementBeal/audio_metadata_reader/commit/556bb813fbb0acef08aa7f4f476d8e50f91a5284))


### Bug Fixes

* merge MP3 tags and decode sample rates ([5c6ed17](https://github.com/ClementBeal/audio_metadata_reader/commit/5c6ed1745728d2c19066bf50ba71687cc11cd536))
* preserve FLAC stream duration ([af309f8](https://github.com/ClementBeal/audio_metadata_reader/commit/af309f891631f5b79cae0a96caebf7002912f9a2))
* parse MP3 files without ID3 tags ([6c65312](https://github.com/ClementBeal/audio_metadata_reader/commit/6c65312becce356b1f4818c0205096db311330b6))
* parse MP4 meta boxes without fullbox header ([4950f1c](https://github.com/ClementBeal/audio_metadata_reader/commit/4950f1c3d95318670a94362d34d979219ce8d5f3))
* tolerate malformed APEv2 item padding ([b9e3519](https://github.com/ClementBeal/audio_metadata_reader/commit/b9e3519e24193aa489c2d3112922f3cad0fb5185))


### Maintenance

* always close the reader even if there's an error ([9367009](https://github.com/ClementBeal/audio_metadata_reader/commit/9367009578a10be2d2f26a2c9eabdd8b2ec68668))
* add linter rules ([9f39e1d](https://github.com/ClementBeal/audio_metadata_reader/commit/9f39e1d77e5683424bf40f6e5521c871ee2e603d))

## [1.8.2](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.8.1...v1.8.2) (2026-12-31)


### Bug Fixes

* **mp3:** wrong duration when the TLEN tag is wrong ([#131](https://github.com/ClementBeal/audio_metadata_reader/issues/131)) ([23ed33f](https://github.com/ClementBeal/audio_metadata_reader/commit/23ed33f15902d62f6473e963f52ebeffc35a48c0))
* **ogg:** return the duration of the last complete page of a truncated Ogg or Opus file instead of throwing ([39ad4c1](https://github.com/ClementBeal/audio_metadata_reader/commit/39ad4c1191c5dd246f36e00d8c59498ddddb8a91))


### Performance Improvements

* **ogg:** read Ogg/Opus duration from the file tail and stream comments ([#123](https://github.com/ClementBeal/audio_metadata_reader/issues/123)) ([39ad4c1](https://github.com/ClementBeal/audio_metadata_reader/commit/39ad4c1191c5dd246f36e00d8c59498ddddb8a91))

## [1.8.1](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.8.0...v1.8.1) (2026-10-14)


### Bug Fixes

* **ape:** preserve values with zero-prefixed lengths ([be0a800](https://github.com/ClementBeal/audio_metadata_reader/commit/be0a80038a107d71711f67f8281caa4d2ab4e2d4))
* bound MP4 box traversal ([220b2c6](https://github.com/ClementBeal/audio_metadata_reader/commit/220b2c695267f0989b89e3627e39303e996e5c48))
* compute Opus duration from the 48 kHz granule clock ([9a3d009](https://github.com/ClementBeal/audio_metadata_reader/commit/9a3d0099c63ae87092d101056731092494f47fa3))
* honor getImage when reading AIFF metadata ([c9a9e58](https://github.com/ClementBeal/audio_metadata_reader/commit/c9a9e58c7a71ded6236367b893a48c90255410c1))
* honor getImage when reading WAV metadata ([9a92eb3](https://github.com/ClementBeal/audio_metadata_reader/commit/9a92eb3265f83550dc38dffe868277baa4c89f13))
* ignore LENGTH comment when computing Ogg duration ([8bcbb8f](https://github.com/ClementBeal/audio_metadata_reader/commit/8bcbb8f6af972511cae46cdc4ccd992921a3fd76))
* ignore malformed Vorbis date ranges ([ba135a3](https://github.com/ClementBeal/audio_metadata_reader/commit/ba135a3f31b23c3d86f017a3d8e2bccef0174b44))
* report AIFF bitrate in bits per second ([558bb2e](https://github.com/ClementBeal/audio_metadata_reader/commit/558bb2ed0177bd338c68fbe1050cb9866603af2a))
* report WAV bitrate in bits per second ([e5d0719](https://github.com/ClementBeal/audio_metadata_reader/commit/e5d071978a2e0dd9b33fba200ba201033e539dc0))

## [1.8.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.7.1...v1.8.0) (2026-09-08)


### Features

* make writer safer ([#114](https://github.com/ClementBeal/audio_metadata_reader/issues/114)) ([014fad3](https://github.com/ClementBeal/audio_metadata_reader/commit/014fad3c788759b0e9e12d823e208392f22f9248))


### Bug Fixes

* **flac:** write a valid last metadata block header ([#113](https://github.com/ClementBeal/audio_metadata_reader/issues/113)) ([3d46d68](https://github.com/ClementBeal/audio_metadata_reader/commit/3d46d6840283211d069417fca3c214b54fd498bc))
* parse UTF-16 APIC descriptions ([f176a31](https://github.com/ClementBeal/audio_metadata_reader/commit/f176a31d1f4f9a19dc34a4ce01b51cdc30bff57c))
* replace leading ID3v2 tags when writing ([adbdc77](https://github.com/ClementBeal/audio_metadata_reader/commit/adbdc778f09ec6e5e3aa4639d2f3c2a6b0ed2004))
* separate Vorbis album artist metadata ([#117](https://github.com/ClementBeal/audio_metadata_reader/issues/117)) ([b4ba1ae](https://github.com/ClementBeal/audio_metadata_reader/commit/b4ba1ae16c78ffc94067ef3dcdf835ec59a0edba))
* tolerate malformed ID3 track numbers ([28b0055](https://github.com/ClementBeal/audio_metadata_reader/commit/28b00551b91c0adc8a482e7aec0f0a01bb6e921d))

## [1.7.1](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.7.0...v1.7.1) (2026-07-30)


### Bug Fixes

* skip consecutive ID3v2 tags before MP3 audio ([5b12b01](https://github.com/ClementBeal/audio_metadata_reader/commit/5b12b016c92942b58d534a42bba90e05f43e0e0c))

## [1.5.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.4.2...v1.5.0) (2026-04-25)


### Features

* support MP4 chapters ([cb75ba6](https://github.com/ClementBeal/audio_metadata_reader/commit/cb75ba6c5cf90a41a31b36707b2d63501bea7d90))


### Bug Fixes

* add RIFF parser to the readMetadata ([2432411](https://github.com/ClementBeal/audio_metadata_reader/commit/24324110e09cfaaa509b4c9b377baf15f4286826))
* FLAC/OPUS parse the language field ([04837e4](https://github.com/ClementBeal/audio_metadata_reader/commit/04837e4dad2eaae769f54fe7ea9151ae64f27e36))
* **id3v1:** parse correctly the year ([1a5a792](https://github.com/ClementBeal/audio_metadata_reader/commit/1a5a7924bdcc33e9b0b337bb2ff62cdfd65f8417))
* **id3v2:** correctly assign TOWN ([9688e6b](https://github.com/ClementBeal/audio_metadata_reader/commit/9688e6b5891c9df063cce03cbaf63da5b5cb31c5))
* id3V4 writer will work with non ASCII characters ([6bb7ae4](https://github.com/ClementBeal/audio_metadata_reader/commit/6bb7ae4f2750ed4b6a654834d3b70a4bca5c9798))
* **ID3v4 writer:** don't write twice genre ([9dd0acd](https://github.com/ClementBeal/audio_metadata_reader/commit/9dd0acd965a5a742cab5e9469788e1c2718a5652))
* In some cases, the last character of lyrics may be truncated. ([#95](https://github.com/ClementBeal/audio_metadata_reader/issues/95)) ([6225d83](https://github.com/ClementBeal/audio_metadata_reader/commit/6225d833343d6695e217b445a2452ccc2695f9e5))
* riff writer was overwriting the origin file ([2c6cad7](https://github.com/ClementBeal/audio_metadata_reader/commit/2c6cad7ce196f3457818ac6d697fd9e31d0db7bb))
* **riff writer:** don't override the track Number using setTrackTotal ([66aaa06](https://github.com/ClementBeal/audio_metadata_reader/commit/66aaa0679b2a95c2a9df9c1a16fca9d84d743654))
* **riff_writer:** correct size for the header ([7d523ff](https://github.com/ClementBeal/audio_metadata_reader/commit/7d523fff5f60ad1f820229b2ae21ebc16ba3fb84))
* setArtist tag for mp3 ([#91](https://github.com/ClementBeal/audio_metadata_reader/issues/91)) ([daa5da2](https://github.com/ClementBeal/audio_metadata_reader/commit/daa5da28a6493959098907ba66791686a9676db1))

## [1.7.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.6.0...v1.7.0) (2026-07-28)


### Features

* add APEv2 metadata writer ([556bb81](https://github.com/ClementBeal/audio_metadata_reader/commit/556bb813fbb0acef08aa7f4f476d8e50f91a5284))


### Bug Fixes

* merge MP3 tags and decode sample rates ([5c6ed17](https://github.com/ClementBeal/audio_metadata_reader/commit/5c6ed1745728d2c19066bf50ba71687cc11cd536))
* parse MP3 files without ID3 tags ([6c65312](https://github.com/ClementBeal/audio_metadata_reader/commit/6c65312becce356b1f4818c0205096db311330b6))
* parse MP4 meta boxes without fullbox header ([4950f1c](https://github.com/ClementBeal/audio_metadata_reader/commit/4950f1c3d95318670a94362d34d979219ce8d5f3))
* preserve FLAC stream duration ([af309f8](https://github.com/ClementBeal/audio_metadata_reader/commit/af309f891631f5b79cae0a96caebf7002912f9a2))
* tolerate malformed APEv2 item padding ([b9e3519](https://github.com/ClementBeal/audio_metadata_reader/commit/b9e3519e24193aa489c2d3112922f3cad0fb5185))

## [1.6.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.5.0...v1.6.0) (2026-04-30)


### Features

* add AIFF parser ([bbde644](https://github.com/ClementBeal/audio_metadata_reader/commit/bbde644086b55a91bf06c5067e270d22df0fa2af))
* add APE parser ([193b182](https://github.com/ClementBeal/audio_metadata_reader/commit/193b182238cca2e4a562ae5c058d5f3e28764d66))
* support MP4 chapters ([cb75ba6](https://github.com/ClementBeal/audio_metadata_reader/commit/cb75ba6c5cf90a41a31b36707b2d63501bea7d90))
* WAV support ID3 metadata ([ce3d035](https://github.com/ClementBeal/audio_metadata_reader/commit/ce3d0355184c1b313e7d9dc1d535c0ba6a06ba7e))


### Bug Fixes

* add RIFF parser to the readMetadata ([2432411](https://github.com/ClementBeal/audio_metadata_reader/commit/24324110e09cfaaa509b4c9b377baf15f4286826))
* avoid loading in memor the whole WAV file ([07844b5](https://github.com/ClementBeal/audio_metadata_reader/commit/07844b516ddf631a2027e44f4be7a353b839d047))
* FLAC/OPUS parse the language field ([04837e4](https://github.com/ClementBeal/audio_metadata_reader/commit/04837e4dad2eaae769f54fe7ea9151ae64f27e36))
* **id3v1:** parse correctly the year ([1a5a792](https://github.com/ClementBeal/audio_metadata_reader/commit/1a5a7924bdcc33e9b0b337bb2ff62cdfd65f8417))
* **id3v2:** correctly assign TOWN ([9688e6b](https://github.com/ClementBeal/audio_metadata_reader/commit/9688e6b5891c9df063cce03cbaf63da5b5cb31c5))
* id3V4 writer will work with non ASCII characters ([6bb7ae4](https://github.com/ClementBeal/audio_metadata_reader/commit/6bb7ae4f2750ed4b6a654834d3b70a4bca5c9798))
* **ID3v4 writer:** don't write twice genre ([9dd0acd](https://github.com/ClementBeal/audio_metadata_reader/commit/9dd0acd965a5a742cab5e9469788e1c2718a5652))
* In some cases, the last character of lyrics may be truncated. ([#95](https://github.com/ClementBeal/audio_metadata_reader/issues/95)) ([6225d83](https://github.com/ClementBeal/audio_metadata_reader/commit/6225d833343d6695e217b445a2452ccc2695f9e5))
* riff writer was overwriting the origin file ([2c6cad7](https://github.com/ClementBeal/audio_metadata_reader/commit/2c6cad7ce196f3457818ac6d697fd9e31d0db7bb))
* **riff writer:** don't override the track Number using setTrackTotal ([66aaa06](https://github.com/ClementBeal/audio_metadata_reader/commit/66aaa0679b2a95c2a9df9c1a16fca9d84d743654))
* **riff_writer:** correct size for the header ([7d523ff](https://github.com/ClementBeal/audio_metadata_reader/commit/7d523fff5f60ad1f820229b2ae21ebc16ba3fb84))
* setArtist tag for mp3 ([#91](https://github.com/ClementBeal/audio_metadata_reader/issues/91)) ([daa5da2](https://github.com/ClementBeal/audio_metadata_reader/commit/daa5da28a6493959098907ba66791686a9676db1))

## [1.4.2](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.4.1...v1.4.2) (2025-06-28)

### Chore

* Bump `intl` and `test` ([#80](https://github.com/ClementBeal/audio_metadata_reader/issues/80)) ([89c2771](https://github.com/ClementBeal/audio_metadata_reader/commit/89c277127449455489e6a53c99a103a098619196))


### Bug Fixes

* MP4 should be able to skip the images ([#75](https://github.com/ClementBeal/audio_metadata_reader/issues/75)) ([8923c67](https://github.com/ClementBeal/audio_metadata_reader/commit/8923c67342038d0408dad359a1461df50f2386f4))

## [1.4.1](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.4.0...v1.4.1) (2025-04-29)


### Bug Fixes

* MP4 should be able to skip the images ([#75](https://github.com/ClementBeal/audio_metadata_reader/issues/75)) ([8923c67](https://github.com/ClementBeal/audio_metadata_reader/commit/8923c67342038d0408dad359a1461df50f2386f4))

## [1.4.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.3.1...v1.4.0) (2025-04-20)


### Features

* add toString method to all metadata classes ([#71](https://github.com/ClementBeal/audio_metadata_reader/issues/71)) ([6d9a9e8](https://github.com/ClementBeal/audio_metadata_reader/commit/6d9a9e8792fcd9a8a51598975e589da33468947f))


### Bug Fixes

* **MP4:** use the mdhv version for the duration calculation ([#73](https://github.com/ClementBeal/audio_metadata_reader/issues/73)) ([d78ae23](https://github.com/ClementBeal/audio_metadata_reader/commit/d78ae233e621d8c2d833054e24d9dccaeadec8fd))
* write CD and genres for MP3 ([#70](https://github.com/ClementBeal/audio_metadata_reader/issues/70)) ([1d7c01c](https://github.com/ClementBeal/audio_metadata_reader/commit/1d7c01c47904a68d1330bde7848810713983de05))

## [1.3.1](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.3.0...v1.3.1) (2025-04-20)


### Bug Fixes

* remove a forgotten `}` for TLEN frame ([56593cb](https://github.com/ClementBeal/audio_metadata_reader/commit/56593cb02daf79b65e1b4ba3628c7a5df46b5f18))
* TLEN parser can fail if the content is not an integer ([d7ff5db](https://github.com/ClementBeal/audio_metadata_reader/commit/d7ff5dbf903d372b62dcef7c9ba55e9c2a34894e))
* write and read number in MP3 ([5441412](https://github.com/ClementBeal/audio_metadata_reader/commit/5441412ef650fa63d7bfde63c23ceb7e00b66fb2))
* write track number if it's alone ([6d2836e](https://github.com/ClementBeal/audio_metadata_reader/commit/6d2836e052d77dadb7fb959a4f22bf8300297158))

## [1.3.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.2.0...v1.3.0) (2025-04-20)


### Features

* add metadata writers ([#26](https://github.com/ClementBeal/audio_metadata_reader/issues/26)) ([463e10a](https://github.com/ClementBeal/audio_metadata_reader/commit/463e10a84266866361c111b23bb2c804a43e75c9))

## [1.2.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.1.2...v1.2.0) (2025-04-19)


### Features

* add RIFF parser ([#60](https://github.com/ClementBeal/audio_metadata_reader/issues/60)) ([cf9d686](https://github.com/ClementBeal/audio_metadata_reader/commit/cf9d6865a46293218dcaa96eb6b8bda5925672c5))

## [1.1.2](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.1.1...v1.1.2) (2025-04-15)


### Bug Fixes

* OGG parsing was overflowing ([#58](https://github.com/ClementBeal/audio_metadata_reader/issues/58)) ([4d8d00f](https://github.com/ClementBeal/audio_metadata_reader/commit/4d8d00faf6364210bb181d2f9fdbe65bec0a8b4a))

## [1.1.1](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.1.0...v1.1.1) (2025-04-06)


### Bug Fixes

* calculate ID3v2 duration at the microsecond ([#54](https://github.com/ClementBeal/audio_metadata_reader/issues/54)) ([5eedca0](https://github.com/ClementBeal/audio_metadata_reader/commit/5eedca0a5d91f537dce7a846210730f008d8651c))
* find correctly the first MP3 frame ([#52](https://github.com/ClementBeal/audio_metadata_reader/issues/52)) ([ed6322c](https://github.com/ClementBeal/audio_metadata_reader/commit/ed6322c65c1371247f2cb5ab0dee17882d6deb71))
* MP4 parser is more robust ([#55](https://github.com/ClementBeal/audio_metadata_reader/issues/55)) ([1d0f7bf](https://github.com/ClementBeal/audio_metadata_reader/commit/1d0f7bf080886a17ec5a3c3bd03859b4cf45873f))

## [1.1.0](https://github.com/ClementBeal/audio_metadata_reader/compare/v1.0.0...v1.1.0) (2024-12-07)


### Features

* support album artist ([#39](https://github.com/ClementBeal/audio_metadata_reader/issues/39)) ([97c84cb](https://github.com/ClementBeal/audio_metadata_reader/commit/97c84cb9aede651eb8957e27e84047e467ec4e54))


### Bug Fixes

* ID3v2 wasn't parsing description as UTF-16 ([#42](https://github.com/ClementBeal/audio_metadata_reader/issues/42)) ([78e8c79](https://github.com/ClementBeal/audio_metadata_reader/commit/78e8c79d3240e38c60c5f6d91cec12d4642cdf72))
* parse correctly the null character ([#43](https://github.com/ClementBeal/audio_metadata_reader/issues/43)) ([7dda538](https://github.com/ClementBeal/audio_metadata_reader/commit/7dda538f2caf865153086556db28259923184daf))

## 1.0.0 (2024-11-28)


### Features

* metadata returns File reference ([01b01a3](https://github.com/ClementBeal/audio_metadata_reader/commit/01b01a375c27acaeb37a1e0d3420aa454ca9c1c8))
* use different exception if there's no available parser ([#29](https://github.com/ClementBeal/audio_metadata_reader/issues/29)) ([197624a](https://github.com/ClementBeal/audio_metadata_reader/commit/197624a94548b0bf1dc3263b1a7562da63b0affb))


### Bug Fixes

* exit if MP4 is malformed ([#35](https://github.com/ClementBeal/audio_metadata_reader/issues/35)) ([44536c6](https://github.com/ClementBeal/audio_metadata_reader/commit/44536c639acde9ec7af3bdeb968bd69cdc4ea61c))
* id3v1 metadata with ASCII ([#30](https://github.com/ClementBeal/audio_metadata_reader/issues/30)) ([22d5eeb](https://github.com/ClementBeal/audio_metadata_reader/commit/22d5eeb4b31d70a83f11f90ba9101ba439a5574f))
* id3v2 lyric ([#36](https://github.com/ClementBeal/audio_metadata_reader/issues/36)) ([4987448](https://github.com/ClementBeal/audio_metadata_reader/commit/498744840c42c4a2e633a1a8a822c390d4334b18))
* ID3v2 lyrics with UTF-16 ([#27](https://github.com/ClementBeal/audio_metadata_reader/issues/27)) ([57f18eb](https://github.com/ClementBeal/audio_metadata_reader/commit/57f18ebca7072cbea86b9804c3e901b4b645cd64))
* ogg perf and mp4 parsing ([#34](https://github.com/ClementBeal/audio_metadata_reader/issues/34)) ([9183ae8](https://github.com/ClementBeal/audio_metadata_reader/commit/9183ae8974c2f86a469677d01f6f8b544caa9465))
* Opus/OGG duration ([#21](https://github.com/ClementBeal/audio_metadata_reader/issues/21)) ([3ade1b7](https://github.com/ClementBeal/audio_metadata_reader/commit/3ade1b74b40b261dd66ba67a666601d409940db9))
* read all metadata from Opus ([#28](https://github.com/ClementBeal/audio_metadata_reader/issues/28)) ([0be3d0e](https://github.com/ClementBeal/audio_metadata_reader/commit/0be3d0ebbc79ce93fae247ce85e34e3366baa213))
* skip images + id3v2 extended header ([#22](https://github.com/ClementBeal/audio_metadata_reader/issues/22)) ([d1eb14f](https://github.com/ClementBeal/audio_metadata_reader/commit/d1eb14f3df938c0798a9c7ba7cf1b4832a31e8fa))
* skip the non used id3 tags ([a24eab6](https://github.com/ClementBeal/audio_metadata_reader/commit/a24eab6378c3b3960e5e488e385c7e49354ec03b))
* sometimes the track value is empty ([#31](https://github.com/ClementBeal/audio_metadata_reader/issues/31)) ([256da3d](https://github.com/ClementBeal/audio_metadata_reader/commit/256da3d51de1694fd73797f79a152d5b787f94b1))
* various bugs in ID3 ([#24](https://github.com/ClementBeal/audio_metadata_reader/issues/24)) ([e6c5c61](https://github.com/ClementBeal/audio_metadata_reader/commit/e6c5c61a913a8b5044f1653c4a094c6ea6934872))

## 0.0.11

- OGG : fix performance
- ID3v2 : read the lyrics correctly for UTF8-LE
- MP4 : reset the reader when we start the parsing

## 0.0.10

- ID3v2 : read correctly the lyric if we have UTF-16
- Opus  : performance improvement. Back to a few ms per file
- ID3v1 : fix the metadata if we have ASCII
- Add a new exception to differenciate a parse error from an non-implemented parser
- ID3v2 : fix the track number. Seems that it can be defined but empty

## 0.0.9

- OGG   : compute correctly the duration
- ID3v2 : skip correctly the images if we don't want them
- ID3v2 : take care of the extended header
- ID3v2 : use the correct MPEG version and layer

## 0.0.8

- Fix : MP4 day is parsed correctly
- Fix : The `Buffer` skip function is skipping correctly
- Some basic refactoring

## 0.0.7

### BREAKING CHANGE

- `readMetadata` is now synchronous. You may remove some `Future.wait()`
- `InvalidTag` class has beem removed and replace with a real exception `MetadataParserException`
- Remove the writers. They are not working

## Other

- Performance improvement : **70%** faster by using sync IO operations and a File Buffer to read files
- Support `ID3v1`

## 0.0.6

- Fix : the MP4 duration was not accurate (#9). Thanks to @PKiman

## 0.0.5

- A reference to the file is returned with the metadata

## 0.0.4

- Update docs : show what format can be read and written
- Add tests to the projects
- Fix : mp3 can retreive total discs
- Fix : mp4 can retreive lyrics/genre/samplerate/total tracks/total discs
- Fix : OGG and OPUS can retreive lyrics

## 0.0.3

- Remove dependencies to Flutter
- add support for OPUS and OGG

## 0.0.2

- FIX : read correcly a FLAC track. A mistake in the mask was missing the metadata
- FIX : compute correctly the duration of a MP3 track with Variable Bit Rate (VBR)

## 0.0.1

- Release of the first version
