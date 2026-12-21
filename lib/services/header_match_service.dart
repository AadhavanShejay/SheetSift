import '../models/header_match.dart';

class HeaderMatchService {
  // ============================================================
  // DOMAIN SYNONYMS
  // ============================================================

  static const Map<String, List<String>> synonyms = {
    // ----------------------------------------------------------
    // PERSON / STUDENT
    // ----------------------------------------------------------

    'name': [
      'name',
      'full name',
      'person name',
      'student name',
      'employee name',
      'participant name',
      'candidate name',
      'learner name',
      'member name',
    ],

    'student': [
      'student',
      'student name',
      'learner',
      'pupil',
      'scholar',
      'student details',
    ],

    'student name': [
      'student name',
      'name of student',
      'student full name',
      'learner name',
      'pupil name',
      'scholar name',
      'name',
    ],

    'participant': [
      'participant',
      'participant name',
      'participants',
      'participant details',
      'event participant',
      'student participant',
      'attendee',
      'attendee name',
      'competitor',
      'contestant',
    ],

    'participants': [
      'participant',
      'participant name',
      'participants',
      'participant details',
      'event participant',
      'student participant',
      'attendee',
      'attendee name',
      'competitor',
      'contestant',
    ],

    // ----------------------------------------------------------
    // IDENTIFICATION
    // ----------------------------------------------------------

    'id': [
      'id',
      'identifier',
      'identification number',
      'record id',
      'unique id',
    ],

    'student id': [
      'student id',
      'student number',
      'student no',
      'student identifier',
      'admission number',
      'admission no',
    ],

    'roll number': [
      'roll number',
      'roll no',
      'roll',
      'rollnumber',
      'student roll number',
    ],

    'register number': [
      'register number',
      'register no',
      'reg number',
      'reg no',
      'registration number',
      'registration no',
      'student register number',
    ],

    // ----------------------------------------------------------
    // SCHOOL / COLLEGE
    // ----------------------------------------------------------

    'school': [
      'school',
      'school name',
      'school details',
      'institution',
      'educational institution',
      'school institution',
    ],

    'college': [
      'college',
      'college name',
      'college details',
      'institution',
      'educational institution',
      'university',
      'institute',
    ],

    'institution': [
      'institution',
      'institution name',
      'school',
      'school name',
      'college',
      'college name',
      'university',
      'institute',
    ],

    'university': [
      'university',
      'university name',
      'institution',
      'college',
      'college name',
    ],

    // ----------------------------------------------------------
    // ACADEMICS
    // ----------------------------------------------------------

    'class': [
      'class',
      'class name',
      'class section',
      'grade',
      'standard',
      'section',
      'year',
      'academic class',
    ],

    'grade': [
      'grade',
      'class',
      'standard',
      'academic grade',
      'school grade',
    ],

    'section': [
      'section',
      'class section',
      'division',
      'class division',
      'batch',
    ],

    'department': [
      'department',
      'dept',
      'department name',
      'branch',
      'academic department',
      'stream',
    ],

    'course': [
      'course',
      'course name',
      'programme',
      'program',
      'degree',
      'academic programme',
      'academic program',
    ],

    'branch': [
      'branch',
      'department',
      'dept',
      'specialization',
      'stream',
      'course branch',
    ],

    // ----------------------------------------------------------
    // FACULTY / STAFF
    // ----------------------------------------------------------

    'teacher': [
      'teacher',
      'teacher name',
      'class teacher',
      'school teacher',
      'faculty',
      'faculty name',
      'staff',
      'staff name',
      'instructor',
    ],

    'faculty': [
      'faculty',
      'faculty name',
      'teacher',
      'teacher name',
      'professor',
      'lecturer',
      'staff',
      'staff name',
      'instructor',
    ],

    'professor': [
      'professor',
      'professor name',
      'faculty',
      'faculty name',
      'teacher',
      'lecturer',
    ],

    // ----------------------------------------------------------
    // EVENTS
    // ----------------------------------------------------------

    'event': [
      'event',
      'event name',
      'programme',
      'program',
      'activity',
      'activity name',
      'function',
      'occasion',
      'event details',
    ],

    'event name': [
      'event name',
      'event',
      'programme name',
      'program name',
      'activity name',
      'function name',
      'competition name',
      'contest name',
    ],

    'event date': [
      'event date',
      'date',
      'programme date',
      'program date',
      'activity date',
      'function date',
      'competition date',
      'event day',
    ],

    'event venue': [
      'event venue',
      'venue',
      'location',
      'place',
      'event location',
      'programme venue',
      'program venue',
      'hall',
      'auditorium',
    ],

    'event category': [
      'event category',
      'category',
      'event type',
      'programme type',
      'program type',
      'activity type',
      'competition type',
    ],

    // ----------------------------------------------------------
    // COMPETITIONS
    // ----------------------------------------------------------

    'competition': [
      'competition',
      'competition name',
      'contest',
      'contest name',
      'event',
      'event name',
      'tournament',
      'challenge',
      'programme',
    ],

    'contestant': [
      'contestant',
      'contestant name',
      'competitor',
      'competitor name',
      'participant',
      'participant name',
      'student',
    ],

    'team': [
      'team',
      'team name',
      'group',
      'group name',
      'house',
      'house name',
    ],

    // ----------------------------------------------------------
    // RESULTS
    // ----------------------------------------------------------

    'marks': [
      'marks',
      'mark',
      'score',
      'scores',
      'total marks',
      'obtained marks',
      'exam marks',
      'academic marks',
    ],

    'score': [
      'score',
      'scores',
      'marks',
      'points',
      'total score',
      'result score',
    ],

    'result': [
      'result',
      'results',
      'outcome',
      'status',
      'final result',
    ],

    'rank': [
      'rank',
      'ranking',
      'position',
      'place',
      'standing',
    ],

    'prize': [
      'prize',
      'award',
      'reward',
      'position',
      'prize details',
      'award details',
    ],

    // ----------------------------------------------------------
    // ATTENDANCE
    // ----------------------------------------------------------

    'attendance': [
      'attendance',
      'attendance status',
      'presence',
      'present absent',
      'attendance record',
    ],

    'status': [
      'status',
      'state',
      'condition',
      'current status',
      'participation status',
      'attendance status',
      'result status',
    ],

    // ----------------------------------------------------------
    // DATES
    // ----------------------------------------------------------

    'date': [
      'date',
      'event date',
      'programme date',
      'program date',
      'activity date',
      'day',
      'date of event',
    ],

    // ----------------------------------------------------------
    // CONTACT
    // ----------------------------------------------------------

    'email': [
      'email',
      'email address',
      'mail',
      'mail id',
      'email id',
      'e-mail',
    ],

    'phone': [
      'phone',
      'phone number',
      'mobile',
      'mobile number',
      'contact number',
      'telephone',
      'telephone number',
    ],

    'address': [
      'address',
      'home address',
      'residential address',
      'location',
      'postal address',
    ],

    // ----------------------------------------------------------
    // QUANTITY
    // ----------------------------------------------------------

    'quantity': [
      'quantity',
      'qty',
      'count',
      'number',
      'total',
      'amount',
      'units',
      'no of',
      'number of',
    ],
  };

