/// Categorized reasons why phone number normalization did not yield a valid E.164 value.
enum PhoneNumberValidationError {
  /// Input was empty or contained only whitespace/invisible characters.
  empty,

  /// Input contained unsupported characters (such as letters or symbols).
  invalidCharacters,

  /// Supplied default region code is not a recognized ISO 3166-1 alpha-2 code.
  invalidRegion,

  /// Phone number has too few digits to be valid for its region.
  incomplete,

  /// Phone number exceeds maximum allowed international digit length.
  tooLong,

  /// Phone number does not match valid numbering rules for the resolved region.
  invalidFormat,

  /// Input appears to contain an international number without `+` or `00` prefix.
  ambiguousMissingCountryPrefix,

  /// Input appears to contain multiple phone numbers in one value.
  ambiguousMultipleNumbers,

  /// Region could not be determined unambiguously.
  ambiguousRegion,
}

/// Immutable result of normalizing and validating a raw phone number string.
final class PhoneNumberResult {
  /// Creates a [PhoneNumberResult].
  const PhoneNumberResult({
    required this.originalInput,
    required this.normalizedNumber,
    required this.isValid,
    required this.isAmbiguous,
    required this.regionCode,
    required this.error,
  });

  /// Creates a valid normalization result with an E.164 [normalizedNumber].
  const PhoneNumberResult.valid({
    required this.originalInput,
    required String this.normalizedNumber,
    required String this.regionCode,
  }) : isValid = true,
       isAmbiguous = false,
       error = null;

  /// Creates an invalid (non-ambiguous) normalization result.
  const PhoneNumberResult.invalid({
    required this.originalInput,
    required PhoneNumberValidationError this.error,
    this.regionCode,
  }) : normalizedNumber = null,
       isValid = false,
       isAmbiguous = false;

  /// Creates an ambiguous normalization result that requires user clarification.
  const PhoneNumberResult.ambiguous({
    required this.originalInput,
    required PhoneNumberValidationError this.error,
    this.regionCode,
  }) : normalizedNumber = null,
       isValid = false,
       isAmbiguous = true;

  /// Exact unmodified input string preserved for auditing and manual review.
  final String originalInput;

  /// Normalized E.164 phone number (e.g., `+967771234567`), or `null` if invalid/ambiguous.
  final String? normalizedNumber;

  /// Whether [normalizedNumber] is valid for communication and matching.
  final bool isValid;

  /// Whether the input was rejected due to ambiguity rather than clear invalidity.
  final bool isAmbiguous;

  /// Resolved ISO 3166-1 alpha-2 region code (e.g., `'YE'`), if known.
  final String? regionCode;

  /// Categorized validation error when [isValid] is `false`.
  final PhoneNumberValidationError? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PhoneNumberResult &&
            other.originalInput == originalInput &&
            other.normalizedNumber == normalizedNumber &&
            other.isValid == isValid &&
            other.isAmbiguous == isAmbiguous &&
            other.regionCode == regionCode &&
            other.error == error;
  }

  @override
  int get hashCode => Object.hash(
    originalInput,
    normalizedNumber,
    isValid,
    isAmbiguous,
    regionCode,
    error,
  );

  @override
  String toString() =>
      'PhoneNumberResult(originalInput: $originalInput, '
      'normalizedNumber: $normalizedNumber, isValid: $isValid, '
      'isAmbiguous: $isAmbiguous, regionCode: $regionCode, error: $error)';
}
