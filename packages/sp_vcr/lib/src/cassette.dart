// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:convert';
import 'dart:io';

import 'package:sp_vcr/src/request_elements/http_interaction.dart';
import 'package:sp_vcr/src/vcr_exception.dart';

/// A class representing a cassette that contains a list of [HttpInteraction]s.
class Cassette {
  /// Creates a new [Cassette] with the given [name] and [folderPath].
  ///
  /// ```dart
  /// Cassette cassette = Cassette('my_cassette', 'cassettes');
  /// ```
  Cassette(final String folderPath, this.name)
    : _filePath = '$folderPath/$name.json';

  static const int _formatVersion = 1;

  /// The path to the cassette file.
  final String _filePath;

  /// The name of the cassette.
  final String name;

  /// Whether or not the cassette is locked (i.e. being written to).
  bool _locked = false;

  /// Returns the number of interactions in the cassette.
  int get numberOfInteractions => read().length;

  /// Returns a list of all [HttpInteraction]s in the cassette.
  List<HttpInteraction> read() {
    if (!_exists()) {
      return [];
    }

    final String fileContents = File(_filePath).readAsStringSync();
    if (fileContents.isEmpty) {
      return [];
    }

    late final Object? json;
    try {
      json = jsonDecode(fileContents);
    } on FormatException catch (error) {
      throw VCRException(
        'Cassette "$_filePath" contains invalid JSON: ${error.message}',
      );
    }

    if (json is List) {
      throw VCRException(
        'Cassette "$_filePath" uses the legacy bare-list format; '
        'expected cassette format version 1.',
      );
    }
    if (json is! Map<String, dynamic>) {
      throw VCRException(
        'Cassette "$_filePath" is invalid: expected a JSON object.',
      );
    }

    final Object? version = json['cassetteFormatVersion'];
    if (version is! int || version != _formatVersion) {
      throw VCRException(
        'Cassette "$_filePath" has unsupported format version "$version"; '
        'expected 1.',
      );
    }

    final Object? encodedInteractions = json['interactions'];
    if (encodedInteractions is! List) {
      throw VCRException(
        'Cassette "$_filePath" is invalid: "interactions" must be a list.',
      );
    }

    return encodedInteractions.map((final interaction) {
      if (interaction is! Map<String, dynamic>) {
        throw VCRException(
          'Cassette "$_filePath" is invalid: every interaction must be a '
          'JSON object.',
        );
      }
      return HttpInteraction.fromJson(interaction);
    }).toList();
  }

  /// Adds or overwrites the given [interaction] to the cassette.
  void update(final HttpInteraction interaction) {
    final File file = File(_filePath);
    if (!file.existsSync()) {
      file.createSync(recursive: true);
    }

    _preWriteCheck();

    final List<HttpInteraction> interactions = read()..add(interaction);
    final Map<String, Object> cassette = <String, Object>{
      'cassetteFormatVersion': _formatVersion,
      'interactions': interactions,
    };

    File(_filePath).writeAsStringSync(jsonEncode(cassette));
  }

  /// Deletes the cassette file.
  void erase() {
    final File file = File(_filePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  /// Returns true if the cassette file exists.
  bool _exists() {
    final File file = File(_filePath);
    return file.existsSync();
  }

  /// Locks the cassette so that it cannot be written to.
  void lock() {
    _locked = true;
  }

  /// Unlocks the cassette so that it can be written to.
  void unlock() {
    _locked = false;
  }

  /// Check if the cassette can be written to.
  void _preWriteCheck() {
    if (_locked) {
      throw Exception('Cassette $name is locked');
    }
  }
}