  // ============================================================
  // MAIN MATCH FUNCTION
  // ============================================================

  List<HeaderMatch> matchHeaders({
    required List<String> requestedHeaders,
    required List<String> excelHeaders,
  }) {
    final results = <HeaderMatch>[];

    for (final requested in requestedHeaders) {
      results.add(
        _matchSingleHeader(
          requested: requested,
          excelHeaders: excelHeaders,
        ),
      );
    }

    return results;
  }

  // ============================================================
  // SINGLE HEADER MATCH
  // ============================================================

  HeaderMatch _matchSingleHeader({
    required String requested,
    required List<String> excelHeaders,
  }) {
    final normalizedRequest = _normalize(requested);

    // ----------------------------------------------------------
    // 1. EXACT MATCH
    // ----------------------------------------------------------

    for (final header in excelHeaders) {
      if (_normalize(header) == normalizedRequest) {
        return HeaderMatch(
          requestedHeader: requested,
          matchedHeader: header,
          matchType: MatchType.exact,
          confidence: 1.0,
        );
      }
    }

    // ----------------------------------------------------------
    // 2. SYNONYM MATCH
    // ----------------------------------------------------------

    final synonymList = _getSynonyms(normalizedRequest);

    final synonymMatches = <String>[];

    for (final header in excelHeaders) {
      final normalizedHeader = _normalize(header);

      if (synonymList.contains(normalizedHeader)) {
        synonymMatches.add(header);
      }
    }

    if (synonymMatches.length == 1) {
      return HeaderMatch(
        requestedHeader: requested,
        matchedHeader: synonymMatches.first,
        matchType: MatchType.synonym,
        confidence: 0.95,
      );
    }

    if (synonymMatches.length > 1) {
      return HeaderMatch(
        requestedHeader: requested,
        matchedHeader: null,
        matchType: MatchType.ambiguous,
        confidence: 0.75,
        alternatives: synonymMatches,
      );
    }

    // ----------------------------------------------------------
    // 3. PARTIAL MATCH
    // ----------------------------------------------------------

    final partialMatches = <String>[];

    for (final header in excelHeaders) {
      final normalizedHeader = _normalize(header);

      if (normalizedHeader.contains(normalizedRequest) ||
          normalizedRequest.contains(normalizedHeader)) {
        partialMatches.add(header);
      }
    }

    if (partialMatches.length == 1) {
      return HeaderMatch(
        requestedHeader: requested,
        matchedHeader: partialMatches.first,
        matchType: MatchType.partial,
        confidence: 0.85,
      );
    }

    if (partialMatches.length > 1) {
      return HeaderMatch(
        requestedHeader: requested,
        matchedHeader: null,
        matchType: MatchType.ambiguous,
        confidence: 0.65,
        alternatives: partialMatches.take(5).toList(),
      );
    }

    // ----------------------------------------------------------
    // 4. FUZZY MATCH
    // ----------------------------------------------------------

    String? bestHeader;
    double bestScore = 0;

    for (final header in excelHeaders) {
      final score = _similarity(
        normalizedRequest,
        _normalize(header),
      );

      if (score > bestScore) {
        bestScore = score;
        bestHeader = header;
      }
    }

    if (bestHeader != null && bestScore >= 0.65) {
      return HeaderMatch(
        requestedHeader: requested,
        matchedHeader: bestHeader,
        matchType: MatchType.fuzzy,
        confidence: bestScore,
      );
    }

    // ----------------------------------------------------------
    // 5. NOT FOUND
    // ----------------------------------------------------------

    return HeaderMatch(
      requestedHeader: requested,
      matchedHeader: null,
      matchType: MatchType.notFound,
      confidence: 0,
    );
  }

  // ============================================================
  // SYNONYM LOOKUP
  // ============================================================

  List<String> _getSynonyms(String request) {
    final results = <String>{};

    results.add(request);

    for (final entry in synonyms.entries) {
      final key = _normalize(entry.key);

      final values = entry.value.map(_normalize).toList();

      if (key == request || values.contains(request)) {
        results.add(key);
        results.addAll(values);
      }
    }

    return results.toList();
  }

  // ============================================================
  // NORMALIZATION
  // ============================================================

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // ============================================================
  // SIMPLE FUZZY SIMILARITY
  // ============================================================

  double _similarity(String a, String b) {
    if (a == b) {
      return 1.0;
    }

    if (a.isEmpty || b.isEmpty) {
      return 0.0;
    }

    final distance = _levenshteinDistance(a, b);

    final maxLength =
    a.length > b.length ? a.length : b.length;

    return 1 - (distance / maxLength);
  }

  int _levenshteinDistance(String a, String b) {
    final matrix = List.generate(
      a.length + 1,
          (_) => List<int>.filled(
        b.length + 1,
        0,
      ),
    );

    for (int i = 0; i <= a.length; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j <= b.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;

        matrix[i][j] = [
          matrix[i - 1][j] + 1,
          matrix[i][j - 1] + 1,
          matrix[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[a.length][b.length];
  }
}